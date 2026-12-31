import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/dates.dart';
import '../core/period.dart';
import 'db.dart';
import 'providers.dart';
import 'store.dart';
import 'tree.dart';

/// What can be counted about tasks.
enum TaskFigure {
  done('Erledigt'),
  missed('Verpasst'),
  dropped('Verworfen'),
  moved('Verschoben'),
  onTime('Pünktlich'),
  effort('Dauer');

  const TaskFigure(this.label);
  final String label;
}

/// A date of a task that was put off.
typedef Delay = ({String taskId, int at, int days});

/// Every time that a task was planned or due later than before, as far as this
/// device has seen it. Both dates moved together are one delay.
Future<List<Delay>> delaysOf(Db db) async {
  final rows = await db
      .customSelect(
        'SELECT v.item, v.field, v.stamp, v.value, t.meta, '
        't.planned_start, t.due FROM versions v '
        "JOIN tasks t ON t.id = v.item WHERE v.kind = 'tasks' "
        "AND v.field IN ('planned_start', 'due') "
        'AND t.deleted = 0 AND t.is_template = 0 '
        'ORDER BY v.item, v.field, v.stamp',
      )
      .get();
  final found = <(String, String), Delay>{};
  for (final (i, r) in rows.indexed) {
    final item = r.read<String>('item'), field = r.read<String>('field');
    final next = i + 1 < rows.length ? rows[i + 1] : null;
    final followed = next?.data['item'] == item && next?.data['field'] == field;
    final stamp = followed
        ? next!.read<String>('stamp')
        : Store.stampIn(r.read('meta'), field);
    final old = jsonDecode(r.read('value')),
        now = followed ? jsonDecode(next!.read('value')) : r.data[field];
    if (old is! String ||
        now is! String ||
        isRelative(old) ||
        isRelative(now) ||
        stamp.isEmpty ||
        stamp.startsWith('0' * 9)) {
      continue;
    }
    final days = daysBetween(old, now);
    if (days <= 0) continue;
    final other = found[(item, stamp)];
    if (other != null && other.days >= days) continue;
    found[(item, stamp)] = (taskId: item, at: Clock.timeOf(stamp), days: days);
  }
  return found.values.toList();
}

final delaysProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(storeProvider).db;
  return db
      .customSelect("SELECT 'delays'", readsFrom: {db.tasks})
      .watch()
      .asyncMap((_) => delaysOf(db));
});

/// A task and the day it counts for.
typedef _Dated = ({Task task, String day});

/// Whether what was [due] had happened [at] that time. A day lasts until its
/// end.
bool inTime(String due, int at, int startHour) => timePart(due) == null
    ? todayAt(
            DateTime.fromMillisecondsSinceEpoch(at),
            startHour,
          ).compareTo(due) <=
          0
    : at < DateTime.parse(due).millisecondsSinceEpoch + 60000;

/// Closed and delayed tasks of the profile that [tree] is limited to.
class TaskStats {
  TaskStats(this.tree, List<Delay> delays, this.startHour) {
    for (final t in tree.tasks) {
      final figure = switch (t.status) {
        Status.open => null,
        Status.done => TaskFigure.done,
        Status.missed => TaskFigure.missed,
        Status.dropped => TaskFigure.dropped,
      };
      if (figure == null || t.closedAt == null) continue;
      // The app may have noticed much later that something was missed.
      final day = t.status == Status.missed
          ? dayPart(t.due ?? t.occurrence ?? _dayAt(t.closedAt!))
          : _dayAt(t.closedAt!);
      _all[figure]!.add((task: t, day: day));
    }
    for (final d in delays) {
      final t = tree.byId[d.taskId];
      if (t == null || t.isTemplate || !tree.contains(t)) continue;
      _all[TaskFigure.moved]!.add((task: t, day: _dayAt(d.at)));
    }
    for (final d in _all[TaskFigure.done]!) {
      if (d.task.due != null) _all[TaskFigure.onTime]!.add(d);
      if ((d.task.estimate ?? 0) > 0 && (tree.spent[d.task.id] ?? 0) > 0) {
        _all[TaskFigure.effort]!.add(d);
      }
    }
  }

  final Tree tree;
  final int startHour;
  final _all = {for (final f in TaskFigure.values) f: <_Dated>[]};

  String _dayAt(int at) =>
      todayAt(DateTime.fromMillisecondsSinceEpoch(at), startHour);

  bool isOnTime(Task t) => inTime(t.due!, t.closedAt!, startHour);

  /// The same tasks by who did them. Those that nobody did are up to whom
  /// they were assigned to. What is private is under null.
  Map<String?, List<Task>> byPerson(Iterable<Task> tasks) =>
      _by(tasks, tree.peopleOn, tree.people.keys.toSet());

  /// Tasks that [f] is about, one for each time it was put off.
  List<Task> of(TaskFigure f, Period period, String start) => [
    for (final d in _all[f]!)
      if (period.startOf(d.day) == start) d.task,
  ];

  /// A number of tasks, the share that was done in time, or how many times
  /// longer they took than expected. Null if there is nothing to tell.
  double? value(TaskFigure f, Iterable<Task> tasks) {
    if (f != TaskFigure.onTime && f != TaskFigure.effort) {
      return tasks.length.toDouble();
    }
    if (tasks.isEmpty) return null;
    if (f == TaskFigure.onTime) {
      return tasks.where(isOnTime).length / tasks.length;
    }
    final (:expected, :spent) = effort(tasks);
    return spent / expected;
  }

  /// Seconds together.
  ({double expected, double spent}) effort(Iterable<Task> tasks) => (
    expected: tasks.fold(0, (sum, t) => sum + (t.estimate ?? 0)),
    spent: tasks.fold(0, (sum, t) => sum + (tree.spent[t.id] ?? 0)),
  );

  /// The same tasks by their lists, those without one under null. A task in
  /// two lists counts for both.
  Map<String?, List<Task>> byList(Iterable<Task> tasks) =>
      _by(tasks, tree.listsOf, {for (final l in tree.lists) l.id});

  Map<String?, List<Task>> byTag(Iterable<Task> tasks) =>
      _by(tasks, tree.tagsOf, tree.tags.keys.toSet());

  static Map<String?, List<Task>> _by(
    Iterable<Task> tasks,
    Set<String> Function(Task) keys,
    Set<String> known,
  ) {
    final result = <String?, List<Task>>{};
    for (final t in tasks) {
      final own = keys(t).intersection(known);
      for (final key in own.isEmpty ? const <String?>{null} : own) {
        (result[key] ??= []).add(t);
      }
    }
    return result;
  }
}

/// Null while loading.
final taskStatsProvider = Provider.autoDispose<TaskStats?>((ref) {
  final tree = ref.watch(wholeTreeProvider).value;
  final delays = ref.watch(delaysProvider).value;
  if (tree == null || delays == null) return null;
  return TaskStats(
    tree.within(ref.watch(profileProvider)),
    delays,
    ref.watch(dayStartProvider),
  );
});
