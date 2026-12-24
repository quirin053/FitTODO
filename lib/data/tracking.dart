import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import '../core/units.dart';
import 'db.dart';
import 'ledger.dart';
import 'providers.dart';
import 'store.dart';
import 'task_actions.dart';

final activitiesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.activities)
        ..where((a) => a.deleted.not())
        ..orderBy([(a) => OrderingTerm(expression: a.sort)]))
      .watch();
});

final metricsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.metrics)
        ..where((m) => m.deleted.not())
        ..orderBy([(m) => OrderingTerm(expression: m.sort)]))
      .watch();
});

final activityMetricsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.activityMetrics)
        ..where((m) => m.deleted.not())
        ..orderBy([(m) => OrderingTerm(expression: m.sort)]))
      .watch();
});

final sessionsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.sessions)
        ..where((s) => s.deleted.not())
        ..orderBy([(s) => OrderingTerm(expression: s.createdAt)]))
      .watch();
});

/// A metric as one activity uses it.
class Measure {
  const Measure(this.metric, [this.setup]);

  final Metric metric;
  final ActivityMetric? setup;

  String get id => metric.id;
  String get name => metric.name;
  Dimension get dimension => metric.dimension;
  String get unit => setup?.unit ?? metric.unit;
  TimeMode get mode => setup?.mode ?? TimeMode.stopwatch;
  bool get overflow => setup?.overflow ?? true;
  bool get isTime => dimension == Dimension.time;

  /// Quick buttons in the display unit.
  List<double> get steps => (setup?.steps ?? defaultSteps(dimension))
      .split(' ')
      .map(parseNumber)
      .nonNulls
      .toList();

  double toBase(double shown) => shown * dimension.factor(unit);
  double toShown(double base) => base / dimension.factor(unit);
  String format(double base) => dimension.format(base, unit);

  static String defaultSteps(Dimension d) => switch (d) {
    Dimension.time || Dimension.count => '1 5 10',
    Dimension.distance => '0,5 1 5',
    Dimension.mass => '1 2,5 10',
    Dimension.volume || Dimension.energy => '100 250 500',
  };
}

/// Measures per activity id. Without an activity only time is tracked.
final measuresProvider = Provider((ref) {
  final metrics = {
    for (final m in ref.watch(metricsProvider).value ?? <Metric>[]) m.id: m,
  };
  final result = <String?, List<Measure>>{
    if (metrics['time'] case final time?) null: [Measure(time)],
  };
  for (final a
      in ref.watch(activityMetricsProvider).value ?? <ActivityMetric>[]) {
    if (metrics[a.metricId] case final metric?) {
      (result[a.activityId] ??= []).add(Measure(metric, a));
    }
  }
  return result;
});

/// An entry with its values by metric id.
class Tracked {
  Tracked(this.entry, this.values);
  final Entry entry;
  final Map<String, double> values;
}

typedef Origin = ({String? activityId, String? taskId});

/// Last and best value per metric of an activity.
final recordsProvider = Provider.autoDispose
    .family<Map<String, ({double last, double best})>, String?>((ref, id) {
      final result = <String, ({double last, double best})>{};
      if (id == null) return result;
      final origin = (activityId: id, taskId: null);
      for (final t in ref.watch(trackedProvider(origin)).value ?? <Tracked>[]) {
        for (final MapEntry(:key, :value) in t.values.entries) {
          final old = result[key];
          result[key] = (
            last: old?.last ?? value,
            best: max(old?.best ?? 0, value),
          );
        }
      }
      return result;
    });

/// Hours after which a session was probably forgotten.
final longSessionProvider = Provider(
  (ref) =>
      int.tryParse(ref.watch(settingsProvider).value?['longSession'] ?? '') ??
      4,
);

