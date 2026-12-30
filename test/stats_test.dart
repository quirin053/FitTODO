import 'dart:convert';
import 'dart:io';

import 'package:fittodo/core/period.dart';
import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/backup.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/goals.dart';
import 'package:fittodo/data/export.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/sync.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  group('periods', () {
    test('weeks begin on Monday, months on the first', () {
      expect(Period.week.startOf('2026-12-27'), '2026-12-21');
      expect(Period.week.startOf('2026-12-28'), '2026-12-28');
      expect(Period.week.startOf('2027-01-01'), '2026-12-28');
      expect(Period.month.startOf('2026-02-28'), '2026-02-01');
      expect(Period.week.shift('2026-03-23', 1), '2026-03-30', reason: 'DST');
      expect(Period.month.shift('2026-01-01', -1), '2025-12-01');
      expect(Period.day.shift('2024-02-28', 1), '2024-02-29');
    });

    test('a streak survives until the present period is over', () {
      Streak weeks(List<String> reached, String today) => streakOf(
        Period.week,
        {for (final w in reached) w: 5},
        (least: 5, most: null),
        Aggregation.sum,
        today,
      );
      const row = ['2026-11-30', '2026-12-07', '2026-12-14'];
      expect(weeks(row, '2026-12-16'), (now: 3, best: 3));
      expect(weeks(row, '2026-12-27'), (now: 3, best: 3));
      expect(weeks(row, '2026-12-28'), (now: 0, best: 3));
      expect(weeks([...row, '2026-12-28'], '2026-12-28'), (now: 1, best: 3));
      expect(weeks([], '2026-12-28'), (now: 0, best: 0));
      expect(
        streakOf(
          Period.day,
          {'2026-12-01': 4.9},
          (least: 5, most: null),
          Aggregation.sum,
          '2026-12-01',
        ),
        (now: 0, best: 0),
      );
    });

    group('with a limit', () {
      Streak days(
        Map<int, double> values,
        Bounds goal, {
        Aggregation how = Aggregation.sum,
        int today = 6,
      }) => streakOf(
        Period.day,
        values.map((d, v) => MapEntry('2026-12-0$d', v)),
        goal,
        how,
        '2026-12-0$today',
      );
      const coffee = (least: 0.0, most: 2.0), sleep = (least: 7.0, most: 9.0);

      test('days without an entry keep to it, from the first entry on', () {
        expect(days({2: 1, 4: 2}, coffee), (now: 4, best: 4));
        expect(days({2: 1, 4: 3}, coffee), (now: 1, best: 2));
        expect(days({}, coffee), (now: 0, best: 0));
      });

      test('today counts once it is over, and breaks the row at once', () {
        expect(days({5: 1, 6: 1}, coffee), (now: 1, best: 1));
        expect(days({4: 1, 5: 1, 6: 3}, coffee), (now: 0, best: 2));
        expect(days({5: 1, 6: 3}, coffee, how: Aggregation.max).now, 0);
        expect(
          days({5: 1, 6: 3}, coffee, how: Aggregation.avg).now,
          1,
          reason: 'an average may still go down',
        );
      });

      test('a limit of 0 counts the days since', () {
        expect(days({2: 1}, (least: 0, most: 0)), (now: 3, best: 3));
      });

      test('a range needs an entry', () {
        expect(days({3: 8, 4: 7, 5: 9}, sleep), (now: 3, best: 3));
        expect(days({3: 8, 5: 9}, sleep), (now: 1, best: 1));
        expect(days({3: 8, 4: 9.5, 5: 6}, sleep), (now: 0, best: 1));
        expect(days({3: 60}, coffee, how: Aggregation.last), (now: 0, best: 0));
      });
    });

    test('every aggregation combines single values', () {
      const values = [('2026-12-01', 6.0), ('2026-12-01', 9.0)];
      const next = [...values, ('2026-12-02', 3.0)];
      expect(
        {
          for (final a in Aggregation.values)
            a.name: totalsBy(Period.month, next, a).values.single,
        },
        {'sum': 18, 'max': 9, 'avg': 6, 'min': 3, 'last': 3},
      );
      expect(totalsBy(Period.day, next, Aggregation.avg).values, [
        7.5,
        3,
      ], reason: 'so the month is no average of days, which would be 5.25');
    });
  });

  group('tracking', () {
    late Harness h;
    late String run, lift;
    TrackingActions track() => h.container.read(trackingActions);
    Session session() => h.container.read(sessionsProvider).value!.single;

    Future<void> enter(String activity, String day, List<Values> sets) =>
        track().saveEntry(
          activityId: activity,
          at: DateTime.parse('$day 12:00'),
          sets: sets,
        );

    Future<List<Tracked>> span(String? id, String from, String to) async {
      final p = spanProvider((activityId: id, from: from, to: to));
      h.container.listen(p, (_, _) {});
      await h.settled();
      return h.container.read(p).value!;
    }

    Future<Progress> progress(Goal g) async {
      h.container.listen(progressProvider(g), (_, _) {});
      await h.settled();
      return h.container.read(progressProvider(g));
    }

    setUp(() async {
      h = await Harness.create(today: '2026-12-24');
      h.container
        ..listen(sessionsProvider, (_, _) {})
        ..listen(metricsProvider, (_, _) {})
        ..listen(goalsProvider, (_, _) {})
        ..listen(measuresProvider, (_, _) {});
      await h.settled();
      final metrics = h.container.read(metricsProvider).value!;
      Future<String> add(String name, Set<String> ids) =>
          track().addActivity(name, metrics.where((m) => ids.contains(m.id)));
      run = await add('Laufen', {'time', 'distance'});
      lift = await add('Bankdrücken', {'time', 'reps', 'weight'});
      await h.settled();
    });

    test('a run counts for the goals of the week and the month', () async {
      await h.store.write([
        for (final (p, v) in [(Period.week, 10000.0), (Period.month, 40000.0)])
          GoalsCompanion(
            id: Value(p.name),
            activityId: Value(run),
            metricId: const Value('distance'),
            value: Value(v),
            period: Value(p),
          ),
      ]);
      await enter(run, '2026-12-02', [
        {'distance': 8000},
      ]);
      await enter(run, '2026-12-16', [
        {'distance': 12000},
      ]);
      await enter(run, '2026-12-22', [
        {'distance': 5000},
      ]);
      await h.settled();
      final goals = h.container.read(goalsProvider).value![run]!;
      final week = goals.firstWhere((g) => g.period == Period.week);
      final month = goals.firstWhere((g) => g.period == Period.month);
      expect(await progress(week), (value: 5000, streak: (now: 1, best: 1)));
      expect((await progress(month)).value, 25000);

      await enter(run, '2026-12-24', [
        {'distance': 5000},
      ]);
      expect(await progress(week), (value: 10000, streak: (now: 2, best: 2)));
      expect((await progress(month)).value, 30000);
    });

    test('3 × 12 with 20 kg is one entry with three sets', () async {
      await track().open(SessionsCompanion(activityId: Value(lift)));
      await h.settled();
      Future<void> value(String metric, double v) async {
        await track().setValue(session(), metric, v);
        await h.settled();
      }

      Future<void> set() async {
        await track().addSet(session());
        await h.settled();
      }

      await set();
      expect(session().doneSets, isEmpty, reason: 'nothing was entered');
      await track().addTime(session().id, 300);
      await value('reps', 12);
      await value('weight', 20000);
      await set();
      expect(session().values, {'weight': 20000}, reason: 'the weight stays');
      await set();
      await value('reps', 12);
      await track().finish(session());
      final entry = (await span(lift, '2020-01-01', '2100-01-01')).single;
      expect(entry.sets, [
        {'time': 300, 'reps': 12, 'weight': 20000},
        {'reps': 12, 'weight': 20000},
        {'reps': 12, 'weight': 20000},
      ]);
      expect(entry.values, {'time': 300, 'reps': 36, 'weight': 20000});
      final measures = h.container.read(measuresProvider)[lift]!;
      expect(entry.describe(measures), '5:00 min · 3 × 12 Wdh. mit 20 kg');

      // One set less, and more weight in the second one.
      await track().saveEntry(
        old: entry,
        at: DateTime(2026, 12, 24),
        sets: [
          {'time': 300, 'reps': 12, 'weight': 20000},
          {'reps': 10, 'weight': 22500},
        ],
      );
      final changed = (await span(lift, '2020-01-01', '2100-01-01')).single;
      expect(
        changed.describe(measures),
        '5:00 min · 12 Wdh. mit 20 kg / 10 Wdh. mit 22,5 kg',
      );
      expect(changed.values['reps'], 22);
      expect(changed.values['weight'], 22500);
    });

    test(
      'a set is repeated with a new weight, others can be removed',
      () async {
        await track().open(SessionsCompanion(activityId: Value(lift)));
        await h.settled();
        for (final (reps, weight) in [(12.0, 20000.0), (null, 25000.0)]) {
          if (reps != null) await track().setValue(session(), 'reps', reps);
          await h.settled();
          await track().setValue(session(), 'weight', weight);
          await h.settled();
          await track().addSet(session());
          await h.settled();
        }
        expect(session().doneSets, [
          {'reps': 12, 'weight': 20000},
          {'reps': 12, 'weight': 25000},
        ]);
        await track().removeSet(session(), 0);
        await h.settled();
        await track().finish(session());
        final entry = (await span(lift, '2020-01-01', '2100-01-01')).single;
        expect(entry.sets, [
          {'reps': 12, 'weight': 25000},
        ]);
      },
    );

    test('history, goals and targets agree on every aggregation', () async {
      const wanted = {'sum': 26.0, 'max': 9, 'avg': 6.5, 'min': 4, 'last': 6};
      await h.store.write([
        for (final a in Aggregation.values) ...[
          MetricsCompanion(
            id: Value(a.name),
            name: Value(a.label),
            dimension: const Value(Dimension.count),
            aggregation: Value(a),
          ),
          TrackingActions.setup(
            run,
            Metric(
              id: a.name,
              name: a.label,
              dimension: Dimension.count,
              unit: '',
              aggregation: a,
              kind: MetricKind.amount,
              answers: '',
              endDay: false,
              sort: 0,
              deleted: false,
              meta: '{}',
            ),
            0,
          ),
          GoalsCompanion(
            id: Value(a.name),
            activityId: Value(run),
            metricId: Value(a.name),
            most: const Value(100),
          ),
        ],
      ]);
      await h.settled();
      final task = await h.add('Ziel');
      await h.store.write([
        for (final a in Aggregation.values)
          TaskActions.target(task, run, a.name, 100),
        TasksCompanion(
          id: Value(task),
          countExternal: const Value(true),
          since: const Value(0),
        ),
      ]);
      Values all(double v) => {for (final a in Aggregation.values) a.name: v};
      await enter(run, '2026-12-23', [all(6)]); // entered late
      await enter(run, '2026-12-21', [all(7), all(9)]);
      await enter(run, '2026-12-22', [all(4)]);
      await h.settled();

      final entries = await span(run, '2026-12-21', '2026-12-28');
      final goals = h.container.read(goalsProvider).value![run]!;
      for (final MapEntry(:key, :value) in wanted.entries) {
        final a = Aggregation.values.byName(key);
        expect(
          totalsBy(Period.week, [
            for (final t in entries.reversed)
              for (final v in t.all(key)) (t.entry.day, v),
          ], a).values.single,
          value,
          reason: key,
        );
        final goal = goals.firstWhere((g) => g.metricId == key);
        expect((await progress(goal)).value, value, reason: key);
        final target = h.tree
            .targetsOf(h.task(task))
            .firstWhere((t) => t.metricId == key);
        expect(h.tree.tracked[target.id], value, reason: key);
      }
      final sets = entries.last;
      expect(sets.values, {'sum': 16, 'max': 9, 'avg': 8, 'min': 7, 'last': 9});
      h.container.listen(recordsProvider(run), (_, _) {});
      await h.settled();
      final records = h.container.read(recordsProvider(run));
      expect(records['max']!.best, 9);
      expect(records['min']!.best, 4, reason: 'the lowest is the best');
    });

    test('totals equal the sum of the entries', () async {
      for (var d = 1; d <= 24; d++) {
        await enter(run, '2026-12-${'$d'.padLeft(2, '0')}', [
          {'time': 60.0 * d, 'distance': 1000.5 + d},
        ]);
      }
      final all = await span(null, '2026-12-01', '2027-01-01');
      expect(all.length, 24);
      for (final p in [Period.day, Period.week, Period.month]) {
        final totals = totalsBy(p, [
          for (final t in all) (t.entry.day, t.values['distance']!),
        ], Aggregation.sum);
        expect(
          totals.values.reduce((a, b) => a + b),
          closeTo(24 * 1000.5 + 300, 1e-6),
        );
        for (final MapEntry(:key, :value) in totals.entries) {
          final inside = await span(run, key, p.shift(key, 1));
          expect(
            inside.fold(0.0, (sum, t) => sum + t.values['distance']!),
            closeTo(value, 1e-6),
          );
        }
      }
    });

    test('the export contains every set', () async {
      await enter(run, '2026-12-22', [
        {'time': 1800, 'distance': 5250},
      ]);
      await track().saveEntry(
        activityId: lift,
        at: DateTime(2026, 12, 23, 7, 5),
        sets: [
          {'reps': 12, 'weight': 20000},
          {'reps': 10, 'weight': 22500},
        ],
        note: 'Gut; "locker"',
        tags: {
          await h.tasks.tagNamed('Kraft', colors: [1]),
        },
      );
      final export = await Export.load(h.store.db);
      final lines = (await export.entriesCsv().join()).split('\r\n');
      expect(
        lines.first,
        '\uFEFFTag;Beginn;Ende;Activity;Task;Satz;Zeit in min;Distanz in km;'
        'Wiederholungen in Wdh.;Gewicht in kg;Tags;Notiz',
      );
      expect(lines[1], '2026-12-22;12:00;12:00;Laufen;;1;30;5,25;;;;');
      expect(
        lines[3],
        '2026-12-23;07:05;07:05;Bankdrücken;;2;;;10;22,5;Kraft;"Gut; ""locker"""',
      );
      final json = jsonDecode(await export.json().join()) as Map;
      expect((json['entries'] as List).last['sets'], [
        {'Wiederholungen': 12, 'Gewicht': 20000},
        {'Wiederholungen': 10, 'Gewicht': 22500},
      ]);
      expect((json['units'] as Map)['Gewicht'], 'g');
    });
  });

  test('missed instances end the streak of a template', () async {
    final h = await Harness.create(today: '2026-12-01');
    final id = await h.add('Dehnen');
    await h.settled();
    final (template, _) = await h.container
        .read(recurrence)
        .fromTask(
          h.tree,
          h.task(id),
          repeat: const TasksCompanion(rrule: Value('FREQ=DAILY')),
        );
    Future<void> close() async {
      final open = h.tree.tasks.where((t) => t.status == Status.open);
      await h.tasks.close(open.single);
      await h.settled();
    }

    h.container.listen(streakProvider(template), (_, _) {});
    await h.settled();
    await close();
    for (final (day, done) in [(2, true), (3, false), (4, true), (5, false)]) {
      await h.goTo('2026-12-0$day');
      if (done) await close();
    }
    expect(h.container.read(streakProvider(template)).value, (now: 1, best: 2));
  });

  test('backups are regular and limited', () async {
    final h = await Harness.create();
    final dir = await Directory.systemTemp.createTemp('fittodo');
    addTearDown(() => dir.delete(recursive: true));
    final other = File('${dir.path}/fittodo-anderes-2020-01-01.jsonl')
      ..writeAsStringSync('fremd');
    await h.add('Einkaufen');
    await autoBackup(h.store, now: DateTime(2026, 12));
    expect(dir.listSync().length, 1, reason: 'no folder was chosen yet');

    await h.store.setLocal('backupDir', dir.path);
    await h.store.setLocal('backupDays', '2');
    await h.store.setLocal('backupKeep', '3');
    for (var d = 1; d <= 12; d++) {
      await autoBackup(h.store, now: DateTime(2026, 12, d));
    }
    expect(other.existsSync(), true);
    final own = [
      for (final f in dir.listSync().whereType<File>())
        if (f.path != other.path && !f.path.contains('anderes')) f,
    ]..sort((a, b) => a.path.compareTo(b.path));
    expect(
      [for (final f in own) f.path.substring(f.path.length - 16)],
      ['2026-12-07.jsonl', '2026-12-09.jsonl', '2026-12-11.jsonl'],
    );
    final restored = await Harness.create();
    await restored.store.restore(
      FolderSync.decode(own.last.readAsStringSync())!,
    );
    await restored.settled();
    expect(restored.tree.tasks.single.title, 'Einkaufen');

    await h.store.setLocal('backupDir', '${dir.path}/fehlt');
    await autoBackup(h.store, now: DateTime(2027));
    expect(await h.store.local('backupError'), isNotNull);
    expect(await h.store.local('backupLast'), '2026-12-11');
  });
}
