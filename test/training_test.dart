import 'package:fittodo/core/derived.dart';
import 'package:fittodo/core/routine.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/packs.dart';
import 'package:fittodo/data/routines.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/platform/background.dart';
import 'package:fittodo/platform/coach.dart';
import 'package:fittodo/platform/notifications.dart';
import 'package:fittodo/platform/publisher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

const _inputs = (
  time: 'time',
  distance: 'distance',
  reps: 'reps',
  weight: 'weight',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('de'));

  group('derived values', () {
    String show(Derived d, List<List<Values>> entries) {
      final m = DerivedMeasure(d, _inputs);
      return m.format(m.of(entries)!);
    }

    test('5 km in 25 min are 5:00 min/km', () {
      const run = {'time': 1500.0, 'distance': 5000.0};
      expect(
        show(Derived.pace, [
          [run],
        ]),
        '5:00 min/km',
      );
      expect(
        show(Derived.speed, [
          [run],
        ]),
        '12 km/h',
      );
    });

    test('several runs count by their length, incomplete ones not at all', () {
      expect(
        show(Derived.pace, [
          [
            {'time': 1500.0, 'distance': 5000.0},
          ],
          [
            {'time': 420.0, 'distance': 1000.0},
          ],
          [
            {'time': 3600.0},
          ],
        ]),
        '5:20 min/km',
      );
    });

    test('3 × 12 with 20 kg are a volume of 720 kg', () {
      const set = {'reps': 12.0, 'weight': 20000.0};
      const sets = [
        [set, set, set],
      ];
      expect(show(Derived.volume, sets), '720 kg');
      expect(show(Derived.oneRep, sets), '28 kg');
      expect(
        Derived.oneRep.of([
          [
            {'reps': 30.0, 'weight': 20000.0},
          ],
        ], _inputs),
        null,
        reason: 'far too many to tell',
      );
      expect(
        show(Derived.oneRep, [
          [
            {'reps': 1.0, 'weight': 60000.0},
          ],
        ]),
        '60 kg',
      );
    });
  });

  group('suggestions', () {
    Suggestion? after(
      List<(double, double)> sets, {
      double raise = 2.5,
      int after = 3,
      double full = 12,
    }) => suggest(
      [for (final (value, reached) in sets) (value: value, reached: reached)],
      raise: raise,
      after: after,
      full: full,
    );

    test('more after enough full sets', () {
      expect(after([(20, 12), (20, 12), (20, 13)]), (
        value: 22.5,
        raised: true,
      ));
      expect(after([(20, 12), (20, 12), (20, 11)]), (value: 20, raised: false));
      expect(after([]), null);
    });

    test('warming up neither helps nor hinders', () {
      expect(after([(10, 15), (20, 12), (20, 12), (20, 12)]), (
        value: 22.5,
        raised: true,
      ));
      expect(after([(10, 15), (20, 12), (20, 12)]), (value: 20, raised: false));
    });

    test('with a negative step less is better', () {
      expect(after([(30, 10), (30, 10)], raise: -5, after: 2, full: 10), (
        value: 25,
        raised: true,
      ));
      expect(after([(5, 10), (5, 10)], raise: -5, after: 2, full: 10), (
        value: 5,
        raised: false,
      ));
    });
  });

  group('plan', () {
    final circuit = planOf(
      [
        for (final a in ['a', 'b', 'c'])
          (activity: a, sets: 1, seconds: 40, rest: 20),
      ],
      rounds: 2,
      lead: 10,
      roundRest: 60,
    );

    test('nobody rests at the end', () {
      expect(
        [for (final p in circuit) '${p.kind.name[0]}${p.seconds}'].join(' '),
        'l10 w40 r20 w40 r20 w40 r60 w40 r20 w40 r20 w40',
      );
      expect(lengthOf(circuit), 10 + 6 * 40 + 4 * 20 + 60);
      expect(countOf(circuit, 7), '2 von 2');
      expect(
        Phase.encode(Phase.decode(Phase.encode(circuit))),
        Phase.encode(circuit),
      );
    });

    test('the position follows from the time', () {
      expect(positionIn(circuit, 0, 9.5), (index: 0, since: 9.5));
      expect(positionIn(circuit, 0, 10), (index: 1, since: 0));
      expect(positionIn(circuit, 0, 65), (index: 2, since: 15));
      expect(positionIn(circuit, 3, 65), (index: 5, since: 5));
      expect(positionIn(circuit, 0, 9999).index, circuit.length);
      const byHand = [Phase(PhaseKind.work), Phase(PhaseKind.rest, seconds: 5)];
      expect(positionIn(byHand, 0, 9999), (index: 0, since: 9999));
    });

    test('changes are said on time, with tones before', () {
      final cues = cuesOf(circuit, 0, 0, (p) => p.activity!, [10]);
      final said = {for (final (:at, :say) in cues) at ~/ 1000: ?say};
      expect(said[0], 'Gleich: a');
      expect(said[10], 'a, 40 Sekunden');
      expect(said[40], 'Noch 10 Sekunden');
      expect(said[50], 'Pause. Danach b');
      expect(said[380 + 10], 'Fertig');
      expect(
        [
          for (final (:at, :say) in cues)
            if (say == null && at <= 50000) at ~/ 1000,
        ],
        [7, 8, 9, 47, 48, 49],
      );
    });

    test('nothing is said beyond what ends by hand', () {
      final plan = planOf([(activity: 'a', sets: 2, seconds: null, rest: 30)]);
      expect(cuesOf(plan, 0, 0, (_) => 'a', [10]).map((c) => c.say), ['a']);
      expect(cuesOf(plan, 1, 0, (_) => 'a', [10]).map((c) => c.say), [
        'Pause', 'Noch 10 Sekunden', null, null, null, 'a', //
      ]);
    });

    test('times are read and written', () {
      expect(['90', '90 s', '1:30', '25 min', '2m', '0'].map(parseTime), [
        90,
        90,
        90,
        1500,
        120,
        0,
      ]);
      expect(['', 'bald', '1:3', '-5'].map(parseTime), everyElement(null));
      expect([40, 60, 90, 1500].map(shortTime), [
        '40 s', '1 min', '1:30 min', '25 min', //
      ]);
      expect([1, 60, 90].map(spoken), [
        '1 Sekunde', '1 Minute', '1 Minute 30 Sekunden', //
      ]);
    });
  });

  group('with data', () {
    late Harness h;
    late ProviderContainer c;

    setUp(() async {
      h = await Harness.create();
      c = h.container;
      await h.store.write([
        for (final (i, (id, name, metric)) in [
          ('squat', 'Kniebeugen', 'reps'),
          ('push', 'Liegestütze', 'reps'),
          ('plank', 'Plank', 'time'),
          ('bench', 'Bankdrücken', 'reps'),
        ].indexed) ...[
          ActivitiesCompanion(
            id: Value(id),
            name: Value(name),
            sort: Value(i.toDouble()),
            rest: Value(id == 'bench' ? 90 : null),
          ),
          ActivityMetricsCompanion(
            id: Value('$id:$metric'),
            activityId: Value(id),
            metricId: Value(metric),
          ),
        ],
        const ActivityMetricsCompanion(
          id: Value('bench:weight'),
          activityId: Value('bench'),
          metricId: Value('weight'),
          sort: Value(1),
          raise: Value(2500),
          raiseAt: Value(12),
        ),
      ]);
      await reload(c);
    });

    TrackingActions tracking() => c.read(trackingActions);
    RoutineActions routines() => c.read(routineActions);
    Session session() => c.read(sessionsProvider).value!.single;
    int now() => DateTime.now().millisecondsSinceEpoch;

    /// As if the session had started so much earlier.
    Future<void> pass(int seconds) async {
      final s = session();
      await h.store.write([
        SessionsCompanion(
          id: Value(s.id),
          runningSince: Value(s.runningSince! - seconds * 1000),
        ),
      ]);
      await h.settled();
    }

    Future<List<Tracked>> entries() =>
        watchTracked(h.store.db, h.store.db.entries.day.isNotValue('')).first;

    Future<String> start(
      List<String?> activities, {
      int rounds = 1,
      int? seconds = 40,
      String? taskId,
    }) async {
      final id = await routines().add(
        'Zirkel',
        activities,
        rounds: rounds,
        seconds: seconds,
      );
      await h.settled();
      final r = c.read(routinesProvider).value!.singleWhere((r) => r.id == id);
      final s = await routines().start(r, taskId: taskId);
      await h.settled();
      return s!;
    }

    Future<Map<String, Object?>> plan() async {
      await reload(c);
      return c.read(coach).plan();
    }

    Future<Note?> note(String kind) async {
      await reload(c);
      return (await c.read(publisher).notes())
          .where((n) => n.key.startsWith('$kind:'))
          .firstOrNull;
    }

    test('a circuit runs through on its own', () async {
      final id = await start(['squat', 'push', 'plank']);
      final begin = session().runningSince!;
      final cues = ((await plan())['cues']! as List).cast<Map>();
      final said = {
        for (final cue in cues) (cue['at'] as int) - begin: ?cue['say'],
      };
      expect(said[10000], 'Kniebeugen, 40 Sekunden');
      expect(said[50000], 'Pause. Danach Liegestütze');
      expect(said[70000], 'Liegestütze, 40 Sekunden');
      expect(said[130000], 'Plank, 40 Sekunden');
      expect(cues.last, {
        'at': begin + 170000,
        'say': 'Fertig',
        'run': 'over:$id',
      });
      // The notification follows from one phase to the next.
      expect(
        [for (final cue in cues) ?cue['title']],
        [
          'Bereit machen',
          'Kniebeugen',
          'Pause',
          'Liegestütze',
          'Pause',
          'Plank',
        ],
      );
      expect((await note('run'))!.title, 'Bereit machen');

      await runAlone(c, 'over:$id');
      expect(await entries(), isEmpty, reason: 'not over yet');
      await pass(171);
      await runAlone(c, 'over:$id');
      final all = {for (final t in await entries()) t.entry.activityId: t};
      expect(all.keys, unorderedEquals(['squat', 'push', 'plank']));
      expect(all.values.map((t) => t.values), everyElement({'time': 40.0}));
      expect(
        all['push']!.entry.startedAt - all['squat']!.entry.startedAt,
        60000,
      );
      expect(c.read(sessionsProvider).value, isEmpty);
      expect((await plan()), {'cues': <Object>[]});
      expect(await h.store.local('guided'), null);
    });

    test('two devices make the same entries', () async {
      await start(['squat', 'plank']);
      await pass(500);
      final s = session();
      await routines().finish(s);
      final first = (await entries()).map((t) => t.entry.id).toSet();
      await h.store.write([
        SessionsCompanion(id: Value(s.id), deleted: const Value(false)),
      ]);
      await h.settled();
      await routines().finish(session());
      expect((await entries()).map((t) => t.entry.id).toSet(), first);
    });

    test('undo brings the routine back without saving it again', () async {
      await start(['plank']);
      await pass(500);
      // The page and the service ask at the same time.
      final [change, same] = await Future.wait([
        routines().finish(session()),
        routines().finish(session()),
      ]);
      expect(same, change);
      await h.settled();
      await change.undo();
      await h.settled();
      expect(await entries(), isEmpty);
      expect(c.read(sessionsProvider).value, hasLength(1));
      expect(await routines().finishOver(), null);
    });

    test('only the device that guides a routine saves and speaks', () async {
      await start(['plank']);
      await h.store.setLocal('guided', null);
      await pass(500);
      expect(await routines().finishOver(), null);
      expect(await plan(), {'cues': <Object>[]});
    });

    test('counted during the break it belongs to what was done', () async {
      final id = await start(['squat', 'push'], rounds: 2);
      await pass(15);
      final at = session().workAt(now())!;
      await routines().setValue(id, at, 'reps', (old) => (old ?? 0) + 15);
      await pass(40);
      expect(session().workAt(now()), at);
      await routines().setValue(id, at, 'reps', (old) => (old ?? 0) + 1);
      await pass(120);
      await routines().setValue(id, 5, 'reps', (_) => 9);
      await h.settled();
      await routines().finish(session());
      final all = {for (final t in await entries()) t.entry.activityId: t};
      expect(all['squat']!.sets, [
        {'reps': 16.0},
        {'reps': 9.0},
      ]);
      expect(all['push']!.values['time'], 40);
    });

    test('back, pause and next', () async {
      final id = await start(['squat', 'push'], seconds: null);
      expect(session().positionAt(now()).index, 0);
      await routines().next(id);
      await h.settled();
      expect(session().positionAt(now()).index, 1);
      await pass(300);
      await tracking().pause(session());
      await h.settled();
      expect(
        (session().running, session().positionAt(now()).index),
        (false, 1),
      );
      expect((await note('run'))!.actions.values, ['Fortsetzen', 'Speichern']);
      await routines().back(id);
      await h.settled();
      expect(session().positionAt(now()).index, 1, reason: 'begins again');
      expect(session().elapsed(now()), lessThan(2));
      await routines().back(id);
      await h.settled();
      expect(session().positionAt(now()).index, 0);
      for (var i = 0; i < 4; i++) {
        await routines().next(id);
        await h.settled();
      }
      expect(session().isOver(now()), true);
    });

    test('a pomodoro counts for its task', () async {
      final task = await h.add('Steuer');
      await start([null], rounds: 4, seconds: 1500, taskId: task);
      await pass(4 * 1520);
      expect((await note('run'))!.body, 'Fertig');
      await routines().finishOver();
      final entry = (await entries()).single;
      expect(entry.entry.taskId, task);
      expect(entry.values, {'time': 6000});
      expect(entry.describe(const []), '1:40:00 h');
    });

    test('after a set the break runs and is heard', () async {
      final id = await tracking().open(
        const SessionsCompanion(activityId: Value('bench')),
      );
      await tracking().count(id, 'reps', 12);
      await h.settled();
      expect((await note('run'))!.actions.values, contains('Satz fertig'));
      await runAlone(c, 'set:$id');
      await h.settled();
      final end = session().restUntil!;
      expect(end - now(), closeTo(90000, 3000));
      final alarm = (await note('rest'))!;
      expect((alarm.title, alarm.at), ('Pause vorbei', end));
      expect(alarm.body, 'Bankdrücken · Satz 2');
      final running = (await note('run'))!;
      expect(running.clock!.when, end);
      expect(running.body, startsWith('Satzpause'));
      // Android turns it into that on its own.
      final after = running.after!;
      expect((after.at, after.id, after.clock), (end, running.id, null));
      expect(after.body, isNot(contains('Satzpause')));
      expect(after.actions, running.actions);

      // Without the training mode only the alarm is heard.
      expect((await plan())['cues'], isEmpty);
      await routines().attend(id);
      final cues = ((await plan())['cues']! as List).cast<Map>();
      expect(cues.last, {'at': end, 'say': 'Pause vorbei. Satz 2'});

      await tracking().rest(session(), 30);
      await h.settled();
      expect(session().restUntil, end + 30000);
      await tracking().rest(session());
      await h.settled();
      expect(await note('rest'), null);
    });

    test('the clock goes on after a break', () async {
      await tracking().start(
        await tracking().open(
          const SessionsCompanion(activityId: Value('plank')),
        ),
      );
      await h.settled();
      final since = session().runningSince!, end = now() + 60000;
      SessionsCompanion change({int? target, int? rest}) => SessionsCompanion(
        id: Value(session().id),
        restUntil: Value(rest ?? end),
        mode: Value(target == null ? TimeMode.stopwatch : TimeMode.timer),
        target: Value(target?.toDouble()),
        overflow: const Value(false),
      );
      await h.store.write([change()]);
      final up = (await note('run'))!.after!;
      expect((up.at, up.clock), (end, (when: since, down: false, end: null)));

      await h.store.write([change(target: 300)]);
      final down = (await note('run'))!.after!, zero = since + 300000;
      expect(down.clock, (when: zero, down: true, end: zero));

      // The timer ends before the break does, then nothing is left to show.
      await h.store.write([change(target: 30)]);
      final last = (await note('run'))!;
      expect((last.after, last.clock!.end), (null, end));
    });

    test('nobody sees a routine paused while it starts or goes on', () async {
      final seen = <bool>[];
      c.listen(sessionsProvider, (_, next) {
        seen.addAll([for (final s in next.value ?? <Session>[]) s.running]);
      });
      final id = await start(['squat', 'push']);
      expect(seen, isNotEmpty);
      expect(seen, everyElement(true));

      await tracking().pause(session());
      await h.settled();
      seen.clear();
      await routines().next(id);
      await h.settled();
      expect(session().phase, 1);
      expect(seen, isNotEmpty);
      expect(seen, everyElement(true));
    });

    test('only tones, or the training mode of another session', () async {
      final circuit = await start(['plank']);
      await routines().attend('other');
      expect(await h.store.local('guided'), circuit);
      await h.store.write([
        const SettingsCompanion(id: Value('voice'), value: Value('tones')),
      ]);
      final cues = ((await plan())['cues']! as List).cast<Map>();
      expect(cues.every((cue) => cue['say'] == null), true);
      expect(cues.where((cue) => cue['tone'] != null), isNotEmpty);
    });

    test('three full sets suggest 2,5 kg more', () async {
      c.listen(suggestionsProvider('bench'), (_, _) {});
      Future<Suggestion?> after(List<double> reps) async {
        await tracking().saveEntry(
          activityId: 'bench',
          at: DateTime.now(),
          sets: [
            for (final r in reps) {'reps': r, 'weight': 20000},
          ],
        );
        await h.settled();
        return c.read(suggestionsProvider('bench'))['weight'];
      }

      expect(await after([12, 12, 11]), (value: 20000.0, raised: false));
      expect(await after([12, 12, 12]), (value: 22500.0, raised: true));
    });

    test('a routine is passed on with its activities', () async {
      await start(['squat', 'push'], rounds: 3);
      final own = await c.read(packActions).present(mainProfile);
      final item = own.items.values.singleWhere(
        (i) => i.kind == PackKind.routines,
      );
      final pack = Pack.decode(own.only([item.id], name: 'Zirkel').encode());
      final other = await Harness.create();
      await reload(other.container);
      other.container.listen(routineStepsProvider, (_, _) {});
      await other.container.read(packActions).import(pack, mainProfile);
      await other.settled();
      final r = other.container.read(routinesProvider).value!.single;
      expect((r.name, r.rounds), ('Zirkel', 3));
      expect(other.container.read(routineActions).planFor(r), hasLength(12));

      pack.rows['routines']!.single['rounds'] = 1000000;
      expect(() => pack.check(other.store.db), throwsA(isA<PackException>()));
    });
  });
}
