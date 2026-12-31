import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/clock.dart';
import '../core/dates.dart';
import '../core/quick_add.dart';
import 'db.dart';
import 'folder.dart';
import 'ledger.dart';
import 'places.dart';
import 'providers.dart';
import 'store.dart';
import 'task_actions.dart';
import 'tracking.dart';
import 'tree.dart';

/// Everything the short syntax can refer to in a profile.
final namesIn = Provider.family<Names, String>((ref, profile) {
  final tree = ref.watch(treeProvider).within(profile);
  final accounts = tree.ownAccounts;
  final activities = [
    for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
      if (!a.archived && tree.shows(a.profiles)) a,
  ];
  final measures = ref.watch(measuresProvider);
  return Names(
    lists: {for (final l in tree.lists) l.id: l.name},
    tasks: {
      for (final t in tree.tasks)
        if (t.status == Status.open) t.id: t.title,
    },
    activities: {for (final a in activities) a.id: a.name},
    quantities: {
      for (final a in activities)
        a.id: [
          for (final m in measures[a.id] ?? const <Measure>[])
            (id: m.id, dimension: m.dimension, unit: m.unit),
        ],
    },
    answers: {
      for (final MapEntry(value: all) in measures.entries)
        for (final m in all) m.id: ?m.answers,
    },
    currencies: {
      for (final a in accounts)
        if (a.kind == AccountKind.currency) a.id: a.name,
    },
    tags: {for (final t in tree.tags.values) t.id: t.name},
    people: {
      if (_spacesIn(tree) case final spaces when spaces.isNotEmpty) ...{
        'ich': 'ich',
        for (final p in tree.people.values)
          if (spaces.contains(p.space) && p.leftAt == null)
            p.name.toLowerCase(): p.name,
      },
    },
    templates: {for (final t in tree.templates) t.id: t.name},
    skills: {
      for (final a in accounts)
        if (a.kind == AccountKind.skill) a.id: a.name,
    },
  );
});

/// Shared folders and profiles that can be seen in the profile of [tree].
Set<String> _spacesIn(Tree tree) => {
  for (final l in tree.lists)
    if (tree.pays.containsKey(l.space)) l.space!,
  if (tree.pays.containsKey(tree.profile)) tree.profile!,
};

final namesProvider = Provider(
  (ref) => ref.watch(namesIn(ref.watch(profileProvider))),
);

extension QuickTasks on TaskActions {
  /// Creates what [q] says. [planned] and [listId] are used where it says
  /// nothing itself, for [id] see [TaskActions.add]. A template, else the
  /// defaults of the list, else the standard task fill in the rest. The new
  /// task then stands on its own.
  Future<(String, Change)> addQuick(
    QuickAdd q, {
    String? planned,
    String? listId,
    String? id,
    TasksCompanion more = const TasksCompanion(),
  }) async {
    final String base = q.base ?? ref.read(todayProvider);
    final repeats = q.repeat != null, tree = this.tree;
    String? when(String? w) => repeats ? toRelative(w, base) : w;
    final profile = more.profile.present
        ? tree.home(more.profile.value)
        : ref.read(profileProvider);
    final here = tree.within(profile);
    final template = here.fillerOf(q, listId);
    // It says the least about this task, so even the view goes first. It may
    // also come from another profile.
    final isStandard =
        template != null && tree.profileWithStandard(template.id) != null;
    final own = id ?? newId();
    String idOf(Task t) =>
        t.id == template!.id ? own : TaskActions.copyId(own, t.id);
    final copy = template == null
        ? const <Insertable>[]
        : TaskActions.copy(
            tree,
            template,
            idOf: idOf,
            when: (w) => repeats ? w : resolveWhen(w, base),
            sort: more.sort.present ? more.sort.value : now.toDouble(),
            more: (_) =>
                TasksCompanion(since: Value(now), isTemplate: Value(repeats)),
          );
    final places = template == null
        ? const <Insertable>[]
        : await copyPlaces(
            store.db,
            tree,
            template,
            idOf: idOf,
            toTemplate: repeats,
          );
    final root = copy.firstOrNull as TasksCompanion? ?? const TasksCompanion();
    // Where it gets into decides who is meant.
    final space = tree.pays.containsKey(profile)
        ? profile
        : tree.byId[q.parentId]?.space ??
              here.lists
                  .where((l) => l.id == (q.listId ?? listId))
                  .firstOrNull
                  ?.space;
    final people = {
      for (final p in tree.people.values)
        if (p.space == space &&
            p.leftAt == null &&
            (q.people.contains(p.name.toLowerCase()) ||
                q.people.contains('ich') && p.id == tree.roles.me(space)))
          p.id,
    };
    final from = [
      if (template != null)
        for (final e in tree.entriesOf(template))
          if (here.lists.any((l) => l.id == e.listId)) e.listId,
    ];
    return add(
      id: own,
      auto: id != null,
      root.copyWith(
        title: more.title.present ? more.title : Value(q.titleWith(template)),
        profile: more.profile.present || isStandard
            ? Value(profile)
            : const Value.absent(),
        sort: more.sort.present ? more.sort : const Value.absent(),
        priority: Value(q.priority > 0 ? q.priority : template?.priority ?? 0),
        plannedStart: Value(
          when(q.planned) ??
              (isStandard ? when(planned) : null) ??
              root.plannedStart.value ??
              when(planned),
        ),
        due: Value(when(q.due) ?? root.due.value),
        isTemplate: Value(repeats),
        rrule: Value(q.repeat?.rule),
        repeatFrom: Value(repeats ? base : null),
        afterDone: Value(q.afterDone),
        parentId: Value(q.parentId),
        estimate: Value(q.estimate ?? template?.estimate),
        xp: q.xp == null ? null : withXp(q.xp!).xp,
        xpPart: q.xp == null ? null : withXp(q.xp!).xpPart,
      ),
      lists: q.listId != null
          ? {q.listId!}
          : isStandard && listId != null
          ? {listId}
          : {...from, if (q.parentId == null) ?listId},
      // Its own reminders already know the time.
      remind:
          ref.read(autoRemindProvider) &&
          (template == null || tree.remindersOf(template).isEmpty),
      attached: (id) => [
        for (final row in copy.skip(1))
          if (switch (row) {
            ListEntriesCompanion() => row.taskId.value != id,
            YieldsCompanion() =>
              !isStandard ||
                  here.shows(tree.accounts[row.account.value]!.profiles),
            _ => true,
          })
            row,
        ...places,
        for (final MapEntry(:key, :value) in q.targets.entries)
          TaskActions.target(id, q.activityId!, key, value),
        for (final MapEntry(:key, :value) in q.rewards.entries)
          Ledger.gives(id, key, amount: value ?? 0),
        for (final t in q.tags) TaskActions.tag(id, t),
        for (final p in people)
          TaskActions.involve(id, p, assigned: const Value(true)),
      ],
    );
  }
}

