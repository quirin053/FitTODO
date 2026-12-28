import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import '../core/derived.dart';
import '../core/period.dart';
import '../core/units.dart';
import 'db.dart';
import 'importer.dart';
import 'ledger.dart';
import 'providers.dart';
import 'routines.dart';
import 'store.dart';
import 'task_actions.dart';

export '../core/derived.dart' show Values;

final activitiesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.activities)
        ..where((a) => a.deleted.not())
        ..orderBy([(a) => OrderingTerm(expression: a.sort)]))
      .watch();
});

/// Those of the present profile.
final ownActivitiesProvider = Provider((ref) {
  final tree = ref.watch(hereProvider);
  return [
    for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
      if (tree.shows(a.profiles)) a,
  ];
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
  Measure(this.metric, [this.setup]);

  final Metric metric;
  final ActivityMetric? setup;

  /// What to choose from, amounts have none.
  late final answers = metric.kind == MetricKind.amount
      ? null
      : Answers(metric.kind, metric.answers);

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
  String format(double base) =>
      answers?.format(base) ?? dimension.format(base, unit);

  /// The bare number of an answer, amounts keep their unit.
  String amount(double base) =>
      answers == null ? format(base) : formatNumber(base);

  /// "Distanz in km".
  String get title => unit.isEmpty ? name : '$name in $unit';

  /// The number or answer someone wrote, in the base unit.
  double? parse(String text) {
    if (answers case final answers?) return answers.parse(text);
    final number = parseNumber(text);
    return number == null ? null : toBase(number);
  }

  /// The same with times as "5:09 min".
  String show(double base) => isTime
      ? '${formatDuration(base)} ${base < 3600 ? 'min' : 'h'}'
      : format(base);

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

/// Something worked out from the metrics of an activity. Looks like one of them
/// wherever values are shown.
class DerivedMeasure extends Measure {
  DerivedMeasure(this.derived, this.inputs)
    : super(
        Metric(
          id: derived.name,
          name: derived.label,
          unit: derived.unit,
          dimension: derived.unit == 'kg' ? Dimension.mass : Dimension.count,
          aggregation: derived == Derived.volume
              ? Aggregation.sum
              : Aggregation.max,
          sort: 0,
          kind: MetricKind.amount,
          answers: '',
          endDay: false,
          deleted: false,
          meta: '{}',
        ),
      );

  final Derived derived;
  final Inputs inputs;

  double? of(Iterable<List<Values>> entries) => derived.of(entries, inputs);

  @override
  double toShown(double base) =>
      derived == Derived.pace ? base / 60 : super.toShown(base);

  /// "5:00 min/km", weights with one decimal.
  @override
  String format(double base) =>
      '${derived == Derived.pace ? formatDuration(base.round()) : formatNumber((toShown(base) * 10).round() / 10)} $unit';

  static Inputs inputsOf(List<Measure> measures) {
    String? find(String usual, bool Function(Measure m) fits) =>
        (measures.where((m) => m.id == usual).firstOrNull ??
                measures.where((m) => m.answers == null && fits(m)).firstOrNull)
            ?.id;
    return (
      time: find('time', (m) => m.isTime),
      distance: find(
        'distance',
        (m) =>
            m.dimension == Dimension.distance &&
            m.metric.aggregation == Aggregation.sum &&
            !seedMetrics.contains(m.id),
      ),
      reps: find(
        'reps',
        (m) =>
            m.dimension == Dimension.count &&
            m.metric.aggregation == Aggregation.sum &&
            !seedMetrics.contains(m.id),
      ),
      weight: find('weight', (m) => m.dimension == Dimension.mass),
    );
  }

  /// Whatever [measures] are enough for.
  static List<DerivedMeasure> all(List<Measure> measures) {
    final inputs = inputsOf(measures);
    return [
      for (final d in Derived.values)
        if (d.fits(inputs)) DerivedMeasure(d, inputs),
    ];
  }
}

extension ShownDerived on Activity {
  bool shows(Derived d) => derived?.split(' ').contains(d.name) ?? d.usual;
}

/// The same as [measuresProvider], followed by what each activity derives.
final shownMeasuresProvider = Provider((ref) {
  final activities = {
    for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
      a.id: a,
  };
  return {
    for (final MapEntry(key: id, value: own)
        in ref.watch(measuresProvider).entries)
      id: [
        ...own,
        for (final m in DerivedMeasure.all(own))
          if (activities[id]?.shows(m.derived) ?? false) m,
      ],
  };
});

/// All values of [m] together, given from first to last. Null without any.
double? amountOf(Iterable<Tracked> entries, Measure m) {
  if (m is DerivedMeasure) return m.of(entries.map((t) => t.sets));
  final all = entries.expand((t) => t.all(m.id));
  return all.isEmpty ? null : m.metric.aggregation.of(all);
}

/// Strength training is tracked in sets unless the activity says otherwise.
bool usesSets(Activity? activity, List<Measure> measures) =>
    activity?.useSets ??
    measures.any((m) => m.id == 'reps' || m.dimension == Dimension.mass);

/// An entry with its values by metric id.
class Tracked {
  Tracked(this.entry, {this.task, this.tags = const {}, required this._how});
  final Entry entry;

  /// Ids, some may have been deleted since.
  final Set<String> tags;

  /// The task it was tracked from.
  final Task? task;

  /// One per set, most entries have a single one.
  final sets = <Values>[];

  /// How each metric becomes one value.
  final Map<String, Aggregation> _how;

  /// All sets together.
  late final values = _combine(sets, _how);

  /// The single values of a metric, one per set.
  Iterable<double> all(String metric) => sets.map((s) => s[metric]).nonNulls;

  void _add(EntryValue v) {
    while (sets.length <= v.setIndex) {
      sets.add({});
    }
    sets[v.setIndex][v.metricId] = v.value;
  }

  String describe(List<Measure> measures) => [
    for (final m in measures)
      if (values[m.id] case final v? when m.isTime) m.show(v),
    // A routine takes the time even if the activity does not.
    if (values['time'] case final v? when !measures.any((m) => m.isTime))
      '${formatDuration(v)} ${v < 3600 ? 'min' : 'h'}',
    describeSets(sets, measures),
    for (final m in measures)
      if (m is DerivedMeasure)
        if (m.of([sets]) case final v?) '${m.name} ${m.format(v)}',
  ].where((s) => s.isNotEmpty).join(' · ');
}

Values _combine(Iterable<Values> sets, Map<String, Aggregation> how) => {
  for (final id in {for (final s in sets) ...s.keys})
    id: (how[id] ?? Aggregation.sum).of(sets.map((s) => s[id]).nonNulls),
};

/// "3 × 12 Wdh. mit 20 kg", equal sets in a row are counted.
String describeSets(List<Values> sets, List<Measure> measures) {
  final ordered = [
    for (final a in Aggregation.values)
      for (final m in measures)
        if (!m.isTime && m.metric.aggregation == a) m,
  ];
  final several = sets.length > 1;
  final parts = <(String, int)>[];
  for (final s in sets) {
    final text = [
      for (final m in ordered)
        if (s[m.id] case final v?) m.format(v),
    ].join(several ? ' mit ' : ' · ');
    if (text.isEmpty) continue;
    if (parts.lastOrNull case (final last, final n) when last == text) {
      parts.last = (text, n + 1);
    } else {
      parts.add((text, 1));
    }
  }
  return [for (final (t, n) in parts) n > 1 ? '$n × $t' : t].join(' / ');
}

typedef Origin = ({String? activityId, String? taskId});

/// Last and best value per metric of an activity, counting single sets. Where
/// the lowest one counts, it is also the best.
final recordsProvider = Provider.autoDispose
    .family<Map<String, ({double last, double best})>, String?>((ref, id) {
      final result = <String, ({double last, double best})>{};
      if (id == null) return result;
      final origin = (activityId: id, taskId: null);
      for (final t in ref.watch(trackedProvider(origin)).value ?? <Tracked>[]) {
        for (final key in t.values.keys) {
          final better = t._how[key] == Aggregation.min ? min : max;
          final value = t.all(key).reduce(better), old = result[key];
          result[key] = (
            last: old?.last ?? value,
            best: better(old?.best ?? value, value),
          );
        }
      }
      return result;
    });

/// The metric that says how full a set with [m] was: what is counted along with
/// a weight, otherwise [m] itself.
Measure effortOf(Measure m, List<Measure> measures) =>
    measures
        .where(
          (o) =>
              o.id != m.id &&
              !o.isTime &&
              o.answers == null &&
              o.metric.aggregation == Aggregation.sum,
        )
        .firstOrNull ??
    m;

/// What the rule of each metric suggests after the last entry with it.
final suggestionsProvider = Provider.autoDispose
    .family<Map<String, Suggestion>, String?>((ref, id) {
      final measures = ref.watch(measuresProvider)[id] ?? const <Measure>[];
      if (id == null || !measures.any((m) => m.setup?.raise != null)) {
        return const {};
      }
      final entries =
          ref.watch(trackedProvider((activityId: id, taskId: null))).value ??
          const <Tracked>[];
      final result = <String, Suggestion>{};
      for (final m in measures) {
        final rule = m.setup, raise = rule?.raise;
        if (raise == null || m.isTime || m.answers != null) continue;
        final last = entries.where((t) => t.all(m.id).isNotEmpty).firstOrNull;
        final effort = effortOf(m, measures).id;
        final next = suggest(
          [
            for (final s in last?.sets ?? const <Values>[])
              if (s[m.id] case final v?) (value: v, reached: s[effort] ?? 0),
          ],
          raise: raise,
          after: rule!.raiseSets,
          full: rule.raiseAt,
        );
        if (next != null) result[m.id] = next;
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
      return watchTracked(
        db,
        origin.taskId == null
            ? db.entries.activityId.equalsNullable(origin.activityId)
            : db.entries.taskId.equalsNullable(origin.taskId),
      );
    });

/// Days from [from] until before [to], of one activity or all.
typedef Span = ({String? activityId, String from, String to});

final spanProvider = StreamProvider.autoDispose.family<List<Tracked>, Span>((
  ref,
  span,
) {
  final db = ref.watch(storeProvider).db, day = db.entries.day;
  var where =
      day.isBiggerOrEqualValue(span.from) & day.isSmallerThanValue(span.to);
  if (span.activityId case final id?) {
    where = where & db.entries.activityId.equals(id);
  }
  return watchTracked(db, where);
});

/// Entries with their values, latest first.
Stream<List<Tracked>> watchTracked(Db db, Expression<bool> where) {
  final e = db.entries, v = db.entryValues, m = db.metrics, t = db.tasks;
  final x = db.taggings;
  // Joining them would repeat every value.
  final tags = subqueryExpression<String>(
    db.selectOnly(x)
      ..addColumns([x.tagId.groupConcat(separator: ' ')])
      ..where(x.owner.equalsExp(e.id) & x.deleted.not()),
  );
  final query =
      db.select(e).join([
          leftOuterJoin(v, v.entryId.equalsExp(e.id) & v.deleted.not()),
          leftOuterJoin(m, m.id.equalsExp(v.metricId)),
          leftOuterJoin(t, t.id.equalsExp(e.taskId)),
        ])
        ..addColumns([tags])
        ..where(e.deleted.not() & where)
        ..orderBy([
          OrderingTerm.desc(e.startedAt),
          OrderingTerm.asc(v.setIndex),
        ]);
  return query.watch().map((rows) {
    final result = <String, Tracked>{}, how = <String, Aggregation>{};
    for (final row in rows) {
      final entry = row.readTable(e), value = row.readTableOrNull(v);
      final tracked = result[entry.id] ??= Tracked(
        entry,
        task: row.readTableOrNull(t),
        tags: {...?row.read(tags)?.split(' ')},
        how: how,
      );
      if (row.readTableOrNull(m) case final m?) how[m.id] = m.aggregation;
      if (value != null) tracked._add(value);
    }
    return result.values.toList();
  });
}

final goalsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.goals)
        ..where((g) => g.deleted.not())
        ..orderBy([
          (g) => OrderingTerm(expression: g.metricId),
          (g) => OrderingTerm(expression: g.value),
        ]))
      .watch()
      .map((all) => groupBy(all, (g) => g.activityId));
});

