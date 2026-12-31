import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import '../core/period.dart';
import 'db.dart';
import 'providers.dart';
import 'task_stats.dart';
import 'tree.dart';

/// What can be added up for each person of a space.
enum PeopleFigure {
  done('Erledigt'),
  xp('XP'),
  effort('Geschätzte Dauer'),
  time('Getrackte Zeit');

  const PeopleFigure(this.label);
  final String label;

  /// Whether the values are seconds.
  bool get isTime => this == effort || this == time;
}

/// What a person did for a task on a day.
typedef Part = ({Task task, String person, String day, double value});

/// How often somebody did what was up to them, up to others or up to nobody,
/// and how often others did what was up to them.
typedef Duty = ({int own, int forOthers, int free, int byOthers});

/// A template and who made it done.
typedef Turn = ({Task template, String last, int at, Map<String, int> counts});

/// Who does what in a shared folder or profile.
class SpaceStats {
  SpaceStats(this.tree, this.space, this.startHour)
    : people = [
        for (final p in tree.people.values)
          if (p.space == space) p,
      ] {
    final known = {for (final p in people) p.id};
    for (final t in tree.byId.values) {
      if (t.space != space || t.isTemplate) continue;
      _tasks.add(t);
      for (final i in tree.involvedIn(t)) {
        if (!known.contains(i.personId)) continue;
        void add(PeopleFigure f, String day, num value) => _parts[f]!.add((
          task: t,
          person: i.personId,
          day: day,
          value: value.toDouble(),
        ));
        if (i.doneAt case final at? when t.status == Status.done) {
          final day = _dayAt(at);
          add(PeopleFigure.done, day, 1);
          if (t.fullXp > 0) add(PeopleFigure.xp, day, t.fullXp);
          if ((t.estimate ?? 0) > 0) add(PeopleFigure.effort, day, t.estimate!);
        }
        final spent = tree.roles.isMe(i.personId)
            ? tree.spent[t.id] ?? 0
            : i.seconds ?? 0;
        if (spent > 0) {
          final at = i.doneAt ?? t.closedAt;
          add(PeopleFigure.time, at == null ? tree.today : _dayAt(at), spent);
        }
      }
    }
  }

  final Tree tree;
  final String space;
  final int startHour;
  final List<Person> people;
  final _tasks = <Task>[];
  final _parts = {for (final f in PeopleFigure.values) f: <Part>[]};

  String _dayAt(int at) =>
      todayAt(DateTime.fromMillisecondsSinceEpoch(at), startHour);

  List<Part> of(PeopleFigure f, Period period, String start) => [
    for (final p in _parts[f]!)
      if (period.startOf(p.day) == start) p,
  ];

  /// The day of the first task that somebody has done.
  String? get first => _parts[PeopleFigure.done]!
      .map((p) => p.day)
      .fold(null, (a, b) => a == null || b.compareTo(a) < 0 ? b : a);

  static Map<String, double> byPerson(Iterable<Part> parts) {
    final result = <String, double>{};
    for (final p in parts) {
      result[p.person] = (result[p.person] ?? 0) + p.value;
    }
    return result;
  }

  /// By list, those without one under null. A task in two lists counts for
  /// both.
  Map<String?, List<Part>> byList(Iterable<Part> parts) {
    final known = {for (final l in tree.lists) l.id};
    final result = <String?, List<Part>>{};
    for (final p in parts) {
      final own = tree.listsOf(p.task).intersection(known);
      for (final id in own.isEmpty ? const <String?>{null} : own) {
        (result[id] ??= []).add(p);
      }
    }
    return result;
  }

  /// By day of the week from 1 for Monday.
  static Map<int, List<Part>> byWeekday(Iterable<Part> parts) => {
    for (var d = 1; d <= 7; d++)
      d: [
        for (final p in parts)
          if (DateTime.parse(p.day).weekday == d) p,
      ],
  };

  Map<String, Duty> duties(Period period, String start) {
    final counts = {for (final p in people) p.id: List.filled(4, 0)};
    for (final t in _tasks) {
      if (t.status != Status.done || t.closedAt == null) continue;
      if (period.startOf(_dayAt(t.closedAt!)) != start) continue;
      final doers = tree.doersOf(t), up = tree.assigneesOf(t);
      if (doers.isEmpty) continue; // before it was shared
      for (final MapEntry(key: person, value: n) in counts.entries) {
        final did = doers.contains(person), due = up.contains(person);
        if (did) n[due ? 0 : (up.isEmpty ? 2 : 1)]++;
        if (due && !did) n[3]++;
      }
    }
    return counts.map(
      (id, n) => MapEntry(id, (
        own: n[0],
        forOthers: n[1],
        free: n[2],
        byOthers: n[3],
      )),
    );
  }

  /// How many tasks with a deadline each person did, and how many in time.
  Map<String, ({int inTime, int all})> punctuality(
    Period period,
    String start,
  ) {
    final result = <String, ({int inTime, int all})>{};
    for (final p in of(PeopleFigure.done, period, start)) {
      if (p.task.due == null) continue;
      final at = tree
          .involvedIn(p.task)
          .firstWhere((i) => i.personId == p.person)
          .doneAt!;
      final old = result[p.person] ?? (inTime: 0, all: 0);
      result[p.person] = (
        inTime: old.inTime + (inTime(p.task.due!, at, startHour) ? 1 : 0),
        all: old.all + 1,
      );
    }
    return result;
  }

  /// Open tasks by whom they are up to, those of nobody under null.
  late final Map<String?, ({int open, int overdue})> open = () {
    final result = <String?, ({int open, int overdue})>{};
    for (final t in _tasks) {
      if (t.status != Status.open) continue;
      final up = tree.assigneesOf(t), late = tree.isOverdue(t) ? 1 : 0;
      for (final id in up.isEmpty ? const <String?>{null} : up) {
        final old = result[id] ?? (open: 0, overdue: 0);
        result[id] = (open: old.open + 1, overdue: old.overdue + late);
      }
    }
    return result;
  }();

  /// Repeated tasks, with how often each person did them in a span. The last
  /// time may be longer ago.
  List<Turn> turns(Period period, String start) {
    final all = <String, List<Part>>{};
    for (final p in _parts[PeopleFigure.done]!) {
      final template = p.task.templateId;
      if (template != null) (all[template] ??= []).add(p);
    }
    int doneAt(Part p) => tree
        .involvedIn(p.task)
        .firstWhere((i) => i.personId == p.person)
        .doneAt!;
    return [
      for (final MapEntry(key: id, value: parts) in all.entries)
        if (tree.byId[id] case final template?)
          () {
            final last = parts.reduce((a, b) => doneAt(b) > doneAt(a) ? b : a);
            return (
              template: template,
              last: last.person,
              at: doneAt(last),
              counts: {
                for (final MapEntry(:key, :value) in byPerson(
                  parts.where((p) => period.startOf(p.day) == start),
                ).entries)
                  key: value.round(),
              },
            );
          }(),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }
}

/// Null while loading.
final spaceStatsProvider = Provider.autoDispose.family<SpaceStats?, String>((
  ref,
  space,
) {
  final tree = ref.watch(wholeTreeProvider).value;
  return tree == null
      ? null
      : SpaceStats(tree, space, ref.watch(dayStartProvider));
});