extension TemplateOf on Tree {
  /// The template that fills in what [q] leaves open in a view of [listId].
  Task? fillerOf(QuickAdd q, String? listId) =>
      templateOf(q) ??
      (q.parentId == null
          ? defaultsOf(q.listId ?? listId) ?? standardIn(profile!)
          : null);

  /// The template [q] names, null if there is none any more.
  Task? templateOf(QuickAdd q) => switch (byId[q.templateId]) {
    final t? when t.isTemplate => t,
    _ => null,
  };
}

extension TitleWith on QuickAdd {
  /// Empty if neither the text nor [template] has one.
  String titleWith(Task? template) =>
      title.isEmpty ? template?.title ?? '' : title;
}

/// What one line of short syntax became, [label] describes it. Only a task
/// has an [id].
typedef Added = ({String? id, String title, String label, Change change});

final quickLines = Provider(QuickLines.new);

/// Creates a task or an entry from one line, wherever it was written.
class QuickLines {
  QuickLines(this.ref);
  final Ref ref;

  QuickEntry? entryIn(String text, {Set<String> ignored = const {}}) =>
      QuickEntry.parse(
        text,
        today: ref.read(todayProvider),
        names: ref.read(namesProvider),
        ignored: ignored,
      );

  /// Null if there is nothing to create. With [templateId] it always becomes a
  /// task, a template in the text wins. [sort] places it, usually below all others.
  /// A [draft] is always a task and gets its title later if it has none.
  Future<Added?> add(
    String text, {
    Set<String> ignored = const {},
    String? planned,
    String? listId,
    String? templateId,
    double? sort,
    bool draft = false,
  }) async {
    if (draft) {
      text = text.replaceFirst(RegExp(r'^\s*=\s*'), '');
    } else if (templateId == null) {
      if (entryIn(text, ignored: ignored) case final e?) return addEntry(e);
    }
    final q = QuickAdd.parse(
      text,
      today: ref.read(todayProvider),
      names: ref.read(namesProvider),
      ignored: ignored,
    );
    q.templateId ??= templateId;
    final title = q.titleWith(ref.read(treeProvider).templateOf(q));
    if (title.isEmpty && !draft) return null;
    final (id, change) = await ref
        .read(taskActions)
        .addQuick(
          q,
          planned: q.repeat == null ? planned : null,
          listId: listId,
          more: TasksCompanion(sort: Value.absentIfNull(sort)),
        );
    return (
      id: id,
      title: title,
      label: [
        title,
        for (final t in q.tokens) t.label,
        if (q.repeat != null)
          'ab ${whenLabel(q.base!, ref.read(todayProvider))}',
      ].join(' · '),
      change: change,
    );
  }