/// Values with their day from first to last, for one metric of an activity.
/// Whatever can be combined further is already one value per day.
final daysProvider = StreamProvider.autoDispose
    .family<List<(String, double)>, (String activity, String metric)>(
      (ref, key) => daysOf(ref.watch(storeProvider).db, key.$1, key.$2).watch(),
    );

/// With [from] only that day and later ones.
Selectable<(String, double)> daysOf(
  Db db,
  String activity,
  String metric, {
  String from = '',
}) => db
    .customSelect(
      "SELECT e.day, CASE m.aggregation WHEN 'max' THEN MAX(v.value) "
      "WHEN 'min' THEN MIN(v.value) ELSE SUM(v.value) END amount "
      'FROM entries e '
      'JOIN entry_values v ON v.entry_id = e.id AND v.metric_id = ?2 '
      'AND v.deleted = 0 JOIN metrics m ON m.id = v.metric_id '
      'WHERE e.activity_id = ?1 AND e.deleted = 0 AND e.day >= ?3 '
      "GROUP BY CASE WHEN m.aggregation IN ('avg', 'last') THEN v.id "
      'ELSE e.day END ORDER BY MIN(e.started_at), MIN(v.set_index)',
      variables: [Variable(activity), Variable(metric), Variable(from)],
      readsFrom: {db.entries, db.entryValues, db.metrics},
    )
    .map((r) => (r.read<String>('day'), r.read<double>('amount')));

