import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/period.dart';
import '../core/units.dart';
import 'db.dart';
import 'providers.dart';
import 'tracking.dart';
import 'tree.dart';

/// By activity, those of several under an empty id.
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

/// Goals of the present profile that count more than one activity.
final wideGoalsProvider = Provider((ref) {
  final here = ref.watch(hereProvider);
  return [
    for (final g in ref.watch(goalsProvider).value?[''] ?? <Goal>[])
      if (here.home(g.profile) == here.profile) g,
  ];
});

/// Those of them that count [Activity] as well.
final sharedGoalsProvider = Provider.autoDispose.family<List<Goal>, Activity>(
  (ref, a) => [
    for (final g in ref.watch(wideGoalsProvider))
      if (g.activities.split(' ').contains(a.id) ||
          g.folderId != null && g.folderId == a.folderId)
        g,
  ],
);

/// What a goal refers to, by id.
class GoalNames {
  GoalNames(
    Iterable<Activity> activities,
    Iterable<ItemFolder> folders,
    this._tree,
  ) : _activities = {for (final a in activities) a.id: a},
      _folders = {for (final f in folders) f.id: f.name};

  final Map<String, Activity> _activities;
  final Map<String, String> _folders;
  final Tree _tree;

  /// "Laufen", "Laufen, Rad", "Sport", "Lernen #Mathe" or the name it was
  /// given. Null if its activity is gone.
  String? of(Goal g) {
    if (!g.isWide && !_activities.containsKey(g.activityId)) return null;
    if (g.name.isNotEmpty) return g.name;
    return [
      [
        for (final id in g.counted.activities.split(' '))
          ?_activities[id]?.name,
        if (g.folderId case final id?) _folders[id] ?? 'Ordner',
      ].join(', '),
      if (g.tagId case final id?) '#${_tree.tags[id]?.name ?? 'Tag'}',
    ].where((s) => s.isNotEmpty).join(' ');
  }

  /// Ids of the profiles it belongs to.
  String profilesOf(Goal g) =>
      g.isWide ? g.profile : _activities[g.activityId]?.profiles ?? mainProfile;
}

final goalNamesProvider = Provider(
  (ref) => GoalNames(
    ref.watch(activitiesProvider).value ?? const [],
    ref.watch(foldersProvider).value ?? const [],
    ref.watch(treeProvider),
  ),
);

/// What is added up. Without activities and a folder those of the tag count,
/// whatever the activity.
typedef Counted = ({
  String activities,
  String? folder,
  String? tag,
  GoalCount counts,
  String metric,
});

Counted valuesOf(String activity, String metric) => (
  activities: activity,
  folder: null,
  tag: null,
  counts: GoalCount.value,
  metric: metric,
);

/// What counted on each day, from first to last. Averages and last values need
/// every single value, everything else comes as one per day.
final daysProvider = StreamProvider.autoDispose
    .family<List<(String, double)>, Counted>(
      (ref, what) => daysOf(ref.watch(storeProvider).db, what).watch(),
    );

/// With [from] only that day and later ones.
Selectable<(String, double)> daysOf(Db db, Counted what, {String from = ''}) {
  final variables = [Variable(from)];
  String add(String value) {
    variables.add(Variable(value));
    return '?${variables.length}';
  }

  final (:activities, :folder, :tag, :counts, :metric) = what;
  final where = [
    'e.deleted = 0 AND e.day >= ?1',
    if (activities.isNotEmpty || folder != null || tag == null)
      '(${['e.activity_id IN (SELECT value FROM json_each('
          '${add(jsonEncode(activities.split(' ')))}))', if (folder != null) 'e.activity_id IN (SELECT id FROM activities '
            'WHERE deleted = 0 AND folder_id = ${add(folder)})'].join(' OR ')})',
    if (tag != null)
      'e.id IN (SELECT owner FROM taggings '
          'WHERE deleted = 0 AND tag_id = ${add(tag)})',
    // Somebody who answered no did not do it.
    if (counts != GoalCount.value)
      'COALESCE((SELECT MAX(v.value) FROM entry_values v '
          'WHERE v.entry_id = e.id AND v.deleted = 0), 1) > 0',
  ].join(' AND ');
  return db
      .customSelect(
        counts == GoalCount.value
            ? "SELECT e.day, CASE m.aggregation WHEN 'max' THEN MAX(v.value) "
                  "WHEN 'min' THEN MIN(v.value) ELSE SUM(v.value) END amount "
                  'FROM entries e JOIN entry_values v ON v.entry_id = e.id '
                  'AND v.metric_id = ${add(metric)} AND v.deleted = 0 '
                  'JOIN metrics m ON m.id = v.metric_id WHERE $where '
                  "GROUP BY CASE WHEN m.aggregation IN ('avg', 'last') "
                  'THEN v.id ELSE e.day END '
                  'ORDER BY MIN(e.started_at), MIN(v.set_index)'
            : 'SELECT e.day, ${counts == GoalCount.days ? '1.0' : 'COUNT(*)'} '
                  'amount FROM entries e WHERE $where '
                  'GROUP BY e.day ORDER BY e.day',
        variables: variables,
        readsFrom: {
          db.entries,
          db.entryValues,
          db.metrics,
          if (folder != null) db.activities,
          if (tag != null) db.taggings,
        },
      )
      .map((r) => (r.read<String>('day'), r.read<double>('amount')));
}

