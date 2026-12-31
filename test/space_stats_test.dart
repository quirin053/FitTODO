import 'package:drift/drift.dart' show Insertable;
import 'package:fittodo/core/period.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/space_stats.dart';
import 'package:fittodo/data/task_stats.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  int at(String day, [int hour = 12]) =>
      DateTime.parse('$day ${'$hour'.padLeft(2, '0')}:00')
          .millisecondsSinceEpoch;

  /// Anna is the user and shares a folder with Ben. Today is a Wednesday.
  Future<Harness> home() async {
    final h = await Harness.create(today: '2026-12-16');
    Iterable<Insertable<dynamic>> task(
      String id, {
      String? day,
      String? due,
      String? template,
      Set<String> up = const {},
      Map<String, int> done = const {},
      Map<String, int> seconds = const {},
      int xp = 10,
    }) => [
      TasksCompanion(
        id: Value(id),
        title: Value(id),
        space: const Value('f'),
        xp: Value(xp),
        estimate: const Value(600),
        due: Value(due),
        templateId: Value(template),
        status: Value(day == null ? Status.open : Status.done),
        closedAt: Value(day == null ? null : at(day)),
      ),
      ListEntriesCompanion(
        id: Value('$id:l'),
        taskId: Value(id),
        listId: const Value('l'),
      ),
      for (final p in {...up, ...done.keys, ...seconds.keys})
        InvolvementsCompanion(
          id: Value('$id:$p'),
          taskId: Value(id),
          personId: Value(p),
          assigned: Value(up.contains(p)),
          doneAt: Value(done[p]),
          seconds: Value(seconds[p]),
        ),
    ];
    await h.store.write([
      const FoldersCompanion(
        id: Value('f'),
        name: Value('Haushalt'),
        space: Value('f'),
      ),
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Putzen'),
        folderId: Value('f'),
      ),
      for (final (id, name) in const [('a', 'Anna'), ('b', 'Ben')])
        PeopleCompanion(
          id: Value(id),
          name: Value(name),
          space: const Value('f'),
        ),
      const SettingsCompanion(id: Value('me:f'), value: Value('a')),
      const TasksCompanion(
        id: Value('müll'),
        title: Value('Müll'),
        isTemplate: Value(true),
        space: Value('f'),
      ),
      ...task(
        'bad',
        day: '2026-12-14',
        due: '2026-12-13',
        up: {'a'},
        done: {'b': at('2026-12-14')},
        seconds: {'b': 900},
      ),
      ...task(
        'küche',
        day: '2026-12-15',
        due: '2026-12-15',
        done: {'a': at('2026-12-15'), 'b': at('2026-12-15')},
        xp: 30,
      ),
      ...task(
        'm1',
        day: '2026-12-07',
        template: 'müll',
        up: {'b'},
        done: {'b': at('2026-12-07')},
      ),
      ...task(
        'm2',
        day: '2026-12-14',
        template: 'müll',
        up: {'a'},
        done: {'a': at('2026-12-14')},
      ),
      ...task('alt', day: '2026-12-15'), // closed before it was shared
      ...task('fenster', due: '2026-12-10', up: {'b'}),
      ...task('keller'),
    ]);
    h.container
      ..listen(wholeTreeProvider, (_, _) {})
      ..listen(taskStatsProvider, (_, _) {});
    await h.settled();
    return h;
  }

  test('what each person does is counted', () async {
    final h = await home();
    final stats = h.container.read(spaceStatsProvider('f'))!;
    final week = Period.week.startOf('2026-12-16');
    Map<String, double> sums(PeopleFigure f, [Period p = Period.week]) =>
        SpaceStats.byPerson(stats.of(f, p, p.startOf('2026-12-16')));
    expect(sums(PeopleFigure.done), {'a': 2, 'b': 2});
    expect(sums(PeopleFigure.done, Period.total), {'a': 2, 'b': 3});
    expect(sums(PeopleFigure.xp), {'a': 40, 'b': 40});
    expect(sums(PeopleFigure.effort), {'a': 1200, 'b': 1200});
    expect(sums(PeopleFigure.time), {'b': 900});
    final done = stats.of(PeopleFigure.done, Period.week, week);
    expect(stats.byList(done).keys, ['l']);
    expect(SpaceStats.byPerson(SpaceStats.byWeekday(done)[2]!), {
      'a': 1,
      'b': 1,
    });
    expect(stats.first, '2026-12-07');
    expect(stats.duties(Period.week, week), {
      'a': (own: 1, forOthers: 0, free: 1, byOthers: 1),
      'b': (own: 0, forOthers: 1, free: 1, byOthers: 0),
    });
    expect(stats.punctuality(Period.week, week), {
      'a': (inTime: 1, all: 1),
      'b': (inTime: 1, all: 2),
    });
    expect(stats.open, {
      'b': (open: 1, overdue: 1),
      null: (open: 1, overdue: 0),
    });
    final turn = stats.turns(Period.week, week).single;
    expect(turn.last, 'a');
    expect(turn.counts, {'a': 1});
    expect(stats.turns(Period.total, '').single.counts, {'a': 1, 'b': 1});
  });

  test('the task statistics divide by person', () async {
    final h = await home();
    final stats = h.container.read(taskStatsProvider)!;
    final done = stats.of(TaskFigure.done, Period.total, '');
    expect(stats.byPerson(done).map((k, v) => MapEntry(k, v.length)), {
      'a': 2,
      'b': 3,
      null: 1,
    });
    // What only Ben did is not counted as something of the user.
    expect(
      {
        for (final t in done)
          if (stats.tree.isMine(t)) t.id,
      },
      {'küche', 'm2', 'alt'},
    );
  });
}