extension GoalBounds on Goal {
  Bounds get bounds => (least: value, most: most);

  /// "12 von 20 km pro Woche".
  String describe(Measure m, double reached) =>
      '${formatNumber(m.toShown(reached))} von ${wanted(m)}';

  /// "20 km pro Woche". With a limit "höchstens 2 × pro Tag" or "7 bis 9 h pro
  /// Tag".
  String wanted(Measure m) => [
    if (value > 0 && most != null)
      '${formatNumber(m.toShown(value))} bis'
    else if (most != null)
      'höchstens',
    m.amount(most ?? value),
    period.per,
  ].join(' ');

  /// Without entries only a sum is known.
  bool isMet(Measure m, double reached) =>
      bounds.contains(reached) &&
      (reached > 0 || m.metric.aggregation == Aggregation.sum);

  /// How far the bar reaches, up to 1.
  double shareOf(double reached) => switch (most ?? value) {
    final full when full > 0 => (reached / full).clamp(0, 1),
    _ => bounds.exceeded(reached) ? 1 : 0,
  };

  Progress progress(
    Aggregation how,
    Iterable<(String, double)> days,
    String today,
  ) {
    final totals = totalsBy(period, days, how);
    return (
      value: totals[period.startOf(today)] ?? 0,
      streak: streakOf(period, totals, bounds, how, today),
    );
  }