/// Entries or days, which look like a metric.
class _Tally extends Measure {
  _Tally(this._one, this._many)
    : super(
        Metric(
          id: '',
          name: _many,
          unit: _many,
          dimension: Dimension.count,
          aggregation: Aggregation.sum,
          sort: 0,
          kind: MetricKind.amount,
          answers: '',
          endDay: false,
          deleted: false,
          meta: '{}',
        ),
      );

  final String _one, _many;

  @override
  String format(double base) =>
      '${formatNumber(base)} ${base == 1 ? _one : _many}';
}

/// What stands for a metric if none is counted.
final tallies = {
  GoalCount.entries: _Tally('Eintrag', 'Einträge'),
  GoalCount.days: _Tally('Tag', 'Tage'),
};

/// How the values of a goal are written, null if its metric is gone.
final goalMeasureProvider = Provider.autoDispose.family<Measure?, Goal>(
  (ref, g) =>
      tallies[g.counts] ??
      (g.isWide
              ? [
                  for (final m
                      in ref.watch(metricsProvider).value ?? <Metric>[])
                    Measure(m),
                ]
              : ref.watch(measuresProvider)[g.activityId] ?? <Measure>[])
          .where((m) => m.id == g.metricId)
          .firstOrNull,
);

extension GoalBounds on Goal {
  Bounds get bounds => (least: value, most: most);

  /// Whether it belongs to no single activity.
  bool get isWide => activityId.isEmpty;

  Counted get counted => (
    activities: isWide ? activities : activityId,
    folder: folderId,
    tag: tagId,
    counts: counts,
    metric: metricId,
  );

  /// "12 von 20 km pro Woche", "2 von 3 Tagen pro Woche".
  String describe(Measure m, double reached) =>
      '${formatNumber(m.toShown(reached))} von '
      '${wanted(m).replaceFirst(' Tage ', ' Tagen ').replaceFirst(' Einträge ', ' Einträgen ')}';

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
    List<Rest> rests,
  ) {
    final totals = totalsBy(period, days, how);
    return (
      value: totals[period.startOf(today)] ?? 0,
      streak: streakOf(period, totals, bounds, how, today, rests),
    );
  }

  /// "Serie 4 · beste 9 Wochen", empty before the first.
  String streakLabel(Streak s) => s.best == 0 || period == Period.total
      ? ''
      : 'Serie ${s.now} · beste ${s.best} '
            '${s.best == 1 ? period.label : period.many}';

  /// "Bei diesem Tempo am 27. Dez. erreicht", empty if nothing can be said.
  /// Only sums grow with every day.
  String outlook(
    Measure m,
    List<(String, double)> days,
    String today,
    List<Rest> rests,
  ) {
    final start = period.startOf(today);
    final now = [
      for (final d in days)
        if (period.startOf(d.$1) == start) d,
    ];
    final reached = now.map((d) => d.$2).sum, limit = most;
    if (period == Period.day ||
        m.metric.aggregation != Aggregation.sum ||
        reached <= 0 ||
        bounds.exceeded(reached) ||
        reached >= value && limit == null) {
      return '';
    }
    final first = days.map((d) => d.$1).min;
    final f = forecast(
      period,
      reached,
      // A limit is still kept when it is reached exactly.
      reached < value ? value : limit! * (1 + 1e-6) + 1e-6,
      first.compareTo(start) > 0 ? first : start,
      today,
      rests,
    );
    final day = f.day, end = f.end;
    final inside =
        day != null &&
        (end == null || day.compareTo(period.shift(start, 1)) < 0);
    String on(String day) => DateFormat(
      day.substring(0, 4) == today.substring(0, 4) ? 'd. MMM' : 'd. MMM y',
      'de',
    ).format(DateTime.parse(day));
    if (reached >= value) {
      return inside ? 'Bei diesem Tempo am ${on(day)} überschritten' : '';
    }
    if (inside) return 'Bei diesem Tempo am ${on(day)} erreicht';
    if (end == null) return '';
    final shown = m.toShown(end);
    final rounded = shown >= 10 || counts != GoalCount.value
        ? shown.floorToDouble()
        : (shown * 10).floor() / 10;
    return [
      'Bei diesem Tempo',
      const {
        Period.week: 'diese Woche',
        Period.month: 'diesen Monat',
        Period.year: 'dieses Jahr',
      }[period],
      m.amount(m.toBase(rounded)),
      // A week or a month begins again before that.
      if (day != null && period == Period.year)
        'und erst am ${on(day)} erreicht',
    ].nonNulls.join(' ');
  }
}

typedef Progress = ({double value, Streak streak});

final _restsProvider = Provider.autoDispose.family<List<Rest>, Goal>(
  (ref, g) => ref
      .watch(treeProvider)
      .restsOf(ref.watch(goalNamesProvider).profilesOf(g)),
);

/// What the present period of a goal has reached.
final progressProvider = Provider.autoDispose.family<Progress, Goal>(
  (ref, g) => g.progress(
    ref.watch(goalMeasureProvider(g))?.metric.aggregation ?? Aggregation.sum,
    ref.watch(daysProvider(g.counted)).value ?? const [],
    ref.watch(todayProvider),
    ref.watch(_restsProvider(g)),
  ),
);

/// See [GoalBounds.outlook].
final outlookProvider = Provider.autoDispose.family<String, Goal>(
  (ref, g) => switch (ref.watch(goalMeasureProvider(g))) {
    final m? => g.outlook(
      m,
      ref.watch(daysProvider(g.counted)).value ?? const [],
      ref.watch(todayProvider),
      ref.watch(_restsProvider(g)),
    ),
    null => '',
  },
);
