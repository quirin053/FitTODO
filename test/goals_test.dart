import 'package:fittodo/core/period.dart';
import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/goals.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/packs.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  test('a year is a span like any other', () {
    expect(Period.year.startOf('2026-12-29'), '2026-01-01');
    expect(Period.year.shift('2026-01-01', -2), '2024-01-01');
    expect(Period.year.title('2026-01-01', '2026-12-29'), '2026');
  });

  group('streaks', () {
    Streak streak(
      Map<String, double> totals,
      List<Rest> rests, {
      Bounds goal = (least: 1, most: null),
      Period period = Period.week,
    }) => streakOf(period, totals, goal, Aggregation.sum, '2026-12-24', rests);

    test('pass over days off', () {
      const totals = {
        '2026-11-23': 1.0, //
        '2026-11-30': 1.0,
        '2026-12-14': 1.0,
      };
      expect(streak(totals, []), (now: 1, best: 2));
      const week = (first: '2026-12-07', last: '2026-12-13');
      expect(streak(totals, [week]), (now: 3, best: 3));
      const one = (first: '2026-12-13', last: '2026-12-13');
      expect(streak(totals, [one]), (now: 3, best: 3), reason: 'one is enough');
      const next = (first: '2026-12-14', last: '2026-12-20');
      expect(streak(totals, [next]).best, 2, reason: 'the wrong week');
      expect(
        streak({'2026-11-30': 1}, [(first: '2026-12-09', last: '2026-12-31')]),
        (now: 1, best: 1),
        reason: 'until today',
      );
    });

    test('of a limit survive days off as well', () {
      const totals = {'2026-12-21': 1.0, '2026-12-22': 5.0, '2026-12-24': 5.0};
      const goal = (least: 0.0, most: 2.0);
      expect(streak(totals, [], goal: goal, period: Period.day).now, 0);
      expect(
        streak(
          totals,
          [(first: '2026-12-22', last: '2026-12-26')],
          goal: goal,
          period: Period.day,
        ),
        (now: 2, best: 2),
        reason: 'the 21st and the 23rd',
      );
    });
  });

  group('a forecast', () {
    test('goes on at the same pace', () {
      expect(forecast(Period.month, 30, 50, '2026-12-01', '2026-12-15'), (
        day: '2026-12-25',
        end: 62,
      ));
      expect(forecast(Period.total, 1, 2, '2026-12-24', '2026-12-24'), (
        day: '2026-12-25',
        end: null,
      ));
      expect(
        forecast(Period.week, 1, 1e9, '2026-12-21', '2026-12-24').day,
        null,
        reason: 'takes too long',
      );
    });

    test('leaves out days off, before and after', () {
      expect(
        forecast(Period.month, 30, 50, '2026-12-01', '2026-12-15', [
          (first: '2026-12-01', last: '2026-12-05'),
          (first: '2026-12-17', last: '2026-12-20'),
        ]),
        (day: '2026-12-26', end: 66),
      );
    });
  });

  test('a trend needs a full window', () {
    expect(trendOf([1, 2, 3, 7], 3), [null, null, 2, 4]);
    expect(trendOf([1, null, 3, null], 3), [null, null, 2, null]);
  });

  group('with data', () {
    late Harness h;
    late String run, bike, lift;
    TrackingActions track() => h.container.read(trackingActions);
    Ledger ledger() => h.container.read(ledgerProvider);

    Future<void> create(String today) async {
      h = await Harness.create(today: today);
      h.container
        ..listen(sessionsProvider, (_, _) {})
        ..listen(activitiesProvider, (_, _) {})
        ..listen(measuresProvider, (_, _) {})
        ..listen(balancesProvider, (_, _) {})
        ..listen(inventoryProvider, (_, _) {})
        ..listen(wideGoalsProvider, (_, _) {})
        ..listen(goalNamesProvider, (_, _) {});
      await h.settled();
      final metrics = h.container.read(metricsProvider).value!;
      Future<String> add(String name, Set<String> ids) =>
          track().addActivity(name, metrics.where((m) => ids.contains(m.id)));
      run = await add('Laufen', {'time', 'distance'});
      bike = await add('Rad', {'time', 'distance'});
      lift = await add('Kraft', {'reps', 'weight'});
      await h.settled();
    }

    var entries = 0;
    Future<String> enter(
      String activity,
      String day,
      Values values, {
      Set<String>? tags,
    }) async {
      final id = 'e${entries++}';
      await track().saveEntry(
        id: id,
        activityId: activity,
        at: DateTime.parse('$day 12:00'),
        sets: [values],
        tags: tags,
      );
      return id;
    }

    Goal goal(String id) =>
        h.container.read(wideGoalsProvider).firstWhere((g) => g.id == id);

    Future<T> watch<T>(dynamic provider) async {
      h.container.listen<T>(provider, (_, _) {});
      await h.settled();
      return h.container.read<T>(provider);
    }

    Future<Progress> progress(String id) =>
        watch<Progress>(progressProvider(goal(id)));

    Future<Map<String, double>> balances() async {
      await h.settled();
      return {...h.container.read(balancesProvider).value ?? {}}
        ..removeWhere((_, v) => v == 0);
    }

    test('sport three times a week counts days of all activities', () async {
      await create('2026-12-24');
      await h.store.write([
        GoalsCompanion(
          id: const Value('sport'),
          activities: Value('$run $bike $lift'),
          counts: const Value(GoalCount.days),
          value: const Value(3),
          xp: const Value(30),
          rewardFrom: const Value('2026-12-21'),
        ),
        GoalsCompanion(
          id: const Value('often'),
          activities: Value('$run $bike $lift'),
          counts: const Value(GoalCount.entries),
          value: const Value(5),
        ),
        GoalsCompanion(
          id: const Value('far'),
          activities: Value('$run $bike'),
          metricId: const Value('distance'),
          value: const Value(50000),
        ),
      ]);
      await enter(run, '2026-12-21', {'distance': 5000});
      await enter(bike, '2026-12-21', {'distance': 20000});
      await enter(lift, '2026-12-22', {'reps': 12});
      await h.settled();
      expect((await progress('sport')).value, 2);
      expect((await progress('often')).value, 3);
      expect((await progress('far')).value, 25000);
      final g = goal('sport');
      final m = h.container.read(goalMeasureProvider(g))!;
      expect(g.describe(m, 2), '2 von 3 Tagen pro Woche');
      expect(g.wanted(m), '3 Tage pro Woche');
      expect(
        await watch<String>(outlookProvider(goal('far'))),
        'Bei diesem Tempo diese Woche 43 km',
        reason: 'no date after it is over',
      );
      expect(h.container.read(goalNamesProvider).of(g), 'Laufen, Rad, Kraft');
      await ledger().settleGoals();
      expect(await balances(), isEmpty);

      await enter(bike, '2026-12-24', {'time': 600});
      expect((await progress('sport')).streak, (now: 1, best: 1));
      await ledger().settleGoals();
      expect(await balances(), {'xp': 30});
    });

    test('a folder, a tag, and what was answered with no', () async {
      await create('2026-12-24');
      await h.store.write([
        const FoldersCompanion(
          id: Value('f'),
          name: Value('Sport'),
          kind: Value(FolderKind.activities),
        ),
        for (final id in [run, lift])
          ActivitiesCompanion(id: Value(id), folderId: const Value('f')),
        const TagsCompanion(id: Value('outdoor'), name: Value('Draußen')),
        const MetricsCompanion(
          id: Value('done'),
          name: Value('Gemacht'),
          kind: Value(MetricKind.yesNo),
        ),
        for (final (id, folder, tag) in [
          ('folder', 'f', null),
          ('tag', null, 'outdoor'),
          ('both', 'f', 'outdoor'),
        ])
          GoalsCompanion(
            id: Value(id),
            folderId: Value(folder),
            tagId: Value(tag),
            counts: const Value(GoalCount.entries),
            value: const Value(1),
          ),
      ]);
      await h.settled();
      await enter(run, '2026-12-21', {'distance': 5000}, tags: {'outdoor'});
      await enter(bike, '2026-12-22', {'distance': 5000}, tags: {'outdoor'});
      await enter(lift, '2026-12-22', {'reps': 5});
      await enter(lift, '2026-12-23', {'done': 0});
      await h.settled();
      expect((await progress('folder')).value, 2);
      expect((await progress('tag')).value, 2);
      expect((await progress('both')).value, 1);
      final names = h.container.read(goalNamesProvider);
      expect(names.of(goal('both')), 'Sport #Draußen');

      await h.store.write([
        ActivitiesCompanion(id: Value(bike), folderId: const Value('f')),
      ]);
      expect((await progress('folder')).value, 3, reason: 'moved there');
    });

    test('1000 km a year name a date, a correction changes it', () async {
      await create('2026-03-11');
      await h.store.write([
        GoalsCompanion(
          id: const Value('g'),
          activityId: Value(run),
          metricId: const Value('distance'),
          value: const Value(1000000),
          period: const Value(Period.year),
        ),
      ]);
      await enter(run, '2025-12-01', {'distance': 9000});
      final id = await enter(run, '2026-01-10', {'distance': 350000});
      await h.settled();
      h.container.listen(goalsProvider, (_, _) {});
      final g = h.container.read(goalsProvider).value![run]!.single;
      final p = outlookProvider(g);
      expect(
        await watch<String>(p),
        'Bei diesem Tempo am 19. Juli erreicht',
        reason: '5 km a day since the first of January',
      );

      final old = (await watchTracked(
        h.store.db,
        h.store.db.entries.id.equals(id),
      ).first).single;
      Future<void> correct(double meters) => track().saveEntry(
        old: old,
        at: DateTime.parse('2026-01-10 12:00'),
        sets: [
          {'distance': meters},
        ],
      );
      await correct(700000);
      expect(await watch<String>(p), 'Bei diesem Tempo am 10. Apr. erreicht');
      await correct(70000);
      expect(
        await watch<String>(p),
        'Bei diesem Tempo dieses Jahr 365 km und erst am 26. Sept. 2028 '
        'erreicht',
      );
      await correct(1000000);
      expect(await watch<String>(p), '');
    });

    test('a limit warns before it is exceeded', () async {
      await create('2026-12-23');
      await h.store.write([
        GoalsCompanion(
          id: const Value('g'),
          activities: Value('$run $bike'),
          metricId: const Value('time'),
          most: const Value(5 * 3600),
        ),
      ]);
      await enter(run, '2026-12-21', {'time': 3 * 3600});
      await h.settled();
      expect(
        await watch<String>(outlookProvider(goal('g'))),
        'Bei diesem Tempo am 26. Dez. überschritten',
      );
    });

    group('days off', () {
      Future<String> template(Backlog backlog, {bool restless = false}) =>
          h.add(
            'Gießen',
            more: TasksCompanion(
              isTemplate: const Value(true),
              rrule: const Value('FREQ=DAILY'),
              repeatFrom: const Value('2026-12-01'),
              pausedUntil: const Value('2026-12-01'),
              backlog: Value(backlog),
              restless: Value(restless),
            ),
          );
      List<Task> open() => [
        for (final t in h.tree.tasks)
          if (t.status == Status.open) t,
      ];
      Future<void> finish() async {
        for (final t in open()) {
          await h.tasks.close(t);
          // On the day of the test, not on the real one.
          final at = DateTime.parse('${h.tree.today} 12:00');
          await h.store.write([
            TasksCompanion(
              id: Value(t.id),
              closedAt: Value(at.millisecondsSinceEpoch),
            ),
          ]);
        }
        await h.settled();
      }

      const holiday = BreaksCompanion(
        id: Value('b'),
        firstDay: Value('2026-12-04'),
        lastDay: Value('2026-12-10'),
      );

      for (final backlog in Backlog.values) {
        test('leave streak and backlog alone: ${backlog.name}', () async {
          await create('2026-12-01');
          final id = await template(backlog);
          await h.store.write([holiday]);
          for (final day in ['2026-12-01', '2026-12-02', '2026-12-03']) {
            await h.goTo(day);
            await finish();
          }
          for (var d = 4; d <= 10; d++) {
            await h.goTo('2026-12-${'$d'.padLeft(2, '0')}');
            expect(open(), isEmpty, reason: 'the $d.');
          }
          expect(
            (await h.container.read(recurrence).ahead(h.task(id))).first,
            '2026-12-11',
          );
          await h.goTo('2026-12-11');
          expect([for (final t in open()) t.occurrence], ['2026-12-11']);
          await finish();
          final streak = (await watch<dynamic>(streakProvider(id))).value;
          expect(streak, (now: 4, best: 4));
        });
      }

      test(
        'excuse what was missed at their beginning, and only that',
        () async {
          await create('2026-12-01');
          final id = await template(Backlog.replace);
          await h.store.write([
            TasksCompanion(
              id: Value(id),
              rrule: const Value('FREQ=DAILY;INTERVAL=3'),
            ),
            holiday,
          ]);
          await h.goTo('2026-12-01'); // the next ones on the 4th and the 13th
          await finish();
          await h.goTo('2026-12-13');
          await finish();
          await h.goTo('2026-12-16');
          await h.goTo('2026-12-19'); // missed one
          await finish();
          Future<Streak> streak() async =>
              (await watch<dynamic>(streakProvider(id))).value as Streak;
          expect(await streak(), (now: 1, best: 2));
          await h.store.write([
            const BreaksCompanion(
              id: Value('ill'),
              firstDay: Value('2026-12-18'),
              lastDay: Value('2026-12-18'),
            ),
          ]);
          expect(await streak(), (now: 3, best: 3), reason: 'entered later');
        },
      );

      test('do not stop medicine, nor other profiles', () async {
        await create('2026-12-05');
        await template(Backlog.replace, restless: true);
        await h.store.write([holiday]);
        await h.repeat();
        expect(open(), hasLength(1));

        await h.store.write([
          const ProfilesCompanion(id: Value('work'), name: Value('Arbeit')),
          const BreaksCompanion(id: Value('b'), profiles: Value('work')),
        ]);
        await template(Backlog.replace);
        await h.repeat();
        expect(open(), hasLength(2));
      });

      test('move what counts from the last time to their end', () async {
        await create('2026-12-01');
        final id = await template(Backlog.replace);
        await h.store.write([
          TasksCompanion(
            id: Value(id),
            rrule: const Value('FREQ=DAILY;INTERVAL=30'),
            repeatFrom: const Value('2026-11-08'),
            pausedUntil: const Value(null),
            afterDone: const Value(true),
          ),
          holiday,
        ]);
        await h.goTo('2026-12-08');
        for (final t in open()) {
          await h.store.write([
            TasksCompanion(id: Value(t.id), deleted: const Value(true)),
          ]);
        }
        expect(h.tree.restsFor(h.task(id)), hasLength(1));
        final days = Recurrence.occurrences(
          h.task(id),
          null,
          rests: h.tree.restsFor(h.task(id)),
        );
        expect(days.take(2), ['2026-11-08', '2026-12-11']);
      });

      test('keep the streak of a goal', () async {
        await create('2026-12-24');
        await h.store.write([
          GoalsCompanion(
            id: const Value('g'),
            activities: Value('$run $bike'),
            counts: const Value(GoalCount.days),
            value: const Value(1),
          ),
        ]);
        for (final day in ['2026-12-01', '2026-12-15', '2026-12-22']) {
          await enter(run, day, {'distance': 1000});
        }
        await h.settled();
        expect((await progress('g')).streak, (now: 2, best: 2));
        await h.store.write([holiday]);
        expect((await progress('g')).streak, (now: 3, best: 3));
      });
    });

    group('tags', () {
      setUp(() async {
        await create('2026-12-24');
        await h.store.write([
          for (final s in ['math', 'run'])
            AccountsCompanion(
              id: Value(s),
              name: Value(s),
              kind: const Value(AccountKind.skill),
            ),
          const AccountsCompanion(id: Value('coin'), name: Value('Münzen')),
          const TagsCompanion(id: Value('m'), name: Value('Mathe')),
          Ledger.gives('m', 'math', metric: seconds(h), unit: 'min', amount: 2),
          Ledger.gives(run, 'run', metric: seconds(h), unit: 'min', amount: 1),
        ]);
        await h.settled();
      });

      test('bring something on top of the activity', () async {
        final id = await enter(run, '2026-12-24', {'time': 600}, tags: {'m'});
        expect(await balances(), {'math': 20, 'run': 10});
        final entry = (await watchTracked(
          h.store.db,
          h.store.db.entries.id.equals(id),
        ).first).single;
        await track().saveEntry(
          old: entry,
          at: DateTime.parse('2026-12-24 12:00'),
          sets: [
            {'time': 300},
          ],
        );
        expect(await balances(), {'math': 10, 'run': 5}, reason: 'kept');
        await track().saveEntry(
          old: entry,
          at: DateTime.parse('2026-12-24 12:00'),
          sets: [
            {'time': 300},
          ],
          tags: {},
        );
        expect(await balances(), {'run': 5});
      });

      test('count from a session', () async {
        final id = await track().open(
          newSession(bike, null, null, 60),
          tags: {'m'},
        );
        await track().addTime(id, 120);
        await h.settled();
        await track().finish(
          h.container.read(sessionsProvider).value!.single,
          seconds: 120,
        );
        expect(await balances(), {'math': 4});
      });

      test('give tasks a skill if they have none', () async {
        final a = await h.add('Übungsblatt'), b = await h.add('Lauf planen');
        for (final id in [a, b]) {
          await h.store.write([
            TasksCompanion(id: Value(id), xp: const Value(10)),
            TaskActions.tag(id, 'm'),
          ]);
        }
        await h.store.write([Ledger.gives(b, 'run')]);
        await h.settled();
        await h.tasks.close(h.task(a));
        expect(await balances(), {'math': 10});
        await h.tasks.close(h.task(b));
        expect(await balances(), {'math': 10, 'run': 10});
      });
    });

    group('an hour of playing', () {
      Future<void> buy(String? activity) async {
        await h.store.write([
          RewardsCompanion(
            id: const Value('play'),
            name: const Value('1 h Zocken'),
            seconds: const Value(3600),
            activityId: Value(activity),
          ),
          for (var i = 0; i < 2; i++)
            PurchasesCompanion(
              id: Value('p$i'),
              rewardId: const Value('play'),
              at: Value(i),
            ),
        ]);
        await h.settled();
      }

      List<Session> sessions() => h.container.read(sessionsProvider).value!;
      Purchase next() => h.container.read(inventoryProvider).single.$2.first;

      test('starts a timer, twice makes it longer', () async {
        await create('2026-12-24');
        await buy(null);
        await track().start(await track().open(newSession(run, null, null)));
        await h.settled();
        final change = await ledger().use(next());
        await h.settled();
        final [other, s] = sessions();
        expect(other.running, false, reason: 'one clock at a time');
        expect(
          (s.running, s.mode, s.target, s.overflow),
          (true, TimeMode.timer, 3600, false),
        );
        expect(track().titleOf(s), '1 h Zocken');

        await ledger().use(next());
        await h.settled();
        expect(sessions(), hasLength(2));
        expect(sessions().last.target, 7200);
        expect(h.container.read(inventoryProvider), isEmpty);

        await track().finish(sessions().last);
        await h.settled();
        expect(sessions().single.id, other.id);
        expect(await h.store.db.select(h.store.db.entries).get(), isEmpty);
        expect(change.touched, hasLength(3));
      });

      test('can be undone', () async {
        await create('2026-12-24');
        await buy(null);
        final change = await ledger().use(next());
        await change.undo();
        await h.settled();
        expect(sessions(), isEmpty);
        expect(h.container.read(inventoryProvider).single.$2, hasLength(2));
      });

      test('counts for an activity', () async {
        await create('2026-12-24');
        await buy(bike);
        await track().open(newSession(bike, null, null));
        await ledger().use(next());
        await h.settled();
        expect(
          track().latestOf(bike)!.rewardId,
          null,
          reason: 'buttons of the activity leave it alone',
        );
        await track().finish(
          sessions().firstWhere((s) => s.rewardId != null),
          seconds: 1800,
        );
        final entry = await h.store.db.select(h.store.db.entries).getSingle();
        expect(entry.activityId, bike);
      });
    });

    test('packs hold rewards with their activity, but no wide goals', () async {
      await create('2026-12-24');
      await h.store.write([
        RewardsCompanion(
          id: const Value('play'),
          name: const Value('Zocken'),
          seconds: const Value(3600),
          activityId: Value(bike),
        ),
        GoalsCompanion(
          id: const Value('days'),
          activityId: Value(run),
          counts: const Value(GoalCount.days),
          value: const Value(3),
        ),
        GoalsCompanion(
          id: const Value('wide'),
          activities: Value('$run $bike'),
        ),
      ]);
      await h.settled();
      final pack = (await Pack.of(
        h.store.db,
        h.tree.within(mainProfile),
      )).only(['play', run]);
      expect(pack.items.keys, containsAll(['play', run, bike]));
      expect(pack.rows['goals']!.single['id'], 'days');

      final other = await Harness.create(today: '2026-12-24');
      final actions = other.container.read(packActions);
      await actions.import(pack, mainProfile);
      await other.settled();
      final goal = await other.store.db
          .select(other.store.db.goals)
          .getSingle();
      expect((goal.counts, goal.metricId), (GoalCount.days, ''));
      final reward = await other.store.db
          .select(other.store.db.rewards)
          .getSingle();
      final activities = await other.store.db
          .select(other.store.db.activities)
          .get();
      expect(
        activities.firstWhere((a) => a.name == 'Rad').id,
        reward.activityId,
      );
    });
  });
}

Metric seconds(Harness h) =>
    h.container.read(metricsProvider).value!.firstWhere((m) => m.id == 'time');
