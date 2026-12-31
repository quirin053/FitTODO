import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fittodo/core/correlation.dart';
import 'package:fittodo/core/dates.dart';
import 'package:fittodo/core/period.dart';
import 'package:fittodo/core/timeline.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/queries.dart';
import 'package:fittodo/data/stats.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/task_stats.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _hour = 3600000;

/// The evaluation: axis of the day, year, comparison, tasks and queries.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('axis of a day', () {
    List<(String, int, int)> lanes(
      Map<String, (int, int)> items, {
      int least = 0,
    }) => [
      for (final s in layOut(items.keys, span: (k) => items[k]!, least: least))
        (s.item, s.lane, s.lanes),
    ];

    test('only what overlaps stands side by side', () {
      expect(lanes({'a': (0, 10), 'b': (5, 8), 'c': (8, 12), 'd': (12, 20)}), [
        ('a', 0, 2),
        ('b', 1, 2),
        ('c', 1, 2),
        ('d', 0, 1),
      ]);
    });

    test('something short takes the room it needs', () {
      expect(lanes({'a': (0, 1), 'b': (2, 9)}), [('a', 0, 1), ('b', 0, 1)]);
      expect(lanes({'a': (0, 1), 'b': (2, 9)}, least: 5), [
        ('a', 0, 2),
        ('b', 1, 2),
      ]);
    });

    test('spans and gaps cover it completely', () {
      expect(gapsIn(const [], 0, 24), [(0, 24)]);
      expect(gapsIn([(-3, 2)], 0, 24), [(2, 24)]);
      expect(gapsIn([(10, 12), (4, 8), (5, 6), (12, 12), (20, 30)], 0, 24), [
        (0, 4),
        (8, 10),
        (12, 20),
      ]);
      expect(gapsIn([(0, 24)], 0, 24), isEmpty);
    });

    test('an entry with only a length gets an end', () {
      expect(spanOf(0, 2 * _hour, 3600, null), (0, 2 * _hour), reason: 'pause');
      expect(spanOf(0, 0, 3600, 5 * _hour), (0, _hour));
      expect(spanOf(0, 0, 3600, null), (0, _hour));
      expect(spanOf(5 * _hour, 5 * _hour, 3600, 5 * _hour), (
        4 * _hour,
        5 * _hour,
      ), reason: 'entered right after it was done');
    });
  });

  group('two metrics', () {
    List<Point> points(int n, double Function(int) y) => [
      for (var i = 0; i < n; i++) (span: '$i', x: i.toDouble(), y: y(i)),
    ];

    test('know how they move together', () {
      final up = relate(points(12, (i) => 3 + 2.0 * i))!;
      expect(up.r, closeTo(1, 1e-9));
      expect(up.slope, closeTo(2, 1e-9));
      expect(up.start, closeTo(3, 1e-9));
      expect(up.middle, 6);
      expect(up.below, 8);
      expect(up.above, 20);
      expect(relate(points(12, (i) => -1.0 * i))!.r, closeTo(-1, 1e-9));
    });

    test('say nothing without enough points or without a change', () {
      expect(relate(points(2, (i) => i.toDouble())), isNull);
      expect(relate(points(12, (_) => .1)), isNull);
      expect(isClear(.99, fewPoints - 1), isFalse);
      expect(isClear(.5, 100), isTrue);
      expect(isClear(-.5, 100), isTrue);
      expect(isClear(.15, 100), isFalse);
    });

    test('meet on the day after', () {
      final a = {'2026-12-30': 1.0, '2026-12-31': 2.0, '2027-01-01': 3.0};
      final b = {'2026-12-31': 10.0, '2027-01-01': 20.0, '2027-01-02': 30.0};
      expect(
        pairUp(
          a,
          b,
          where: (s) => s != '2026-12-31',
          partner: (s) => addDays(s, 1),
          known: (s) => s != '2027-01-02',
        ),
        [(span: '2026-12-30', x: 1.0, y: 10.0)],
      );
    });

    test('a comparison survives as a setting', () {
      const p = Pairing(
        a: (activityId: null, metric: 'time'),
        b: (activityId: 'x-1', metric: 'distance'),
        period: Period.week,
        later: 1,
        days: 0,
        zero: true,
      );
      final q = Pairing.decode(p.encode());
      expect((q.a, q.b, q.period), (p.a, p.b, p.period));
      expect((q.later, q.days, q.zero), (1, 0, true));
      expect(Pairing.decode('nonsense').a, isNull);
    });
  });

  group('entries', () {
    late Harness h;
    setUp(() async {
      h = await Harness.create(today: '2026-12-31');
      await h.store.write([
        for (final (id, metric) in [('run', 'distance'), ('bed', 'time')]) ...[
          ActivitiesCompanion(id: Value(id), name: Value(id)),
          ActivityMetricsCompanion(
            id: Value('$id:$metric'),
            activityId: Value(id),
            metricId: Value(metric),
          ),
        ],
      ]);
      h.container
        ..listen(ownActivitiesProvider, (_, _) {})
        ..listen(timeMetricsProvider, (_, _) {})
        ..listen(shownMeasuresProvider, (_, _) {});
      await h.settled();
    });
    Future<void> track(
      String activity,
      DateTime at,
      Map<String, double> values, {
      DateTime? until,
    }) async {
      await h.container
          .read(trackingActions)
          .saveEntry(
            activityId: activity,
            at: at,
            until: until,
            sets: [values],
          );
    }

    Future<T> read<T>(ProviderListenable<T> provider) async {
      h.container.listen(provider, (_, _) {});
      await h.settled();
      return h.container.read(provider);
    }

    test('a night stands on both days it touches', () async {
      await track('bed', DateTime(2026, 12, 29, 23), {
        'time': 7 * 3600,
      }, until: DateTime(2026, 12, 30, 6));
      for (final (day, count) in [
        ('2026-12-28', 0),
        ('2026-12-29', 1),
        ('2026-12-30', 1),
        ('2026-12-31', 0),
      ]) {
        final all = await read<List<Tracked>?>(dayEntriesProvider(day));
        expect(all, hasLength(count), reason: day);
      }
      final (from, to) = boundsOf('2026-12-30', 4);
      expect(to - from, 24 * _hour);
      expect(DateTime.fromMillisecondsSinceEpoch(from).hour, 4);
    });

    test('months, days and the year have the same sum', () async {
      for (var i = 0; i < 40; i++) {
        await track('run', DateTime(2026, 1 + i % 12, 1 + i % 28, 9), {
          'distance': 1000.0 + i,
        });
      }
      final all = (await read<List<Tracked>?>(
        shownSpanProvider((
          activityId: 'run',
          from: '2026-01-01',
          to: '2027-01-01',
        )),
      ))!;
      final m = h.container.read(shownMeasuresProvider)['run']!.first;
      final year = totalsOf(all, m, Period.year);
      expect(year, {'2026-01-01': 40 * 1000 + 780});
      for (final p in [Period.day, Period.week, Period.month]) {
        expect(
          totalsOf(all, m, p).values.reduce((a, b) => a + b),
          year.values.single,
        );
      }
      expect(totalsOf(all, m, Period.month), hasLength(12));
      expect(
        totalsOf(all, m, Period.day, zero: true, until: '2026-12-31'),
        hasLength(364),
      );
    });

    test('sleep and training meet on their days', () async {
      for (var i = 1; i <= 12; i++) {
        final day = DateTime(2026, 12, i, 7);
        await track('bed', day, {'time': 3600.0 * (5 + i / 4)});
        if (i != 5) await track('run', day, {'distance': 1000.0 * i});
      }
      // Today is not over.
      await track('bed', DateTime(2026, 12, 31, 7), {'time': 3600});
      await track('run', DateTime(2026, 12, 31, 7), {'distance': 1000});
      const p = Pairing(
        a: (activityId: 'bed', metric: 'time'),
        b: (activityId: 'run', metric: 'distance'),
      );
      final same = (await read<List<Point>?>(pointsProvider(p)))!;
      expect(same, hasLength(11));
      expect(relate(same)!.r, closeTo(1, 1e-9));
      final after = (await read<List<Point>?>(
        pointsProvider(p.copyWith(later: 1)),
      ))!;
      expect(after.first, (span: '2026-12-01', x: 3600 * 5.25, y: 2000.0));
      final zero = (await read<List<Point>?>(
        pointsProvider(p.copyWith(zero: true)),
      ))!;
      expect(zero, hasLength(30));
      expect(zero[4].y, 0);
    });
  });

  group('tasks', () {
    final at = DateTime(2026, 12, 30, 15);
    TasksCompanion closed(
      String id, {
      Status status = Status.done,
      String? due,
      int? estimate,
      DateTime? when,
    }) => TasksCompanion(
      id: Value(id),
      title: Value(id),
      status: Value(status),
      closedAt: Value((when ?? at).millisecondsSinceEpoch),
      due: Value(due),
      estimate: Value(estimate),
    );

    test('are counted by list and tag', () async {
      final h = await Harness.create(today: '2026-12-31');
      await h.store.write([
        for (final l in ['A', 'B'])
          TaskListsCompanion(id: Value(l), name: Value(l)),
        const TagsCompanion(id: Value('x'), name: Value('x')),
        const ActivitiesCompanion(id: Value('w'), name: Value('w')),
        closed('one', due: '2026-12-30', estimate: 3600),
        closed('two', due: '2026-12-30T14:00', estimate: 1800),
        closed('three', due: '2026-12-29'),
        // Noticed today, but it was due before.
        closed(
          'miss',
          status: Status.missed,
          due: '2026-12-22',
          when: DateTime(2026, 12, 31),
        ),
        closed('drop', status: Status.dropped),
        for (final (t, l) in [('one', 'A'), ('one', 'B'), ('two', 'A')])
          ListEntriesCompanion(
            id: Value('$t:$l'),
            taskId: Value(t),
            listId: Value(l),
          ),
        const TaggingsCompanion(
          id: Value('one:x'),
          owner: Value('one'),
          tagId: Value('x'),
        ),
        for (final (t, seconds) in [('one', 5400.0), ('two', 2700.0)]) ...[
          EntriesCompanion(
            id: Value('e$t'),
            activityId: const Value('w'),
            taskId: Value(t),
            day: const Value('2026-12-30'),
            startedAt: Value(at.millisecondsSinceEpoch),
          ),
          EntryValuesCompanion(
            id: Value('e$t:time:0'),
            entryId: Value('e$t'),
            metricId: const Value('time'),
            value: Value(seconds),
          ),
        ],
      ]);
      h.container.listen(taskStatsProvider, (_, _) {});
      await h.settled();
      final s = h.container.read(taskStatsProvider)!;
      Set<String> of(TaskFigure f, [String week = '2026-12-28']) => {
        for (final t in s.of(f, Period.week, week)) t.id,
      };
      expect(of(TaskFigure.done), {'one', 'two', 'three'});
      expect(of(TaskFigure.missed), isEmpty);
      expect(of(TaskFigure.missed, '2026-12-21'), {'miss'});
      expect(of(TaskFigure.dropped), {'drop'});

      final due = s.of(TaskFigure.onTime, Period.week, '2026-12-28');
      expect(due.where(s.isOnTime).single.id, 'one');
      expect(s.value(TaskFigure.onTime, due), closeTo(1 / 3, 1e-9));
      final planned = s.of(TaskFigure.effort, Period.month, '2026-12-01');
      expect(s.effort(planned), (expected: 5400.0, spent: 8100.0));
      expect(s.value(TaskFigure.effort, planned), 1.5);
      expect(s.value(TaskFigure.effort, const []), isNull);

      final done = s.of(TaskFigure.done, Period.week, '2026-12-28');
      expect(s.byList(done).map((k, v) => MapEntry(k, v.length)), {
        'A': 2,
        'B': 1,
        null: 1,
      });
      expect(s.byTag(done).map((k, v) => MapEntry(k, v.length)), {
        'x': 1,
        null: 2,
      });
    });

    test('each time one is put off counts', () async {
      var now = DateTime(2026, 12, 1, 12);
      final db = Db(NativeDatabase.memory());
      addTearDown(db.close);
      final store = await Store.open(db, now: () => now);
      Future<void> plan(String? planned, String? due) async {
        now = now.add(const Duration(days: 1));
        await store.write([
          TasksCompanion(
            id: const Value('t'),
            plannedStart: Value(planned),
            due: Value(due),
          ),
        ]);
      }

      await plan('2026-12-05', null);
      expect(await delaysOf(db), isEmpty);
      await plan('2026-12-08', null);
      await plan('2026-12-07', null); // earlier
      await plan('2026-12-07', '2026-12-10'); // a date where none was
      await plan('2026-12-09', '2026-12-20'); // both, that is one
      await plan(null, '2026-12-20');
      final all = await delaysOf(db)
        ..sort((a, b) => a.at - b.at);
      expect(
        [
          for (final d in all)
            (dayOf(DateTime.fromMillisecondsSinceEpoch(d.at)), d.days),
        ],
        [('2026-12-03', 3), ('2026-12-06', 10)],
      );
    });
  });

  group('queries', () {
    late Directory dir;
    late Store store;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('fittodo_sql');
      store = await Store.open(
        Db(NativeDatabase.createInBackground(File('${dir.path}/a.db'))),
      );
      await store.write([
        for (final (id, title) in [('1', 'Müll'), ('2', 'Bad\tputzen')])
          TasksCompanion(id: Value(id), title: Value(title)),
      ]);
    });
    tearDown(() async {
      await store.db.close();
      await dir.delete(recursive: true);
    });
    Matcher fails(String text) => throwsA(
      isA<QueryError>().having((e) => e.message, 'message', contains(text)),
    );

    test('return rows', () async {
      final r = await query(
        store.db,
        '-- all\n/* of */ SELECT title, 1.5 AS n FROM tasks ORDER BY id;',
      ).result;
      expect(r.columns, ['title', 'n']);
      expect(r.rows, [
        ['Müll', 1.5],
        ['Bad\tputzen', 1.5],
      ]);
      expect(r.charted, 1);
      expect(r.text, 'title\tn\nMüll\t1,5\nBad putzen\t1,5');
      final many = await query(
        store.db,
        'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
        'WHERE i < 5000) SELECT i FROM n',
      ).result;
      expect(
        (many.rows.length, many.more, many.charted),
        (rowLimit, true, null),
      );
    });

    test('cannot write', () async {
      for (final sql in [
        "UPDATE tasks SET title = 'x'",
        'DELETE FROM tasks',
        'DROP TABLE tasks',
        'PRAGMA user_version = 1',
        "ATTACH 'x.db' AS x",
        '',
      ]) {
        await expectLater(
          query(store.db, sql).result,
          fails('Nur lesende'),
          reason: sql,
        );
      }
      const hidden = 'WITH a AS (SELECT 1) DELETE FROM tasks';
      await expectLater(query(store.db, hidden).result, fails('readonly'));
      await expectLater(
        query(store.db, 'SELECT 1; DELETE FROM tasks').result,
        throwsA(anything),
      );
      await expectLater(query(store.db, 'SELECT x').result, fails('x'));

      final memory = Db(NativeDatabase.memory());
      addTearDown(memory.close);
      await expectLater(query(memory, hidden).result, fails('readonly'));
      // Everything else may write again afterwards.
      await (await Store.open(memory))
          .write([const TasksCompanion(id: Value('t'))]);
      expect(await store.db.select(store.db.tasks).get(), hasLength(2));
    });

    test('stop when asked', () async {
      final endless = query(
        store.db,
        'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n) '
        'SELECT COUNT(*) FROM n',
      );
      final failed = expectLater(endless.result, fails('Abgebrochen'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      // The app is not blocked meanwhile.
      await store.write([const TasksCompanion(id: Value('3'))]);
      endless.stop();
      await failed;
    });

    test('are saved, and the examples work', () async {
      for (final q in exampleQueries) {
        expect((await query(store.db, q.sql).result).more, isFalse);
      }
      final h = await Harness.create();
      h.container.listen(queriesProvider, (_, _) {});
      const q = SavedQuery('q', 'Alles', 'SELECT 1', QueryView.line);
      await h.store.write([q.row]);
      await h.settled();
      final saved = h.container.read(queriesProvider).value!.single;
      expect(
        (saved.id, saved.name, saved.sql, saved.view),
        ('q', 'Alles', 'SELECT 1', QueryView.line),
      );
      await h.store.write([q.gone]);
      await h.settled();
      expect(h.container.read(queriesProvider).value, isEmpty);
      expect(tablesOf(h.store.db)['tasks'], contains('planned_start'));
    });
  });
}