/// Latest entries of an activity or a task.
final trackedProvider = StreamProvider.autoDispose
    .family<List<Tracked>, Origin>((ref, origin) {
      final db = ref.watch(storeProvider).db;
      final e = db.entries, v = db.entryValues;
      final query =
          db.select(e).join([
              leftOuterJoin(v, v.entryId.equalsExp(e.id) & v.deleted.not()),
            ])
            ..where(
              e.deleted.not() &
                  (origin.taskId == null
                      ? e.activityId.equalsNullable(origin.activityId)
                      : e.taskId.equalsNullable(origin.taskId)),
            )
            ..orderBy([OrderingTerm.desc(e.startedAt)]);
      return query.watch().map((rows) {
        final result = <String, Tracked>{};
        for (final row in rows) {
          final entry = row.readTable(e), value = row.readTableOrNull(v);
          final tracked = result[entry.id] ??= Tracked(entry, {});
          if (value != null) {
            tracked.values.update(
              value.metricId,
              (sum) => sum + value.value,
              ifAbsent: () => value.value,
            );
          }
        }
        return result.values.toList();
      });
    });

extension SessionTime on Session {
  bool get running => runningSince != null;

  /// Seconds collected until [now].
  double elapsed(int now) =>
      (collected + (running ? max(0, now - runningSince!) : 0)) / 1000;

  /// What counts: a timer without overflow stops at its end.
  double counted(int now) =>
      mode == TimeMode.timer && !overflow && target != null
      ? min(elapsed(now), target!)
      : elapsed(now);

  Map<String, double> get values => (jsonDecode(draft) as Map).map(
    (k, v) => MapEntry(k as String, (v as num).toDouble()),
  );
}

final trackingActions = Provider(TrackingActions.new);

class TrackingActions {
  TrackingActions(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);
  int get now => DateTime.now().millisecondsSinceEpoch;

  String titleOf(Session s) =>
      (ref.read(activitiesProvider).value ?? <Activity>[])
          .where((a) => a.id == s.activityId)
          .firstOrNull
          ?.name ??
      ref.read(treeProvider).byId[s.taskId]?.title ??
      'Sitzung';

  /// What a single button can count.
  Measure? counterOf(Session s) =>
      (ref.read(measuresProvider)[s.activityId] ?? <Measure>[])
          .where((m) => !m.isTime && m.steps.isNotEmpty)
          .firstOrNull;

  Future<Change> save(Session s, SessionsCompanion changes) =>
      store.write([changes.copyWith(id: Value(s.id))]);

  Future<String> open(SessionsCompanion session) async {
    final id = newId();
    await store.write([session.copyWith(id: Value(id), createdAt: Value(now))]);
    return id;
  }

  /// Only one clock runs at a time, others pause and keep their time.
  Future<void> start(String id) async {
    final db = store.db;
    final sessions = await (db.select(
      db.sessions,
    )..where((s) => s.deleted.not())).get();
    await store.write([
      for (final s in sessions)
        if (s.id == id && !s.running)
          SessionsCompanion(id: Value(id), runningSince: Value(now))
        else if (s.id != id && s.running)
          _paused(s),
    ]);
  }

  SessionsCompanion _paused(Session s) => SessionsCompanion(
    id: Value(s.id),
    collected: Value((s.elapsed(now) * 1000).round()),
    runningSince: const Value(null),
  );

  Future<void> pause(Session s) => store.write([_paused(s)]);

  /// Adds or removes time by hand.
  Future<void> addTime(Session s, double seconds) => save(
    s,
    SessionsCompanion(
      collected: Value(
        max(
          s.collected + (seconds * 1000).round(),
          s.running ? s.runningSince! - now : 0,
        ),
      ),
    ),
  );

  Future<void> setValue(Session s, String metricId, double value) => save(
    s,
    SessionsCompanion(
      draft: Value(jsonEncode({...s.values, metricId: max(0, value)})),
    ),
  );

  Future<Change> discard(Session s) =>
      save(s, const SessionsCompanion(deleted: Value(true)));

