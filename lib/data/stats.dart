import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/correlation.dart';
import '../core/period.dart';
import '../core/timeline.dart';
import '../core/units.dart';
import 'db.dart';
import 'providers.dart';
import 'store.dart';
import 'tracking.dart';

/// Whether an entry belongs to the present profile.
bool Function(Tracked) _isOwn(Ref ref) {
  final here = ref.watch(hereProvider);
  final own = {for (final a in ref.watch(ownActivitiesProvider)) a.id};
  return (t) =>
      own.contains(t.entry.activityId) ||
      t.entry.activityId == null &&
          here.home(t.task?.profile ?? mainProfile) == here.profile;
}

/// Entries of one activity or of the present profile, latest first. Everything
/// that adds them up uses this, so the sums agree. Null while loading.
final shownSpanProvider = Provider.autoDispose.family<List<Tracked>?, Span>((
  ref,
  span,
) {
  final all = ref.watch(spanProvider(span)).value;
  if (all == null || span.activityId != null) return all;
  return all.where(_isOwn(ref)).toList();
});

/// Beginning and end of [day] in UTC milliseconds, with the hour at which a new
/// one starts.
(int, int) boundsOf(String day, int startHour) {
  final d = DateTime.parse(day);
  int at(int day) =>
      DateTime(d.year, d.month, day, startHour).millisecondsSinceEpoch;
  return (at(d.day), at(d.day + 1));
}

extension EntrySpan on Tracked {
  /// Came as the sum of a day and has no time of its own.
  bool get isWholeDay =>
      entry.source.isNotEmpty && entry.endedAt == entry.startedAt;

  /// When it took place, see [spanOf]. [times] are the metrics that hold a time.
  (int, int) span(Set<String> times) => spanOf(
    entry.startedAt,
    entry.endedAt,
    [for (final id in times) values[id] ?? 0.0].fold(0, max),
    Store.isAuto(entry.meta, 'started_at')
        ? null
        : Clock.timeOf(Store.stampIn(entry.meta, 'started_at')),
  );
}

/// Metrics that hold a time.
final timeMetricsProvider = Provider(
  (ref) => {
    for (final m in ref.watch(metricsProvider).value ?? <Metric>[])
      if (m.dimension == Dimension.time) m.id,
  },
);

/// What took place on a day, also what only reaches into it. Null while
/// loading.
final dayEntriesProvider = Provider.autoDispose.family<List<Tracked>?, String>((
  ref,
  day,
) {
  final (from, to) = boundsOf(day, ref.watch(dayStartProvider));
  final times = ref.watch(timeMetricsProvider);
  return ref.watch(_nearProvider(day)).value?.where(_isOwn(ref)).where((t) {
    if (t.isWholeDay) return t.entry.day == day;
    final (start, end) = t.span(times);
    return start < to && (end > from || start == end && start >= from);
  }).toList();
});

final _nearProvider = StreamProvider.autoDispose.family<List<Tracked>, String>((
  ref,
  day,
) {
  final db = ref.watch(storeProvider).db;
  final (from, to) = boundsOf(day, ref.watch(dayStartProvider));
  const more = 86400000;
  return watchTracked(
    db,
    db.entries.startedAt.isBetweenValues(from - more, to + more) |
        db.entries.day.equals(day),
  );
});

/// One of two things to compare.
typedef Side = ({String? activityId, String metric});

/// What the page with two metrics compares, kept on all devices.
class Pairing {
  const Pairing({
    this.a,
    this.b,
    this.period = Period.day,
    this.later = 0,
    this.days = 365,
    this.zero = false,
  });

  /// Empty if [text] cannot be read.
  factory Pairing.decode(String? text) {
    final parts = (text ?? '').split('|');
    if (parts.length != 6) return const Pairing();
    Side? side(String s) => switch (s.split(':')) {
      [final a, final m] when m.isNotEmpty => (
        activityId: a.isEmpty ? null : a,
        metric: m,
      ),
      _ => null,
    };
    return Pairing(
      a: side(parts[0]),
      b: side(parts[1]),
      period: Period.values.asNameMap()[parts[2]] ?? Period.day,
      later: int.tryParse(parts[3]) ?? 0,
      days: int.tryParse(parts[4]) ?? 365,
      zero: parts[5] == '1',
    );
  }

  final Side? a, b;
  final Period period;

  /// So many spans later than [a] is [b] looked up.
  final int later;

  /// How far back, 0 for everything.
  final int days;

  /// A span without entries counts as 0, if the metric is a sum.
  final bool zero;

  String encode() {
    String side(Side? s) =>
        s == null ? '' : '${s.activityId ?? ''}:${s.metric}';
    return [
      side(a),
      side(b),
      period.name,
      '$later',
      '$days',
      zero ? '1' : '0',
    ].join('|');
  }

  Pairing copyWith({
    Side? a,
    Side? b,
    Period? period,
    int? later,
    int? days,
    bool? zero,
  }) => Pairing(
    a: a ?? this.a,
    b: b ?? this.b,
    period: period ?? this.period,
    later: later ?? this.later,
    days: days ?? this.days,
    zero: zero ?? this.zero,
  );
}

final pairingProvider = Provider(
  (ref) => Pairing.decode(ref.watch(settingsProvider).value?['pairing']),
);

/// Totals of [m] by span. With [zero] the spans without entries between the
/// first one and [until] count as well, unless [m] is no sum.
Map<String, double> totalsOf(
  Iterable<Tracked> latestFirst,
  Measure m,
  Period period, {
  bool zero = false,
  String until = '',
}) {
  final spans = <String, List<Tracked>>{};
  for (final t in latestFirst.toList().reversed) {
    (spans[period.startOf(t.entry.day)] ??= []).add(t);
  }
  final result = {
    for (final MapEntry(:key, :value) in spans.entries)
      key: ?amountOf(value, m),
  };
  if (zero && result.isNotEmpty && m.metric.aggregation == Aggregation.sum) {
    final first = result.keys.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
    for (var s = first; s.compareTo(until) < 0; s = period.shift(s, 1)) {
      result[s] ??= 0;
    }
  }
  return result;
}

/// The points of a [Pairing], null while loading or if something is missing.
final pointsProvider = Provider.autoDispose.family<List<Point>?, Pairing>((
  ref,
  p,
) {
  final a = p.a, b = p.b, today = ref.watch(todayProvider);
  if (a == null || b == null) return null;
  final present = p.period.startOf(today);
  Map<String, double>? totals(Side s) {
    final m = ref
        .watch(shownMeasuresProvider)[s.activityId]
        ?.where((m) => m.id == s.metric)
        .firstOrNull;
    final all = ref.watch(
      shownSpanProvider((activityId: s.activityId, from: '', to: '~')),
    );
    return m == null || all == null
        ? null
        : totalsOf(all, m, p.period, zero: p.zero, until: present);
  }

  final x = totals(a), y = totals(b);
  if (x == null || y == null) return null;
  final from = p.days == 0
      ? ''
      : p.period.startOf(Period.day.shift(today, -p.days));
  return pairUp(
    x,
    y,
    // The present span is not over yet.
    where: (s) => s.compareTo(from) >= 0 && s.compareTo(present) < 0,
    partner: (s) => p.later == 0 ? s : p.period.shift(s, p.later),
    known: (s) => s.compareTo(present) < 0,
  );
});
