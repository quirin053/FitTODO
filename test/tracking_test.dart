import 'package:fittodo/core/dates.dart';
import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late Harness h;
  late String run;
  TrackingActions track() => h.container.read(trackingActions);
  Future<List<Tracked>> history([String? taskId]) async {
    final provider = trackedProvider((
      activityId: taskId == null ? run : null,
      taskId: taskId,
    ));
    h.container.listen(provider, (_, _) {});
    await h.settled();
    return h.container.read(provider).value!;
  }

  List<Session> sessions() => h.container.read(sessionsProvider).value!;

  setUp(() async {
    h = await Harness.create();
    h.container
      ..listen(sessionsProvider, (_, _) {})
      ..listen(metricsProvider, (_, _) {})
      ..listen(measuresProvider, (_, _) {});
    await h.settled();
    final metrics = h.container.read(metricsProvider).value!;
    run = await track().addActivity(
      'Laufen',
      metrics.where((m) => {'time', 'distance'}.contains(m.id)),
    );
    await h.settled();
  });

  test('sleep counts for the day it ends on', () async {
    final all = h.container.read(metricsProvider).value!;
    final bed = await track().addActivity(
      'Bett',
      all.where((m) => m.id == 'sleep'),
    );
    await h.settled();
    Future<String> day(String id) async => (await (h.store.db.select(
      h.store.db.entries,
    )..where((e) => e.id.equals(id))).getSingle()).day;
    Future<void> save(String id, DateTime at, double hours) =>
        track().saveEntry(
          id: id,
          activityId: bed,
          at: at,
          sets: [
            {'sleep': hours * 3600},
          ],
        );
    await save('night', DateTime(2026, 11, 10, 23), 8);
    await save('nap', DateTime(2026, 11, 10, 14), 1);
    expect(await day('night'), '2026-11-11');
    expect(await day('nap'), '2026-11-10');
    // Entered in the morning, with the present time.
    final now = DateTime.now();
    await save('today', now, 8);
    expect(await day('today'), dayOf(now));

    final sleep = all.firstWhere((m) => m.id == 'sleep');
    await track().redate(sleep.copyWith(endDay: false));
    expect(await day('night'), '2026-11-10');
    await track().redate(sleep);
    expect(await day('night'), '2026-11-11');
  });

  test('time comes from timestamps, not from counting', () {
    Session s({
      int? since,
      int collected = 0,
      double? target,
      bool overflow = true,
    }) => Session(
      id: 's',
      deleted: false,
      meta: '{}',
      createdAt: 0,
      runningSince: since,
      collected: collected,
      mode: target == null ? TimeMode.stopwatch : TimeMode.timer,
      target: target,
      overflow: overflow,
      draft: '{}',
      sets: '[]',
      plan: '[]',
      phase: 0,
      log: '{}',
    );
    const hour = 3600 * 1000;
    expect(s(since: 0).elapsed(hour), 3600);
    expect(s(since: hour, collected: 5000).elapsed(2 * hour), 3605);
    expect(s(collected: 5000).elapsed(hour), 5);
    expect(s(since: hour).elapsed(0), 0, reason: 'clock was set back');
    expect(s(since: 0, target: 600).counted(hour), 3600);
    expect(s(since: 0, target: 600, overflow: false).counted(hour), 600);
  });

  test('a session becomes one entry, even if finished twice', () async {
    final id = await track().open(SessionsCompanion(activityId: Value(run)));
    await h.settled();
    await track().addTime(sessions().single.id, 1800);
    await track().setValue(sessions().single, 'distance', 5000);
    await h.settled();
    final s = sessions().single;
    await track().finish(s);
    await track().finish(s);
    final entries = await history();
    expect(entries.single.entry.id, id);
    expect(entries.single.values, {'time': 1800, 'distance': 5000});
    expect(sessions(), isEmpty);
  });

  test('starting one clock pauses the other', () async {
    final a = await track().open(SessionsCompanion(activityId: Value(run)));
    final b = await track().open(const SessionsCompanion(taskId: Value('t')));
    await track().start(a);
    await track().start(b);
    await h.settled();
    expect({for (final s in sessions()) s.id: s.running}, {a: false, b: true});
  });

  test('entries can be added, corrected and deleted', () async {
    await track().saveEntry(
      activityId: run,
      at: DateTime(2026, 5, 1, 9),
      sets: [
        {'time': 600, 'distance': 2000},
      ],
    );
    final old = (await history()).single;
    expect(old.entry.day, '2026-05-01');
    await track().saveEntry(
      old: old,
      at: DateTime(2026, 5, 2, 9),
      sets: [
        {'distance': 2500},
      ],
    );
    final changed = (await history()).single;
    expect(changed.values, {'distance': 2500}, reason: 'time was cleared');
    expect(changed.entry.day, '2026-05-02');
    final change = await track().deleteEntry(changed.entry);
    expect(await history(), isEmpty);
    await change.undo();
    expect((await history()).single.values, {'distance': 2500});
  });

  test('activities with entries are archived, others deleted', () async {
    Future<Activity> activity() async =>
        (await h.store.db.select(h.store.db.activities).get()).single;
    await track().deleteActivity(await activity());
    expect((await activity()).deleted, true);
    await h.store.write([
      ActivitiesCompanion(id: Value(run), deleted: const Value(false)),
    ]);
    await track().saveEntry(
      activityId: run,
      at: DateTime(2026),
      sets: [
        {'time': 60},
      ],
    );
    await track().deleteActivity(await activity());
    expect((await activity()).deleted, false);
    expect((await activity()).archived, true);
  });

  test('an activity can show a metric in its own unit', () async {
    await h.store.write([
      ActivityMetricsCompanion(
        id: Value('$run:distance'),
        unit: const Value('m'),
        steps: const Value('50 2,5 x'),
      ),
    ]);
    await h.settled();
    final m = h.container
        .read(measuresProvider)[run]!
        .firstWhere((m) => m.dimension == Dimension.distance);
    expect(m.format(1500), '1500 m');
    expect(m.steps, [50, 2.5]);
  });

  test('taking back an entry opens the task it had closed', () async {
    final task = await h.add(
      'Laufen gehen',
      more: const TasksCompanion(autoComplete: Value(true)),
    );
    await h.store.write([TaskActions.target(task, run, 'time', 600)]);
    final change = await track().saveEntry(
      activityId: run,
      taskId: task,
      at: DateTime.now(),
      sets: [
        {'time': 600},
      ],
    );
    await h.settled();
    await h.tasks.settle();
    await h.settled();
    expect(h.task(task).status, Status.done);
    await change.undo();
    await h.settled();
    await h.tasks.settle();
    await h.settled();
    expect(h.task(task).status, Status.open);
    // Closed by hand it stays closed, even though the target is not met.
    await h.tasks.close(h.task(task));
    await h.settled();
    await h.tasks.settle();
    await h.settled();
    expect(h.task(task).status, Status.done);
  });

  test('entries from elsewhere count only if the task allows it', () async {
    final mine = await h.add('mit Schalter');
    final other = await h.add('ohne Schalter');
    await h.tasks.update(
      h.task(mine),
      const TasksCompanion(countExternal: Value(true)),
    );
    await h.store.write([
      TaskActions.target(mine, run, 'distance', 10000),
      TaskActions.target(other, run, 'distance', 10000),
    ]);
    final now = DateTime.now().add(const Duration(minutes: 1));
    Future<void> add(double value, {String? task, DateTime? at}) =>
        track().saveEntry(
          activityId: run,
          taskId: task,
          at: at ?? now,
          sets: [
            {'distance': value},
          ],
        );
    await add(1000); // free
    await add(2000, task: other);
    await add(4000, task: mine);
    await add(500, at: DateTime(2020)); // before the tasks existed
    await h.settled();
    double? tracked(String task) => h.tree.tracked['$task:$run:distance'];
    expect(tracked(mine), 7000);
    expect(tracked(other), 2000);
  });

  group('answers', () {
    late String day;
    setUp(() async {
      await h.store.write([
        const MetricsCompanion(
          id: Value('done'),
          name: Value('Gedehnt'),
          dimension: Value(Dimension.count),
          kind: Value(MetricKind.yesNo),
        ),
        const MetricsCompanion(
          id: Value('place'),
          name: Value('Ort'),
          dimension: Value(Dimension.count),
          kind: Value(MetricKind.choice),
          aggregation: Value(Aggregation.last),
          answers: Value('Zuhause\nBüro'),
        ),
      ]);
      await h.settled();
      day = run = await track().addActivity(
        'Tag',
        h.container
            .read(metricsProvider)
            .value!
            .where((m) => {'mood', 'done', 'place', 'reps'}.contains(m.id)),
      );
      await h.settled();
    });

    Measure measure(String id) =>
        h.container.read(measuresProvider)[day]!.firstWhere((m) => m.id == id);

    test('names and what several make together', () {
      expect(measure('mood').format(4), '🙂');
      expect(measure('mood').format(3.4), '3,4 von 5');
      expect(measure('done').format(0), 'Nein');
      expect(measure('done').format(3), '3 × Ja');
      expect(measure('place').parse('bü'), 2);
      expect(measure('mood').parse('6'), isNull);
      expect(measure('mood').parse('2'), 2);
    });

    test('a no is kept, an answer can be taken back', () async {
      await track().saveEntry(
        activityId: day,
        at: DateTime(2027, 1, 4, 21),
        sets: [
          {'mood': 4, 'done': 0},
        ],
      );
      var all = await history();
      expect(all.single.values, {'mood': 4, 'done': 0});
      await track().saveEntry(
        old: all.single,
        at: DateTime(2027, 1, 4, 21),
        sets: [
          {'mood': 5},
        ],
      );
      all = await history();
      expect(all.single.values, {'mood': 5});
    });

    test('answers belong to a set, alone to the last one', () async {
      final id = await track().open(SessionsCompanion(activityId: Value(day)));
      await track().count(id, 'reps', 10);
      await track().answer(id, 'mood', 4);
      await h.settled();
      await track().addSet(sessions().single);
      await h.settled();
      await track().answer(id, 'done', 0);
      await h.settled();
      expect(track().hasOpenSet(sessions().single), isFalse);
      await track().finish(sessions().single);
      expect((await history()).single.sets, [
        {'reps': 10, 'mood': 4, 'done': 0},
      ]);
    });
  });
}