  Future<Added> addEntry(QuickEntry e) async {
    final hour = int.parse(e.time?.split(':').first ?? '12');
    // The night belongs to the day before.
    final date = hour < ref.read(dayStartProvider) ? addDays(e.day, 1) : e.day;
    final now = e.time == null && e.day == ref.read(todayProvider);
    final change = await ref
        .read(trackingActions)
        .saveEntry(
          activityId: e.activityId,
          at: now
              ? DateTime.now()
              : DateTime.parse('${date}T${e.time ?? '12:00'}'),
          sets: [e.values],
          note: e.note,
          tags: e.tags,
        );
    return (
      id: null,
      title: '',
      label: [
        for (final t in e.tokens) t.label,
        if (e.note.isNotEmpty) e.note,
      ].join(' · '),
      change: change,
    );
  }
}

final inbox = Provider(Inbox.new);

/// Text files in the subfolder "eingang" of the sync folder. Every line
/// becomes a task, then the file is deleted. All devices read the same files,
/// so the id of a task follows from the file and the line.
class Inbox {
  Inbox(this.ref);
  final Ref ref;

  static final _text = RegExp(r'^[^.~].*\.(txt|md)$', caseSensitive: false);

  /// Syncthing keeps both files when two devices write one at the same time.
  static final _conflict = RegExp(r'\.sync-conflict-\d{8}-\d{6}(-\w+)?');

  /// Returns how many tasks are new.
  Future<int> take(String path) async {
    final folder = Folder(path);
    var count = 0;
    for (final sub in await folder.folders()) {
      if (sub.toLowerCase() != 'eingang') continue;
      for (final name in await folder.files(sub)) {
        if (!_text.hasMatch(name)) continue;
        try {
          count += await _read(folder, '$sub/$name', name);
        } on FileSystemException {
          continue; // gone or still open elsewhere, try again later
        }
      }
    }
    return count;
  }

  Future<int> _read(Folder folder, String file, String name) async {
    final written = await folder.modified(file);
    // Somebody may still be writing.
    final age = DateTime.now().difference(written);
    if (!age.isNegative && age < const Duration(seconds: 5)) return 0;
    final text = decodeText(await folder.bytes(file));

    // Names are only known once the data is loaded. Something has to listen to
    // it, as the app and `reload` do.
    await Future.wait([
      ref.read(rowsProvider.future),
      ref.read(activitiesProvider.future),
      ref.read(metricsProvider.future),
      ref.read(activityMetricsProvider.future),
      ref.read(settingsProvider.future),
    ]);
    final origin = name.replaceFirst(_conflict, '');
    final profile = _profileOf(origin), names = ref.read(namesIn(profile));
    final today = todayAt(written, ref.read(dayStartProvider));
    final tasks = ref.read(taskActions);
    final namespace = TaskActions.copyId(Namespace.url.value, origin);
    final seen = <String, int>{};
    var count = 0;
    for (final (i, line) in taskLines(text).indexed) {
      final nth = seen.update(line, (n) => n + 1, ifAbsent: () => 0);
      final id = await _idFor(namespace, '$line\n$nth', written);
      if (id == null) continue;
      final q = QuickAdd.parse(line, today: today, names: names);
      final title = q.titleWith(ref.read(treeProvider).templateOf(q));
      await tasks.addQuick(
        q,
        id: id,
        more: TasksCompanion(
          title: Value(title.isEmpty ? line : title),
          profile: Value(profile),
          sort: Value(tasks.now + i.toDouble()),
        ),
      );
      count++;
    }
    // Lines added in the meantime are left for the next time.
    if (await folder.modified(file) == written) await folder.delete(file);
    if (count > 0) {
      await ref.read(storeProvider).log('Eingang: $count Tasks aus „$name“');
    }
    return count;
  }

  /// "Arbeit.txt" belongs to the profile of that name.
  String _profileOf(String file) {
    final name = file.substring(0, file.lastIndexOf('.')).toLowerCase();
    return ref
            .read(treeProvider)
            .profiles
            .where((p) => p.name.toLowerCase() == name)
            .firstOrNull
            ?.id ??
        mainProfile;
  }

  /// Null if the task exists already. The same line may come again once its
  /// task is closed, but only in a file written after that.
  Future<String?> _idFor(
    String namespace,
    String line,
    DateTime written,
  ) async {
    final db = ref.read(storeProvider).db;
    for (var n = 0; ; n++) {
      final id = TaskActions.copyId(namespace, '$line\n$n');
      final task = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (task == null) return id;
      final end = task.deleted
          ? Clock.timeOf(Store.stampIn(task.meta, 'deleted'))
          : task.closedAt;
      if (end == null || written.millisecondsSinceEpoch <= end) return null;
    }
  }
}

/// PowerShell writes UTF-16, old programs one byte per letter.
String decodeText(List<int> bytes) {
  if (bytes case [0xFF, 0xFE, ...final rest]) {
    return String.fromCharCodes([
      for (var i = 0; i + 1 < rest.length; i += 2) rest[i] | rest[i + 1] << 8,
    ]);
  }
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}