  /// "Serie 4 · beste 9 Wochen", empty before the first.
  String streakLabel(Streak s) => s.best == 0 || period == Period.total
      ? ''
      : 'Serie ${s.now} · beste ${s.best} '
            '${s.best == 1 ? period.label : period.many}';
}

typedef Progress = ({double value, Streak streak});

/// What the present period of a goal has reached.
final progressProvider = Provider.autoDispose.family<Progress, Goal>((ref, g) {
  final today = ref.watch(todayProvider);
  final metric = (ref.watch(metricsProvider).value ?? <Metric>[])
      .where((m) => m.id == g.metricId)
      .firstOrNull;
  return g.progress(
    metric?.aggregation ?? Aggregation.sum,
    ref.watch(daysProvider((g.activityId, g.metricId))).value ?? const [],
    today,
  );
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

  Values get values => _values(jsonDecode(draft));

  /// Whether the break after a set still lasts.
  bool resting(int now) => restUntil != null && restUntil! > now;

  List<Values> get doneSets => [
    for (final s in jsonDecode(sets) as List) _values(s),
  ];

  static Values _values(Object? json) => {
    for (final MapEntry(:key, :value) in (json! as Map).entries)
      key as String: (value as num).toDouble(),
  };
}

/// A new session with what the activity uses by default, a [target] in seconds
/// opens the timer.
SessionsCompanion newSession(
  String? activityId,
  String? taskId,
  Measure? time, [
  double? target,
]) => SessionsCompanion(
  activityId: Value(activityId),
  taskId: Value(taskId),
  mode: Value(
    target == null ? time?.mode ?? TimeMode.stopwatch : TimeMode.timer,
  ),
  target: Value(target ?? 600),
  overflow: Value(time?.overflow ?? true),
);

final trackingActions = Provider(TrackingActions.new);

class TrackingActions {
  TrackingActions(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);
  int get now => DateTime.now().millisecondsSinceEpoch;

  /// "Lernen · Mathe", or the task if there is no activity.
  String titleOf(Session s) {
    if (s.routineId case final id?) return ref.read(routineActions).nameOf(id);
    final tree = ref.read(treeProvider), tags = tree.tagsOn(s.id);
    final activity = (ref.read(activitiesProvider).value ?? <Activity>[])
        .where((a) => a.id == s.activityId)
        .firstOrNull;
    if (activity == null) return tree.byId[s.taskId]?.title ?? 'Sitzung';
    return [
      activity.name,
      for (final t in tree.tags.values)
        if (tags.contains(t.id)) t.name,
    ].join(' · ');
  }

  /// The session a single button of [activityId] works on: the running one, or
  /// the last that was opened.
  Session? latestOf(String activityId) {
    final own = [
      for (final s in ref.read(sessionsProvider).value ?? <Session>[])
        if (s.activityId == activityId) s,
    ];
    return own.where((s) => s.running).firstOrNull ?? own.lastOrNull;
  }

  /// Starts, pauses or goes on.
  Future<void> toggle(String activityId) async {
    final session = latestOf(activityId);
    if (session?.running ?? false) return pause(session!);
    final time = (ref.read(measuresProvider)[activityId] ?? <Measure>[])
        .where((m) => m.isTime)
        .firstOrNull;
    await start(session?.id ?? await open(newSession(activityId, null, time)));
  }

  /// Adds the first step to the open session, or as an entry of its own.
  Future<void> countOnce(String activityId) async {
    final measure = counterIn(activityId);
    if (measure == null) return;
    final step = measure.toBase(measure.steps.first);
    if (latestOf(activityId) case final s?) {
      return count(s.id, measure.id, step);
    }
    await saveEntry(
      activityId: activityId,
      at: DateTime.now(),
      sets: [
        {measure.id: step},
      ],
    );
  }

  /// What a single button can count.
  Measure? counterOf(Session s) => counterIn(s.activityId);

  Measure? counterIn(String? activityId) =>
      (ref.read(measuresProvider)[activityId] ?? <Measure>[])
          .where((m) => !m.isTime && m.answers == null && m.steps.isNotEmpty)
          .firstOrNull;

  /// Without a time metric there is only something to count.
  bool isTimed(Session s) =>
      s.routineId != null ||
      (ref.read(measuresProvider)[s.activityId] ?? <Measure>[]).any(
        (m) => m.isTime,
      );

  /// Counted so far, in all sets.
  double totalOf(Session s, Measure m) => m.metric.aggregation.of(
    [
      ...s.doneSets,
      if (s.doneSets.isEmpty || hasOpenSet(s)) s.values,
    ].map((set) => set[m.id]).nonNulls,
  );

  /// How far this session brings the target of its task.
  ({double done, double of})? reachedOf(Session s, Measure m) {
    final tree = ref.read(treeProvider), task = tree.byId[s.taskId];
    if (task == null || m.metric.aggregation != Aggregation.sum) return null;
    for (final t in tree.targetsOf(task)) {
      if (t.activityId == s.activityId && t.metricId == m.id && t.value > 0) {
        return (done: (tree.tracked[t.id] ?? 0) + totalOf(s, m), of: t.value);
      }
    }
    return null;
  }

  Future<Change> save(Session s, SessionsCompanion changes) =>
      store.write([changes.copyWith(id: Value(s.id))]);

  Future<String> open(
    SessionsCompanion session, {
    Set<String> tags = const {},
  }) async {
    final id = newId();
    await store.write([
      session.copyWith(id: Value(id), createdAt: Value(now)),
      for (final t in tags) TaskActions.tag(id, t),
    ]);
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

  SessionsCompanion _paused(Session s) => s.routineId != null
      ? s.fixed(now)
      : SessionsCompanion(
          id: Value(s.id),
          collected: Value((s.elapsed(now) * 1000).round()),
          runningSince: const Value(null),
        );

  Future<void> pause(Session s) => store.write([_paused(s)]);

  Future<Session> stored(String id) => (store.db.select(
    store.db.sessions,
  )..where((s) => s.id.equals(id))).getSingle();

  /// Starts from what is stored, however quickly the calls follow each other.
  Future<void> _add(String id, Future<void> Function(Session s) add) =>
      store.db.transaction(() async => add(await stored(id)));

  /// Adds or removes time by hand.
  Future<void> addTime(String id, double seconds) => _add(
    id,
    (s) => save(
      s,
      SessionsCompanion(
        collected: Value(
          max(
            s.collected + (seconds * 1000).round(),
            s.running ? s.runningSince! - now : 0,
          ),
        ),
      ),
    ),
  );

  Future<void> count(String id, String metricId, double by) =>
      _add(id, (s) => setValue(s, metricId, (s.values[metricId] ?? 0) + by));

  Future<void> setValue(Session s, String metricId, double value) => save(
    s,
    SessionsCompanion(
      draft: Value(jsonEncode({...s.values, metricId: max(0, value)})),
    ),
  );

  /// Chooses an answer, or takes it back.
  Future<void> answer(String id, String metricId, double? value) => _add(
    id,
    (s) => save(
      s,
      SessionsCompanion(
        draft: Value(
          jsonEncode({...s.values..remove(metricId), metricId: ?value}),
        ),
      ),
    ),
  );

  /// What starts again with every set. The rest stays, as the weight.
  Set<String> perSet(String? activityId) {
    final own = (ref.read(measuresProvider)[activityId] ?? <Measure>[]).where(
      (m) => !m.isTime,
    );
    final amounts = own.where((m) => m.answers == null);
    final sums = amounts.where((m) => m.metric.aggregation == Aggregation.sum);
    return {
      for (final m in sums.isEmpty ? amounts : sums) m.id,
      for (final m in own)
        if (m.answers != null) m.id,
    };
  }

  /// Only yes or no is answered with a 0, elsewhere it means nothing.
  bool _counts(String metricId, double value) =>
      value > 0 || value == 0 && _kindOf(metricId) == MetricKind.yesNo;

  MetricKind? _kindOf(String metricId) =>
      (ref.read(metricsProvider).value ?? <Metric>[])
          .where((m) => m.id == metricId)
          .firstOrNull
          ?.kind;

  Values counted(Values values) => {
    for (final MapEntry(:key, :value) in values.entries)
      if (_counts(key, value)) key: value,
  };

  /// Whether something was entered since the last finished set. Answers alone
  /// belong to the last one.
  bool hasOpenSet(Session s) {
    final values = counted(s.values), perSet = this.perSet(s.activityId);
    bool isAnswer(String id) => _kindOf(id) != MetricKind.amount;
    final onlyAnswers = perSet.every(isAnswer);
    return perSet.any(
      (id) => values.containsKey(id) && (onlyAnswers || !isAnswer(id)),
    );
  }

  /// Finishes the present set, or repeats the last one if there is none. A new
  /// weight then counts for the repeated one.
  Future<void> addSet(Session s) async {
    final values = counted(s.values);
    final open = hasOpenSet(s), done = s.doneSets;
    if (!open && done.isEmpty) return;
    final perSet = this.perSet(s.activityId);
    await save(
      s,
      SessionsCompanion(
        sets: Value(
          jsonEncode([
            ...done,
            {if (!open) ...done.last, ...values},
          ]),
        ),
        draft: Value(
          jsonEncode({...values}..removeWhere((k, _) => perSet.contains(k))),
        ),
        restUntil: Value(switch (restOf(s.activityId)) {
          final rest? => now + rest * 1000,
          null => null,
        }),
      ),
    );
  }

  /// Seconds to rest after a set of an activity.
  int? restOf(String? activityId) => _activity(activityId)?.rest;

  Activity? activityOf(Session s) => _activity(s.activityId);

  Activity? _activity(String? id) =>
      (ref.read(activitiesProvider).value ?? <Activity>[])
          .where((a) => a.id == id)
          .firstOrNull;

  /// Makes the break longer, or ends it without a time.
  Future<void> rest(Session s, [int? seconds]) => save(
    s,
    SessionsCompanion(
      restUntil: Value(
        seconds == null ? null : max(now, s.restUntil ?? 0) + seconds * 1000,
      ),
    ),
  );

  Future<void> removeSet(Session s, int index) => save(
    s,
    SessionsCompanion(sets: Value(jsonEncode(s.doneSets..removeAt(index)))),
  );

  Future<Change> discard(Session s) =>
      save(s, const SessionsCompanion(deleted: Value(true)));

  /// Turns the session into an entry with the same id, so finishing it on two
  /// devices still gives one entry. [seconds] corrects the time.
  Future<Change> finish(Session shown, {double? seconds}) async {
    if (shown.routineId != null) return ref.read(routineActions).finish(shown);
    final s = await stored(shown.id); // may be ahead of the screen
    final end = seconds == null ? now : s.createdAt + (seconds * 1000).round();
    seconds ??= s.counted(now);
    final timeMetric = (ref.read(measuresProvider)[s.activityId] ?? [])
        .where((m) => m.isTime)
        .firstOrNull
        ?.id;
    final sets = s.doneSets, values = counted(s.values);
    if (sets.isEmpty || hasOpenSet(s)) {
      sets.add(values);
    } else {
      sets.last.addAll({
        for (final MapEntry(:key, :value) in values.entries)
          if (_kindOf(key) != MetricKind.amount) key: value,
      });
    }
    // The time belongs to all sets together and is kept with the first.
    if (timeMetric != null && seconds >= 1) {
      sets.first[timeMetric] = seconds.floorToDouble();
    }
    final rows = [
      ...await entryRows(
        id: s.id,
        activityId: s.activityId,
        taskId: s.taskId,
        startedAt: s.createdAt,
        endedAt: end,
        sets: sets,
      ),
      SessionsCompanion(id: Value(s.id), deleted: const Value(true)),
    ];
    final change = (await store.write(rows))
      ..gain = ref.read(ledgerProvider).describe(rows);
    return change.then(
      await ref.read(importer).settle(s.createdAt, s.createdAt),
    );
  }

  /// Adds or changes an entry by hand. Values of 0 are removed, except for a
  /// no. With an [id] that is known elsewhere, two devices give one entry.
  Future<Change> saveEntry({
    Tracked? old,
    String? id,
    String? activityId,
    String? taskId,
    required DateTime at,
    required List<Values> sets,
    String? note,
    Set<String>? tags,
  }) async {
    final e = old?.entry;
    id = e?.id ?? id ?? newId();
    final start = at.millisecondsSinceEpoch;
    final change = await store.write([
      if (tags != null) ...TaskActions.retag(id, old?.tags ?? const {}, tags),
      ...await entryRows(
        id: id,
        activityId: e?.activityId ?? activityId,
        taskId: e?.taskId ?? taskId,
        startedAt: start,
        endedAt: start + (e == null ? 0 : e.endedAt - e.startedAt),
        note: note,
        sets: [
          for (var i = 0; i < max(sets.length, old?.sets.length ?? 0); i++)
            {
              for (final k in old?.sets.elementAtOrNull(i)?.keys ?? <String>[])
                k: -1,
              ...?sets.elementAtOrNull(i),
            },
        ],
      ),
    ]);
    return change.then(await ref.read(importer).settle(start, start));
  }

  Future<Change> deleteEntry(Entry e) async => store.write([
    ...await ref.read(ledgerProvider).revoke([e.id]),
    EntriesCompanion(id: Value(e.id), deleted: const Value(true)),
  ]);

  /// Everything to be written for an entry, with what it earns.
  Future<List<Insertable>> entryRows({
    required String id,
    required String? activityId,
    required String? taskId,
    required int startedAt,
    required int endedAt,
    required List<Values> sets,
    String? note,
  }) async => [
    EntriesCompanion(
      id: Value(id),
      activityId: Value(activityId),
      taskId: Value(taskId),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      day: Value(dayFor(startedAt, endedAt, sets)),
      note: Value.absentIfNull(note),
    ),
    for (final (i, values) in sets.indexed)
      for (final MapEntry(:key, :value) in values.entries)
        EntryValuesCompanion(
          id: Value('$id:$key:$i'),
          entryId: Value(id),
          metricId: Value(key),
          setIndex: Value(i),
          value: Value(value),
          deleted: Value(!_counts(key, value)),
        ),
    ...await ref
        .read(ledgerProvider)
        .ofEntry(id, activityId, combine([for (final s in sets) counted(s)])),
  ];

  /// The day an entry belongs to: usually the one it began on. Sleep counts for
  /// the day on which it ended.
  String dayFor(int startedAt, int endedAt, List<Values> sets) {
    final late = {
      for (final m in ref.read(metricsProvider).value ?? <Metric>[])
        if (m.endDay) m.id,
    };
    final seconds = [
      for (final s in sets)
        for (final MapEntry(:key, :value) in s.entries)
          if (late.contains(key) && value > 0) value,
    ];
    return _dayFor(startedAt, endedAt, seconds.isEmpty ? null : seconds.sum);
  }

  String _dayFor(int startedAt, int endedAt, double? seconds) {
    var at = startedAt;
    if (seconds != null) {
      // Entered by hand there is only a length. If that led into the future,
      // the time of the entry was the end.
      final end = max(endedAt, startedAt + (seconds * 1000).round());
      at = end > now ? endedAt : end;
    }
    return todayAt(
      DateTime.fromMillisecondsSinceEpoch(at),
      ref.read(dayStartProvider),
    );
  }

  /// Moves what was tracked with [m] to the day it belongs to, after that
  /// metric began or stopped to count for the day of its end. What came for a
  /// whole day stays there.
  Future<void> redate(Metric m) async {
    final e = store.db.entries, v = store.db.entryValues;
    final seconds = v.value.sum();
    final found =
        await (store.db.select(e).join([
                innerJoin(v, v.entryId.equalsExp(e.id) & v.deleted.not()),
              ])
              ..addColumns([seconds])
              ..where(
                e.deleted.not() &
                    v.metricId.equals(m.id) &
                    (e.source.equals('') |
                        e.endedAt.equalsExp(e.startedAt).not()),
              )
              ..groupBy([e.id]))
            .map((r) => (r.readTable(e), r.read(seconds)))
            .get();
    await store.write([
      for (final (entry, seconds) in found)
        if (_dayFor(entry.startedAt, entry.endedAt, m.endDay ? seconds : null)
            case final day when day != entry.day)
          EntriesCompanion(id: Value(entry.id), day: Value(day)),
    ]);
  }

  /// All sets together, each metric in its own way.
  Values combine(List<Values> sets) => _combine(sets, {
    for (final m in ref.read(metricsProvider).value ?? <Metric>[])
      m.id: m.aggregation,
  });

  // Activities

  Future<String> addActivity(String name, Iterable<Metric> metrics) async {
    final id = newId();
    await store.write([
      ActivitiesCompanion(
        id: Value(id),
        name: Value(name),
        profiles: Value(ref.read(profileProvider)),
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
