import 'dart:math';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/dates.dart';
import '../core/period.dart';
import '../core/repeat.dart';
import 'db.dart';
import 'places.dart';
import 'providers.dart';
import 'store.dart';
import 'task_actions.dart';
import 'tree.dart';

final recurrence = Provider(Recurrence.new);

/// Turns templates into tasks.
///
/// Every device does this on its own. Ids are derived from template and
/// occurrence, so all of them create the same rows.
class Recurrence {
  Recurrence(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);

  /// Missed occurrences that can pile up per template.
  static const maxStacked = 30;

  bool _running = false, _again = false;

  /// Creates everything that is due. Called whenever tasks or the day change.
  Future<void> run() async {
    _again = true;
    if (_running) return;
    _running = true;
    try {
      while (_again) {
        _again = false;
        final tree = ref.read(treeProvider);
        for (final t in tree.templates) {
          if (t.space != null) await _complete(tree, t);
          if (t.rrule != null) await _advance(tree, t);
        }
      }
    } finally {
      _running = false;
    }
  }

  /// Somebody else's device may have been the first to create an instance of a
  /// shared [template]. It does not know what the user has attached to it.
  Future<void> _complete(Tree tree, Task template) async {
    final db = store.db;
    for (final x in tree.tasks) {
      if (x.templateId != template.id || x.status != Status.open) continue;
      final occurrence = x.occurrence;
      if (occurrence == null || x.id != _instanceId(template, occurrence)) {
        continue;
      }
      final known = await (db.select(
        db.triggers,
      )..where((r) => r.taskId.equals(x.id))).get();
      if (known.isNotEmpty) continue;
      bool own(String? space) => space != template.space;
      final lists = {for (final l in tree.lists) l.id: l.space};
      final rows = [
        for (final row in _rows(tree, template, occurrence, x.since))
          if (switch (row) {
            RemindersCompanion() || TargetsCompanion() => true,
            ListEntriesCompanion() => own(lists[row.listId.value]),
            YieldsCompanion() => own(tree.accounts[row.account.value]?.space),
            TaggingsCompanion() => own(tree.tags[row.tagId.value]?.space),
            _ => false,
          })
            row,
      ];
      await store.write(auto: true, at: x.since, [
        ...rows,
        ...await copyPlaces(
          db,
          tree,
          template,
          idOf: (t) => idIn(template, occurrence, t),
        ),
        TriggersCompanion(
          id: Value('${x.id}:${store.clock.device}'),
          templateId: Value(template.id),
          taskId: Value(x.id),
          at: Value(DateTime.now().millisecondsSinceEpoch),
          source: const Value(Source.schedule),
          device: Value(store.clock.device),
        ),
      ]);
    }
  }