  /// Turns the session into an entry with the same id, so finishing it on two
  /// devices still gives one entry. [seconds] corrects the time.
  Future<Change> finish(Session s, {double? seconds}) async {
    final end = seconds == null ? now : s.createdAt + (seconds * 1000).round();
    seconds ??= s.counted(now);
    final timeMetric = (ref.read(measuresProvider)[s.activityId] ?? [])
        .where((m) => m.isTime)
        .firstOrNull
        ?.id;
    final rows = [
      ...await _entry(
        id: s.id,
        activityId: s.activityId,
        taskId: s.taskId,
        startedAt: s.createdAt,
        endedAt: end,
        values: {
          for (final MapEntry(:key, :value) in s.values.entries)
            if (value > 0) key: value,
          if (timeMetric != null && seconds >= 1)
            timeMetric: seconds.floorToDouble(),
        },
      ),
      SessionsCompanion(id: Value(s.id), deleted: const Value(true)),
    ];
    return (await store.write(rows))
      ..gain = ref.read(ledgerProvider).describe(rows);
  }

  /// Adds or changes an entry by hand. Values of 0 are removed.
  Future<Change> saveEntry({
    Tracked? old,
    String? activityId,
    String? taskId,
    required DateTime at,
    required Map<String, double> values,
    String? note,
  }) async {
    final e = old?.entry;
    final start = at.millisecondsSinceEpoch;
    return store.write(
      await _entry(
        id: e?.id ?? newId(),
        activityId: e?.activityId ?? activityId,
        taskId: e?.taskId ?? taskId,
        startedAt: start,
        endedAt: start + (e == null ? 0 : e.endedAt - e.startedAt),
        note: note,
        values: {
          for (final k in old?.values.keys ?? const <String>[]) k: 0,
          ...values,
        },
      ),
    );
  }

  Future<Change> deleteEntry(Entry e) async => store.write([
    ...await ref.read(ledgerProvider).revoke([e.id]),
    EntriesCompanion(id: Value(e.id), deleted: const Value(true)),
  ]);

  Future<List<Insertable>> _entry({
    required String id,
    required String? activityId,
    required String? taskId,
    required int startedAt,
    required int endedAt,
    required Map<String, double> values,
    String? note,
  }) async => [
    EntriesCompanion(
      id: Value(id),
      activityId: Value(activityId),
      taskId: Value(taskId),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      day: Value(
        todayAt(
          DateTime.fromMillisecondsSinceEpoch(startedAt),
          ref.read(dayStartProvider),
        ),
      ),
      note: Value.absentIfNull(note),
    ),
    for (final MapEntry(:key, :value) in values.entries)
      EntryValuesCompanion(
        id: Value('$id:$key:0'),
        entryId: Value(id),
        metricId: Value(key),
        value: Value(value),
        deleted: Value(value <= 0),
      ),
    ...await ref.read(ledgerProvider).ofEntry(id, activityId, values),
  ];

  // Activities

  Future<String> addActivity(String name, Iterable<Metric> metrics) async {
    final id = newId();
    await store.write([
      ActivitiesCompanion(
        id: Value(id),
        name: Value(name),
        sort: Value(now.toDouble()),
      ),
      for (final (i, m) in metrics.indexed) setup(id, m, i.toDouble()),
    ]);
    return id;
  }

  static ActivityMetricsCompanion setup(
    String activityId,
    Metric m,
    double sort,
  ) => ActivityMetricsCompanion(
    id: Value('$activityId:${m.id}'),
    activityId: Value(activityId),
    metricId: Value(m.id),
    steps: Value(Measure.defaultSteps(m.dimension)),
    sort: Value(sort),
    deleted: const Value(false),
  );

  /// Activities with entries are only hidden, their history stays.
  Future<Change> deleteActivity(Activity a) async {
    final db = store.db;
    final used =
        await (db.select(db.entries)
              ..where((e) => e.activityId.equals(a.id) & e.deleted.not())
              ..limit(1))
            .get();
    return store.write([
      ActivitiesCompanion(
        id: Value(a.id),
        archived: Value(used.isNotEmpty),
        deleted: Value(used.isEmpty),
      ),
    ]);
  }
}
