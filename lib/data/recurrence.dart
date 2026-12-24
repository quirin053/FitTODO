import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/dates.dart';
import '../core/repeat.dart';
import 'db.dart';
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
          if (t.rrule != null) await _advance(tree, t);
        }
      }
    } finally {
      _running = false;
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
    ).takeWhile((d) => d.compareTo(tree.today) <= 0).toList();
    if (due.isEmpty) return;
    final wanted = t.backlog == Backlog.stack && !t.afterDone
        ? due.skip(max(0, due.length - maxStacked))
        : [due.last];
    for (final day in wanted) {
      await create(tree, t, day, auto: true);
    }
    if (t.backlog != Backlog.replace || t.afterDone) return;
    await store.write(auto: true, [
      for (final x in open)
        for (final part in tree.subtreeOf(tree.byId[x.id] ?? x))
          if (part.status == Status.open)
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
  static Iterable<String> occurrences(Task t, Task? last, {int dayStart = 0}) {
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
    return Repeat.parse(t.rrule!)
        .from(from)
        .skipWhile((d) => d.compareTo(after) <= 0);
  }

  /// Next day after today, null while it depends on closing the present one.
  Future<String?> next(Task t) async {
    if (t.rrule == null) return null;
    final instances = await _instances(t);
    if (_waits(t) &&
        instances.any((x) => !x.deleted && x.status == Status.open)) {
      return null;
    }
    final today = ref.read(todayProvider);
    return occurrences(
      t,
      instances.lastOrNull,
      dayStart: ref.read(dayStartProvider),
    ).firstWhere((d) => d.compareTo(today) > 0);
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

  /// Copies the template with everything below it. [occurrence] is a day, or
  /// a point in time when started by hand.
  Future<(String, Change)> create(
    Tree tree,
    Task template,
    String occurrence, {
    bool auto = false,
  }) async {
    final root = _instanceId(template, occurrence);
    String idOf(Task t) =>
        t.id == template.id ? root : const Uuid().v5(root, t.id);
    final day = dayPart(occurrence);
    final hour = ref.read(dayStartProvider);
    final begin = auto
        ? DateTime.parse(day).copyWith(hour: hour).millisecondsSinceEpoch
        : DateTime.now().millisecondsSinceEpoch;
    final change = await store.write(auto: auto, at: begin, [
      for (final t in tree.subtreeOf(template)) ...[
        TasksCompanion(
          id: Value(idOf(t)),
          title: Value(t.title),
          notes: Value(t.notes),
          parentId: Value(t.id == template.id ? null : idOf(tree.parentOf(t)!)),
          sort: Value(t.id == template.id ? begin.toDouble() : t.sort),
          priority: Value(t.priority),
          since: Value(begin),
          start: Value(resolveWhen(t.start, day)),
          plannedStart: Value(resolveWhen(t.plannedStart, day)),
          plannedEnd: Value(resolveWhen(t.plannedEnd, day)),
          due: Value(resolveWhen(t.due, day)),
          autoComplete: Value(t.autoComplete),
          countExternal: Value(t.countExternal),
          templateId: Value(t.id),
          occurrence: Value(t.id == template.id ? occurrence : null),
        ),
        for (final e in tree.entriesOf(t))
          TaskActions.entry(idOf(t), e.listId, sort: begin.toDouble()),
        for (final x in tree.targetsOf(t))
          TaskActions.target(idOf(t), x.activityId, x.metricId, x.value),
      ],
    ]);
    return (root, change);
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
      for (final t in all) ...[
        (t.id == task.id ? repeat : const TasksCompanion()).copyWith(
          id: Value(ids[t.id]!),
          title: Value(t.title),
          notes: Value(t.notes),
          parentId: Value(ids[t.id == task.id ? null : tree.parentOf(t)?.id]),
          sort: Value(t.sort),
          priority: Value(t.priority),
          start: Value(toRelative(t.start, base)),
          plannedStart: Value(toRelative(t.plannedStart, base)),
          plannedEnd: Value(toRelative(t.plannedEnd, base)),
          due: Value(toRelative(t.due, base)),
          autoComplete: Value(t.autoComplete),
          countExternal: Value(t.countExternal),
          isTemplate: const Value(true),
          repeatFrom: t.id == task.id && repeat.rrule.present
              ? Value(base)
              : const Value.absent(),
        ),
        for (final e in tree.entriesOf(t))
          TaskActions.entry(ids[t.id]!, e.listId, sort: e.sort),
        for (final x in tree.targetsOf(t))
          TaskActions.target(ids[t.id]!, x.activityId, x.metricId, x.value),
        if (repeat.rrule.present)
          TasksCompanion(
            id: Value(t.id),
            templateId: Value(ids[t.id]),
            occurrence: Value(t.id == task.id ? base : null),
          ),
      ],
    ]);
    return (ids[task.id]!, change);
  }
}

/// Next day of a repeating template, for display.
final nextProvider = FutureProvider.autoDispose.family<String?, String>((
  ref,
  id,
) {
  final template = ref.watch(treeProvider).byId[id];
  return template == null ? null : ref.watch(recurrence).next(template);
});
