import 'dart:convert';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:fittodo/core/readings.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/importer.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;

import 'fake_connector.dart';
import 'helpers.dart';

final ten = DateTime(2027, 1, 4, 10);

Reading run(
  String id, {
  DateTime? start,
  int minutes = 60,
  Map<Stat, num> values = const {Stat.time: 3600, Stat.distance: 10000},
  String kind = 'running',
}) {
  final from = (start ?? ten).millisecondsSinceEpoch;
  return Reading(id, kind, from, from + minutes * 60000, values);
}

void main() {
  late Harness h;
  late String activity;

  Importer import() => h.container.read(importer);

  Future<void> link(String id, String metric, [String? to]) async {
    await h.store.write([
      LinksCompanion(
        id: Value(id),
        activityId: Value(to ?? activity),
        metricId: Value(metric),
        deleted: const Value(false),
      ),
    ]);
  }

  Future<void> unlink(String id) => h.store.write([
    LinksCompanion(id: Value(id), deleted: const Value(true)),
  ]);

  Future<void> take(String source, List<Reading> readings) async {
    await import().take(source, readings);
    await h.settled();
  }

  Future<List<Tracked>> shown() =>
      watchTracked(h.store.db, h.store.db.entries.deleted.not()).first;

  Future<Values> only() async => (await shown()).single.values;

  /// What was earned with [activity] all together.
  Future<double> gained() async {
    final all = await (h.store.db.select(
      h.store.db.bookings,
    )..where((b) => b.deleted.not())).get();
    return all.fold<double>(0, (sum, b) => sum + b.amount);
  }

  Future<int> lines() async =>
      (await h.store.db.select(h.store.db.outbox).get()).length;

  Future<void> enter(DateTime at, Values values, {Tracked? old}) async {
    await h.container
        .read(trackingActions)
        .saveEntry(old: old, activityId: activity, at: at, sets: [values]);
    await h.settled();
  }

  setUp(() async {
    h = await Harness.create();
    h.container
      ..listen(measuresProvider, (_, _) {})
      ..listen(activitiesProvider, (_, _) {});
    activity = await h.container.read(trackingActions).addActivity('Laufen', [
      for (final m in await h.store.db.select(h.store.db.metrics).get())
        if (const ['time', 'distance'].contains(m.id)) m,
    ]);
    // Ten XP per kilometer.
    await h.store.write([
      const AccountsCompanion(
        id: Value('skill'),
        kind: Value(AccountKind.skill),
        name: Value('Ausdauer'),
      ),
      YieldsCompanion(
        id: const Value('y'),
        owner: Value(activity),
        account: const Value('skill'),
        metricId: const Value('distance'),
        unit: const Value('km'),
        amount: const Value(10),
      ),
    ]);
    await h.settled();
  });

  test('only what is linked is imported', () async {
    await take('garmin', [run('1')]);
    expect(await shown(), isEmpty);
    await link('garmin:running.distance', 'distance');
    await take('garmin', [run('1'), run('2', kind: 'cycling')]);
    expect(await only(), {'distance': 10000});
    final entry = (await shown()).single.entry;
    expect((entry.day, entry.source), ('2027-01-04', 'garmin:1'));
    expect(await gained(), 100);
  });

  test('importing twice changes nothing', () async {
    await link('garmin:running.distance', 'distance');
    await link('garmin:day.steps', 'steps');
    final all = [
      run('1'),
      Reading.day('2027-01-04', {Stat.steps: 8000}),
    ];
    await take('garmin', all);
    final before = await lines();
    await take('garmin', all);
    expect(await lines(), before);
    expect(await shown(), hasLength(2));
    expect(await gained(), 100);
  });

  test('later corrections of the service are taken over', () async {
    await link('garmin:running.distance', 'distance');
    await take('garmin', [run('1')]);
    await take('garmin', [
      run('1', values: {Stat.distance: 12000}),
    ]);
    expect(await only(), {'distance': 12000});
    expect(await gained(), 120);
  });

  test('changed links move what was imported', () async {
    await link('garmin:running.distance', 'distance');
    await take('garmin', [run('1')]);
    final other = await h.container
        .read(trackingActions)
        .addActivity('Sport', const []);
    await link('garmin:running.distance', 'distance', other);
    await take('garmin', [run('1')]);
    expect((await shown()).single.entry.activityId, other);
    expect(await gained(), 0);
    await unlink('garmin:running.distance');
    await take('garmin', [run('1')]);
    expect(await shown(), isEmpty);
    // And back again.
    await link('garmin:running.distance', 'distance');
    await take('garmin', [run('1')]);
    expect((await shown()).single.entry.activityId, activity);
    expect(await gained(), 100);
  });

  test('what was changed or deleted by hand stays', () async {
    await link('garmin:running.distance', 'distance');
    await link('garmin:running.time', 'time');
    await take('garmin', [run('1')]);
    await enter(ten, {
      'distance': 9000,
      'time': 3600,
    }, old: (await shown()).single);
    await take('garmin', [
      run('1', values: {Stat.distance: 11000, Stat.time: 3700}),
    ]);
    expect(await only(), {'distance': 9000, 'time': 3700});
    expect(await gained(), 90);

    final change = await h.container
        .read(trackingActions)
        .deleteEntry((await shown()).single.entry);
    await take('garmin', [run('1')]);
    expect(await shown(), isEmpty);
    expect(await gained(), 0);
    await change.undo();
    expect(await shown(), hasLength(1));
  });

  for (final importFirst in [true, false]) {
    test('one entry for both, import first: $importFirst', () async {
      await link('garmin:running.distance', 'distance');
      await link('garmin:running.time', 'time');
      if (importFirst) await take('garmin', [run('1')]);
      await enter(ten.add(const Duration(minutes: 70)), {'distance': 9500});
      if (!importFirst) await take('garmin', [run('1')]);
      final both = (await shown()).single;
      expect(both.entry.source, '');
      expect(both.values, {'distance': 9500, 'time': 3600});
      expect(await gained(), 95);

      final before = await lines();
      await take('garmin', [run('1')]);
      expect(await lines(), before);
      // A correction still arrives.
      await take('garmin', [
        run('1', values: {Stat.distance: 1, Stat.time: 3000}),
      ]);
      expect(await only(), {'distance': 9500, 'time': 3000});
    });
  }

  test('undoing an entry brings the import back', () async {
    await link('garmin:running.distance', 'distance');
    await take('garmin', [run('1')]);
    final change = await h.container
        .read(trackingActions)
        .saveEntry(
          activityId: activity,
          at: ten,
          sets: [
            {'distance': 9500},
          ],
        );
    await h.settled();
    expect(await gained(), 95);
    await change.undo();
    expect((await shown()).single.entry.source, 'garmin:1');
    expect(await gained(), 100);
  });

  test('deleting a merged entry deletes the workout', () async {
    await link('garmin:running.distance', 'distance');
    await link('garmin:running.time', 'time');
    await take('garmin', [run('1')]);
    await enter(ten, {'distance': 9500});
    final change = await h.container
        .read(trackingActions)
        .deleteEntry((await shown()).single.entry);
    await take('garmin', [run('1')]);
    expect(await shown(), isEmpty);
    expect(await gained(), 0);
    await change.undo();
    await take('garmin', [run('1')]);
    expect(await only(), {'distance': 9500, 'time': 3600});
    expect(await gained(), 95);
  });

  test('a tracked session absorbs the workout', () async {
    await link('garmin:running.distance', 'distance');
    final actions = h.container.read(trackingActions);
    final now = DateTime.now();
    await h.store.write([
      SessionsCompanion(
        id: const Value('s'),
        activityId: Value(activity),
        createdAt: Value(now.millisecondsSinceEpoch - 3600000),
      ),
    ]);
    await take('garmin', [
      run('1', start: now.subtract(const Duration(minutes: 58)), minutes: 55),
    ]);
    final session = await h.store.db.select(h.store.db.sessions).getSingle();
    await actions.finish(session, seconds: 3600);
    expect(await only(), {'time': 3600, 'distance': 10000});
    expect(await gained(), 100);
  });

  test('one entry without a length stands for one workout', () async {
    await link('garmin:running.distance', 'distance');
    await enter(ten.add(const Duration(minutes: 35)), {'time': 1800});
    await take('garmin', [
      run('1', minutes: 30),
      run('2', start: ten.add(const Duration(minutes: 60)), minutes: 30),
    ]);
    final all = await shown();
    expect(all, hasLength(2));
    expect(await gained(), 200);
    final before = await lines();
    await take('garmin', [
      run('1', minutes: 30),
      run('2', start: ten.add(const Duration(minutes: 60)), minutes: 30),
    ]);
    expect(await lines(), before);
  });

  test('of two services the better one counts', () async {
    await link('strava:run.distance', 'distance');
    await link('strava:run.climb', 'climb');
    await link('garmin:running.distance', 'distance');
    final strava = run(
      '7',
      kind: 'run',
      start: ten.add(const Duration(minutes: 1)),
      values: {Stat.distance: 10100, Stat.climb: 50},
    );
    await take('strava', [strava]);
    expect(await only(), {'distance': 10100, 'climb': 50});
    await take('garmin', [run('1')]);
    expect((await shown()).single.entry.source, 'garmin:1');
    expect(await only(), {'distance': 10000, 'climb': 50});
    expect(await gained(), 100);
    final before = await lines();
    await take('garmin', [run('1')]);
    await take('strava', [strava]);
    expect(await lines(), before);

    // By hand counts even more, and still knows both.
    await enter(ten, {'time': 60});
    expect(await only(), {'time': 60, 'distance': 10000, 'climb': 50});
    expect(await gained(), 100);
  });

  test('a hidden import returns when the better link is gone', () async {
    await link('strava:run.distance', 'distance');
    await link('garmin:running.distance', 'distance');
    await take('strava', [
      run('7', kind: 'run', values: {Stat.distance: 10100}),
    ]);
    await take('garmin', [run('1')]);
    expect(await only(), {'distance': 10000});
    await unlink('garmin:running.distance');
    await take('garmin', [run('1')]);
    expect((await shown()).single.entry.source, 'strava:7');
    expect(await gained(), 101);
    await link('garmin:running.distance', 'distance');
    await take('garmin', [run('1')]);
    expect((await shown()).single.entry.source, 'garmin:1');
    expect(await gained(), 100);
  });

  test('exercises of one workout stay next to each other', () async {
    await link('garmin:squat.reps', 'reps');
    await link('garmin:lunge.reps', 'reps');
    await take('garmin', [
      for (final kind in ['squat', 'lunge'])
        run('1/$kind', kind: kind, values: {Stat.reps: 10}),
    ]);
    expect(await shown(), hasLength(2));
  });

  test('totals of a day count once and beside workouts', () async {
    await link('garmin:running.distance', 'distance');
    await link('garmin:day.distance', 'distance');
    await link('health:day.distance', 'distance');
    final day = Reading.day('2027-01-04', {Stat.distance: 15000});
    await take('health', [day]);
    await take('garmin', [day, run('1', start: DateTime(2027, 1, 4, 0, 5))]);
    final sources = {for (final t in await shown()) t.entry.source};
    expect(sources, {'garmin:2027-01-04', 'garmin:1'});
  });

  test('two devices import the same', () async {
    final a = h, there = activity;
    await link('garmin:running.distance', 'distance');
    await take('garmin', [run('1')]);
    final b = await Harness.create();
    b.container
      ..listen(measuresProvider, (_, _) {})
      ..listen(activitiesProvider, (_, _) {});
    // B knows the links but not the entry yet.
    final all = await a.store.snapshot();
    await b.store.apply([
      for (final l in all)
        if (!const ['entries', 'entry_values', 'bookings'].contains(l['t'])) l,
    ]);
    await b.settled();
    await b.container.read(importer).take('garmin', [run('1')]);
    await b.settled();
    await b.store.apply(await a.store.snapshot());
    await a.store.apply(await b.store.snapshot());
    for (final x in [a, b]) {
      final all = await watchTracked(
        x.store.db,
        x.store.db.entries.deleted.not(),
      ).first;
      expect(all.single.values, {'distance': 10000});
      expect(all.single.entry.activityId, there);
    }
    Future<Map<Object, Object>> state(Harness x) async => {
      for (final l in await x.store.snapshot()) (l['t'], l['id']): l,
    };
    expect(await state(a), await state(b));
    expect(await gained(), 100);
  });

  group('requests', () {
    late FakeConnector fake;

    setUp(() async {
      fake = FakeConnector();
      h = await Harness.create(
        overrides: [
          connectorsProvider.overrideWithValue([fake]),
        ],
      );
      activity = await h.container
          .read(trackingActions)
          .addActivity('Laufen', const []);
      await h.settled();
    });

    test('new links work without a new request', () async {
      fake.readings = [run('1')];
      await import().run();
      expect(fake.asked, isEmpty, reason: 'not connected');
      await import().connect('garmin', 'key');
      expect(fake.asked, hasLength(1));
      expect(await shown(), isEmpty);
      await link('garmin:running.distance', 'distance');
      await import().run();
      expect(await only(), {'distance': 10000});
      await import().run();
      expect(fake.asked, hasLength(1));
      await import().run(all: true);
      expect(fake.asked, hasLength(2));
      final connection = h.container.listen(
        connectionProvider('garmin'),
        (_, _) {},
      );
      await h.settled();
      final state = connection.read().value!;
      expect(state.on, isTrue);
      expect(state.found['running.distance'], (10000, '2027-01-04'));
    });

    test('errors are shown and nothing is lost', () async {
      await import().connect('garmin', 'key');
      fake.error = const ConnectorException('Zugang abgelehnt');
      await import().run(all: true);
      expect(await h.store.local('garmin.error'), 'Zugang abgelehnt');
      fake.error = StateError('odd');
      await import().run(all: true);
      expect(await h.store.local('garmin.error'), 'Unerwartete Antwort');
      fake.error = null;
      await import().run(all: true);
      expect(await h.store.local('garmin.error'), isNull);
      await import().disconnect('garmin');
      expect(await h.store.local('garmin.key'), isNull);
    });

    group('after a failure', () {
      Future<Wait?> wait() async {
        final connection = h.container.listen(
          connectionProvider('garmin'),
          (_, _) {},
        );
        await h.settled();
        return connection.read().value!.wait;
      }

      int minutes(Wait? w) =>
          (w!.until.difference(DateTime.now()).inSeconds / 60).round();

      /// As if the wait was over.
      Future<void> later() async {
        final [_, count, busy] =
            jsonDecode((await h.store.local('garmin.wait'))!) as List;
        await h.store.setLocal('garmin.wait', jsonEncode([0, count, busy]));
      }

      test('nobody asks for longer and longer', () async {
        await import().connect('garmin', 'key');
        fake.error = const ConnectorException('Fehler 500');
        await import().run(now: true);
        expect(minutes(await wait()), 15);
        await import().run();
        await link('garmin:running.distance', 'distance');
        expect(fake.asked, hasLength(2), reason: 'waits');
        await later();
        await import().run();
        expect(minutes(await wait()), 30);
        await import().run(now: true);
        expect(fake.asked, hasLength(4), reason: 'by hand is fine');
        for (var i = 0; i < 9; i++) {
          await import().run(now: true);
        }
        expect(minutes(await wait()), 24 * 60);
        fake.error = null;
        await import().run(now: true);
        expect(await wait(), isNull);
      });

      test('a busy service is not asked by hand either', () async {
        fake.error = const BusyException(Duration(hours: 5));
        await import().connect('garmin', 'key');
        expect(minutes(await wait()), 300);
        expect(await h.store.local('garmin.error'), 'Zu viele Abrufe');
        await import().run(all: true);
        expect(fake.asked, hasLength(1));
        await import().connect('garmin', 'new key');
        expect(fake.asked, hasLength(2));
      });

      test('without a connection the next try is not delayed', () async {
        fake.error = ClientException('');
        await import().connect('garmin', 'key');
        expect(await wait(), isNull);
        await import().run();
        expect(fake.asked, hasLength(2));
      });

      test('a long import goes on where it stopped', () async {
        await h.store.write([
          const SettingsCompanion(
            id: Value('since:garmin'),
            value: Value('2020-01-01'),
          ),
        ]);
        await link('garmin:running.distance', 'distance');
        fake
          ..readings = [run('1')]
          ..onRead = (from) =>
              fake.error = from == '2021-12-31' ? const BusyException() : null;
        await import().connect('garmin', 'key');
        expect(fake.asked, [
          ('2020-01-01', '2020-12-30'),
          ('2020-12-31', '2021-12-30'),
          ('2021-12-31', '2022-12-30'),
        ]);
        expect(await only(), {'distance': 10000}, reason: 'kept');
        fake
          ..asked.clear()
          ..onRead = null
          ..error = null;
        await later();
        await import().run();
        expect(fake.asked.first.$1, '2021-12-31');
        expect(await h.store.local('garmin.part'), isNull);
        fake.asked.clear();
        await import().run(now: true);
        expect(fake.asked, hasLength(1), reason: 'only the last days');
      });
    });

    test('keys are not part of a backup', () async {
      await import().connect('garmin', 'very secret');
      expect(
        jsonEncode(await h.store.snapshot()),
        isNot(contains('very secret')),
      );
      final sent = await h.store.db.select(h.store.db.outbox).get();
      expect(sent.map((o) => o.line).join(), isNot(contains('very secret')));
    });
  });
}