  Future<void> _advance(Tree tree, Task t) async {
    final instances = await _instances(t), last = instances.lastOrNull;
    final open = instances
        .where((x) => !x.deleted && x.status == Status.open)
        .toList();
    if (open.isNotEmpty && _waits(t)) return;

    final due = occurrences(
      t,
      last,
      dayStart: ref.read(dayStartProvider),
      rests: tree.restsFor(t),
    ).takeWhile((d) => d.compareTo(tree.today) <= 0).toList();
    if (due.isEmpty) return;
    final wanted = t.backlog == Backlog.stack && !t.afterDone
        ? due.skip(max(0, due.length - maxStacked))
        : [due.last];
    for (final day in wanted) {
      await create(tree, t, day, source: Source.schedule);
    }
    if (t.backlog != Backlog.replace || t.afterDone) return;
    await store.write(auto: true, [
      for (final x in open)
        for (final part in [
          x,
          ...ref.read(taskActions).openBelow([tree.byId[x.id] ?? x]),
        ])
          TasksCompanion(
            id: Value(part.id),
            status: const Value(Status.missed),
            closedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
    ]);
  }

  /// Whether the next instance only comes once the present one is closed.
  static bool _waits(Task t) => t.afterDone || t.backlog == Backlog.keep;

  /// Instances of the rhythm by day. Deleted ones count, they must not come
  /// back. Those started by hand carry a time and do not count.
  Future<List<Task>> _instances(Task t) async {
    final db = store.db;
    final rows = await (db.select(
      db.tasks,
    )..where((x) => x.templateId.equals(t.id))).get();
    return [
      for (final x in rows)
        if (x.occurrence case final o? when timePart(o) == null) x,
    ]..sort((a, b) => a.occurrence!.compareTo(b.occurrence!));
  }

  /// All days after [last] on which a new instance is due, without end.
  static Iterable<String> occurrences(
    Task t,
    Task? last, {
    int dayStart = 0,
    List<Rest> rests = const [],
  }) {
    var after = last?.occurrence ?? '', from = t.repeatFrom!;
    if (last != null && _waits(t)) {
      // The rhythm waits for the open one and goes on after it.
      if (last.closedAt case final at?) {
        final closed = todayAt(
          DateTime.fromMillisecondsSinceEpoch(at),
          dayStart,
        );
        if (closed.compareTo(after) > 0) after = closed;
      }
      if (t.afterDone) from = after;
    }
    // What falls into a pause is skipped.
    if (t.pausedUntil case final until? when until.compareTo(after) > 0) {
      after = addDays(until, -1);
    }
    final days = Repeat.parse(t.rrule!)
        .from(from)
        .skipWhile((d) => d.compareTo(after) <= 0);
    if (!t.afterDone) return days.whereNot(rests.cover);
    // That is no fixed rhythm, so it can wait for the end of the days off.
    return days.map((d) {
      while (rests.cover(d)) {
        d = addDays(d, 1);
      }
      return d;
    });
  }

  /// Days after today on which an instance will be created. Empty while that
  /// depends on closing the present one, otherwise without end.
  Future<Iterable<String>> ahead(Task t) async {
    if (t.rrule == null) return const [];
    final instances = await _instances(t);
    if (_waits(t) &&
        instances.any((x) => !x.deleted && x.status == Status.open)) {
      return const [];
    }
    final tree = ref.read(treeProvider), today = tree.today;
    return occurrences(
      t,
      instances.lastOrNull,
      dayStart: ref.read(dayStartProvider),
      rests: tree.restsFor(t),
    ).skipWhile((d) => d.compareTo(today) <= 0);
  }

  /// Leaves out one occurrence by creating it as already deleted.
  Future<Change> skip(Task t, String day) => store.write([
    TasksCompanion(
      id: Value(_instanceId(t, day)),
      title: Value(t.title),
      templateId: Value(t.id),
      occurrence: Value(day),
      deleted: const Value(true),
    ),
  ]);

  static String _instanceId(Task template, String occurrence) =>
      const Uuid().v5(template.id, occurrence);

  /// Id of the copy of [part] in the instance of [template].
  static String idIn(Task template, String occurrence, Task part) {
    final root = _instanceId(template, occurrence);
    return part.id == template.id ? root : TaskActions.copyId(root, part.id);
  }

  static String reminderIn(String taskId, Reminder r) =>
      TaskActions.copyId(taskId, r.id);

  /// Copies the template with everything below it. [occurrence] is a day, or
  /// a point in time when started by hand.
  Future<(String, Change)> create(
    Tree tree,
    Task template,
    String occurrence, {
    Source source = Source.hand,
  }) async {
    // Several devices may do this on their own. They have to agree on the
    // time, and what the user did in the meantime has to win.
    final auto = source == Source.schedule || source == Source.place;
    final begin = switch (source) {
      Source.schedule => DateTime.parse(
        dayPart(occurrence),
      ).copyWith(hour: ref.read(dayStartProvider)),
      Source.place => DateTime.parse(occurrence),
      Source.hand || Source.tag || Source.code => DateTime.now(),
    }.millisecondsSinceEpoch;
    final id = _instanceId(template, occurrence), device = store.clock.device;
    final change = await store.write(auto: auto, at: begin, [
      ..._rows(tree, template, occurrence, begin),
      ...await copyPlaces(
        store.db,
        tree,
        template,
        idOf: (t) => idIn(template, occurrence, t),
      ),
      TriggersCompanion(
        id: Value('$id:$device'),
        templateId: Value(template.id),
        taskId: Value(id),
        at: Value(DateTime.now().millisecondsSinceEpoch),
        source: Value(source),
        device: Value(device),
      ),
    ]);
    return (id, change);
  }

  /// Starts [t] from outside, by a place or a tag. While an instance is open
  /// there will be no second one, unless they may pile up. Returns the task.
  Future<({String id, bool created})?> fire(
    Task t,
    Source source,
    DateTime now,
  ) async {
    final db = store.db, tree = ref.read(treeProvider);
    final open = tree.tasks
        .where((x) => x.templateId == t.id && x.status == Status.open)
        .firstOrNull;
    if (open != null && t.backlog != Backlog.stack) {
      return (id: open.id, created: false);
    }
    var when = now;
    if (source == Source.place) {
      // Two phones that arrive together should make the same task.
      when = now.subtract(Duration(minutes: now.minute % 15));
      // At the border of a place the position jumps back and forth.
      final recent =
          await (db.select(db.triggers)..where(
                (x) =>
                    x.templateId.equals(t.id) &
                    x.source.equalsValue(Source.place) &
                    x.at.isBiggerThanValue(
                      now.millisecondsSinceEpoch - 15 * 60000,
                    ),
              ))
              .get();
      if (recent.isNotEmpty) return null;
    }
    final (id, _) = await create(tree, t, whenOf(when), source: source);
    return (id: id, created: true);
  }

  static List<Insertable> _rows(
    Tree tree,
    Task template,
    String occurrence,
    int begin,
  ) => TaskActions.copy(
    tree,
    template,
    idOf: (t) => idIn(template, occurrence, t),
    when: (w) => resolveWhen(w, dayPart(occurrence)),
    sort: begin.toDouble(),
    more: (t) => TasksCompanion(
      title: Value(t.name),
      since: Value(begin),
      templateId: Value(t.id),
      occurrence: Value(t.id == template.id ? occurrence : null),
    ),
  );

  /// Tables a template consists of, each with the column naming its owner.
  static const _parts = {
    'tasks': 'id',
    'list_entries': 'task_id',
    'targets': 'task_id',
    'reminders': 'task_id',
    'yields': 'owner',
    'taggings': 'owner',
    'involvements': 'task_id',
    'place_triggers': 'template_id',
  };

  /// These belong to the instance alone.
  static const _own = {
    'sort', 'since', 'status', 'closed_at', 'parent_id', 'snoozed', //
    'done_at', 'seconds', 'space',
  };

  /// What the open instances of [template] still have from an older version of
  /// it. Whatever was changed on an instance after that is left alone.
  Future<List<(String, Json)>> outdated(Tree tree, Task template) async {
    final db = store.db;
    final sources = <(String, Json)>[
      for (final MapEntry(key: table, value: owner) in _parts.entries)
        for (final r
            in await db
                .customSelect(
                  'WITH RECURSIVE part(id) AS (SELECT ? UNION '
                  'SELECT t.id FROM tasks t JOIN part ON t.parent_id = part.id) '
                  'SELECT * FROM $table WHERE $owner IN part',
                  variables: [Variable(template.id)],
                )
                .get())
          // Where the template itself starts is no part of its tasks.
          if (r.data['pass_on'] != 0) (table, r.data),
    ];
    final result = <(String, Json)>[];
    for (final x in tree.tasks) {
      final occurrence = x.occurrence;
      if (x.templateId != template.id ||
          x.status != Status.open ||
          occurrence == null) {
        continue;
      }
      // The first instance is the task the template was made from.
      final ids = {for (final p in tree.subtreeOf(x)) p.templateId: p.id};
      final first = x.id != _instanceId(template, occurrence);
      String copyOf(String id) => ids[id] ?? TaskActions.copyId(x.id, id);

      for (final (table, source) in sources) {
        final owner = source[_parts[table]] as String,
            id = source['id']! as String;
        final wanted =
            {
              ...source,
              _parts[table]!: copyOf(owner),
              'id': switch (table) {
                'tasks' => copyOf(id),
                'reminders' ||
                'place_triggers' => TaskActions.copyId(copyOf(owner), id),
                _ => copyOf(owner) + id.substring(owner.length),
              },
              if (table == 'place_triggers') 'pass_on': 0,
              if (table == 'tasks') ...{
                if (source['title'] == '') 'title': source['label'],
                'parent_id': id == template.id
                    ? null
                    : copyOf(source['parent_id']! as String),
                'is_template': 0,
                'template_id': id,
                'occurrence': id == template.id ? occurrence : null,
                'since': x.since,
              },
              for (final c in [
                'at',
                'start',
                'planned_start',
                'planned_end',
                'due',
              ])
                if (source[c] case final String date)
                  c: resolveWhen(date, dayPart(occurrence)),
            }..removeWhere(
              (c, _) => const {
                'meta', 'rrule', 'repeat_from', 'after_done', 'backlog', //
                'paused_until', 'label', 'restless',
              }.contains(c),
            );
        final own =
            (await db
                    .customSelect(
                      'SELECT * FROM $table WHERE id = ?',
                      variables: [Variable(wanted['id']! as String)],
                    )
                    .getSingleOrNull())
                ?.data;
        if (own == null) {
          if (source['deleted'] == 0 &&
              !(first &&
                  const {'reminders', 'place_triggers'}.contains(table))) {
            result.add((table, wanted));
          }
          continue;
        }
        final changed = {
          for (final MapEntry(key: c, :value) in wanted.entries)
            if (value != own[c] &&
                !_own.contains(c) &&
                Store.stampIn(
                      source['meta']! as String,
                      c,
                    ).compareTo(Store.stampIn(own['meta']! as String, c)) >
                    0)
              c: value,
        };
        if (changed.isNotEmpty) {
          result.add((table, {'id': wanted['id'], ...changed}));
        }
      }
    }
    return result;
  }

  /// The first day a task touches, its other dates are relative to it.
  static String baseOf(Tree tree, Task task) {
    final days = [
      for (final t in tree.subtreeOf(task))
        for (final w in [t.start, t.plannedStart, t.plannedEnd, t.due])
          if (w != null) dayPart(w),
    ]..sort();
    return days.firstOrNull ?? tree.today;
  }

  /// Copies a task with everything below it as a template. With a rule in
  /// [repeat] the task itself becomes the first instance.
  Future<(String, Change)> fromTask(
    Tree tree,
    Task task, {
    TasksCompanion repeat = const TasksCompanion(),
  }) async {
    final all = tree.subtreeOf(task).toList(), base = baseOf(tree, task);
    final ids = {for (final t in all) t.id: newId()};
    final change = await store.write([
      ...TaskActions.copy(
        tree,
        task,
        idOf: (t) => ids[t.id]!,
        when: (w) => toRelative(w, base),
        more: (t) =>
            (t.id == task.id ? repeat : const TasksCompanion()).copyWith(
              isTemplate: const Value(true),
              repeatFrom: t.id == task.id && repeat.rrule.present
                  ? Value(base)
                  : const Value.absent(),
            ),
      ),
      ...await copyPlaces(
        store.db,
        tree,
        task,
        idOf: (t) => ids[t.id]!,
        toTemplate: true,
      ),
      if (repeat.rrule.present)
        for (final t in all)
          TasksCompanion(
            id: Value(t.id),
            templateId: Value(ids[t.id]),
            occurrence: Value(t.id == task.id ? base : null),
          ),
    ]);
    return (ids[task.id]!, change);
  }
}

/// See [Recurrence.outdated].
final outdatedProvider = FutureProvider.autoDispose
    .family<List<(String, Json)>, String>((ref, id) async {
      final tree = ref.watch(treeProvider), template = tree.byId[id];
      return template == null || !template.isTemplate
          ? const []
          : ref.watch(recurrence).outdated(tree, template);
    });

final triggersProvider = StreamProvider.autoDispose
    .family<List<TriggerLog>, String>((ref, templateId) {
      final db = ref.watch(storeProvider).db;
      return (db.select(db.triggers)
            ..where((t) => t.templateId.equals(templateId) & t.deleted.not())
            ..orderBy([(t) => OrderingTerm.desc(t.at)])
            ..limit(30))
          .watch();
    });

/// Instances in a row that were done. Missed ones end the row unless a day off
/// lies between them and the next, open and skipped ones do not count.
final streakProvider = StreamProvider.autoDispose.family<Streak, String>((
  ref,
  templateId,
) {
  final db = ref.watch(storeProvider).db, tree = ref.watch(treeProvider);
  final template = tree.byId[templateId];
  final rests = template?.rrule == null
      ? const <Rest>[]
      : tree.excusesFor(template!);
  bool excused(Task t) {
    final day = t.occurrence;
    if (rests.isEmpty || day == null || timePart(day) != null) return false;
    return rests.touch(
      day,
      Repeat.parse(template!.rrule!).from(day).firstWhere((d) => d != day),
    );
  }

  return (db.select(db.tasks)
        ..where((t) => t.templateId.equals(templateId) & t.deleted.not())
        ..orderBy([(t) => OrderingTerm(expression: t.occurrence)]))
      .watch()
      .map((all) {
        var now = 0, best = 0;
        for (final t in all) {
          if (t.status == Status.missed && !excused(t)) now = 0;
          if (t.status == Status.done) best = max(best, ++now);
        }
        return (now: now, best: best);
      });
});

/// Next day of a repeating template, for display.
final nextProvider = FutureProvider.autoDispose.family<String?, String>((
  ref,
  id,
) async {
  final template = ref.watch(treeProvider).byId[id];
  return template == null
      ? null
      : (await ref.watch(recurrence).ahead(template)).firstOrNull;
});
