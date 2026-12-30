import 'dart:math' show max;

import 'package:intl/intl.dart';

import 'dates.dart';
import 'units.dart';

/// Spans of time that goals and the history use. Weeks begin on Monday.
enum Period {
  day('Tag', 'pro Tag', 'Tage'),
  week('Woche', 'pro Woche', 'Wochen'),
  month('Monat', 'pro Monat', 'Monate'),
  year('Jahr', 'pro Jahr', 'Jahre'),
  total('Insgesamt', 'insgesamt', '');

  const Period(this.label, this.per, this.many);
  final String label, per, many;

  /// First day of the span that [day] belongs to.
  String startOf(String day) => switch (this) {
    Period.day => day,
    week => addDays(day, 1 - DateTime.parse(day).weekday),
    month => '${day.substring(0, 7)}-01',
    year => '${day.substring(0, 4)}-01-01',
    total => '',
  };

  /// First day [n] spans after the one that begins on [start].
  String shift(String start, int n) => switch (this) {
    Period.day => addDays(start, n),
    week => addDays(start, 7 * n),
    month => _month(DateTime.parse(start), n),
    year => _month(DateTime.parse(start), 12 * n),
    total => start,
  };

  static String _month(DateTime d, int n) =>
      dayOf(DateTime(d.year, d.month + n));

  /// "Diese Woche · KW 53", "14.–20. Dez. · KW 51", "November 2026".
  String title(String start, String today) {
    DateFormat format(String f) => DateFormat(f, 'de');
    final d = DateTime.tryParse(start), current = startOf(today);
    return switch (this) {
      Period.day => whenLabel(start, today),
      week =>
        '${start == current
                ? 'Diese Woche'
                : start == shift(current, -1)
                ? 'Letzte Woche'
                : _range(d!, DateTime(d.year, d.month, d.day + 6), format)} '
            '· KW ${weekOf(start)}',
      month => format('MMMM y').format(d!),
      year => start.substring(0, 4),
      total => label,
    };
  }

  static String _range(DateTime a, DateTime b, DateFormat Function(String) f) =>
      '${f(a.month == b.month ? 'd.' : 'd. MMM').format(a)}–'
      '${f(b.year == DateTime.now().year ? 'd. MMM' : 'd. MMM y').format(b)}';
}

/// Combines values, given from first to last, by the first day of their span.
Map<String, double> totalsBy(
  Period period,
  Iterable<(String day, double value)> values,
  Aggregation aggregation,
) {
  final spans = <String, List<double>>{};
  for (final (day, value) in values) {
    (spans[period.startOf(day)] ??= []).add(value);
  }
  return spans.map((start, all) => MapEntry(start, aggregation.of(all)));
}

/// What a goal asks for: at least [least], and at most [most] unless null.
typedef Bounds = ({double least, double? most});

extension BoundsCheck on Bounds {
  bool exceeded(double v) => most != null && v > most!;
  bool contains(double v) => v >= least && !exceeded(v);
}

typedef Streak = ({int now, int best});

/// Days off from [first] to [last], both included.
typedef Rest = ({String first, String last});

extension Rests on Iterable<Rest> {
  bool cover(String day) =>
      any((r) => r.first.compareTo(day) <= 0 && day.compareTo(r.last) <= 0);

  /// Whether a day from [from] until before [to] is off.
  bool touch(String from, String to) =>
      any((r) => r.first.compareTo(to) < 0 && from.compareTo(r.last) <= 0);
}

/// Spans in a row that kept to [goal]. The present one does not break the row
/// until it is over, unless a limit is exceeded for good. It counts once
/// [goal] is reached, with a limit only when it is over. With a day in [rests]
/// a span that did not keep to [goal] is passed over.
Streak streakOf(
  Period period,
  Map<String, double> totals,
  Bounds goal,
  Aggregation aggregation,
  String today, [
  List<Rest> rests = const [],
]) {
  bool rested(String start) =>
      period != Period.total && rests.touch(start, period.shift(start, 1));

  /// Whether nothing but passed over spans lies between two of them.
  bool joined(String a, String b) {
    for (var s = period.shift(a, 1); s.compareTo(b) < 0;) {
      if (!rested(s)) return false;
      s = period.shift(s, 1);
    }
    return true;
  }

  final current = period.startOf(today), limited = goal.most != null;
  final kept = [
    for (final MapEntry(:key, :value) in totals.entries)
      if (goal.contains(value) && !(limited && key == current)) key,
  ];
  // Nothing tracked is zero for a sum, and that keeps to a limit. Before the
  // first entry nobody was counting.
  if (limited &&
      goal.least <= 0 &&
      aggregation == Aggregation.sum &&
      totals.isNotEmpty) {
    var start = totals.keys.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
    for (; start.compareTo(current) < 0; start = period.shift(start, 1)) {
      if (!totals.containsKey(start)) kept.add(start);
    }
  }
  kept.sort();
  var run = 0, best = 0;
  String? last;
  for (final start in kept) {
    run = last != null && joined(last, start) ? run + 1 : 1;
    if (run > best) best = run;
    last = start;
  }
  final broken =
      (aggregation == Aggregation.sum || aggregation == Aggregation.max) &&
      goal.exceeded(totals[current] ?? 0) &&
      !rested(current);
  final alive = !broken && last != null && joined(last, current);
  return (now: alive ? run : 0, best: best);
}

/// How a span goes on if every day brings as much as those since [since] did
/// on average: when [aim] is reached, null if that takes more than ten years,
/// and how much there will be at the [end] of the span. Days off bring nothing.
({String? day, double? end}) forecast(
  Period period,
  double reached,
  double aim,
  String since,
  String today, [
  List<Rest> rests = const [],
]) {
  final off = [
    for (final r in rests)
      (daysBetween(today, r.first), daysBetween(today, r.last)),
  ];
  bool isOff(int day) => off.any((r) => r.$1 <= day && day <= r.$2);
  final begun = -daysBetween(since, today);
  var worked = 0;
  for (var i = begun; i <= 0; i++) {
    if (!isOff(i)) worked++;
  }
  final pace = reached / max(1, worked);
  final needed = pace <= 0 ? double.infinity : (aim - reached) / pace - 1e-9;
  final over = period == Period.total
      ? null
      : daysBetween(today, period.shift(period.startOf(today), 1));
  String? day;
  double? end;
  for (var i = 1, n = 0; i <= 3653; i++) {
    if (i == over) end = reached + pace * n;
    if (!isOff(i)) n++;
    if (day == null && n >= needed) day = addDays(today, i);
    if (day != null && (over == null || end != null)) break;
  }
  return (day: day, end: end);
}

/// The mean of each value and those before it, [size] together. Gaps are left
/// out, and there is nothing before the first full window.
List<double?> trendOf(List<double?> values, int size) => [
  for (var i = 0; i < values.length; i++)
    if (i < size - 1 || values[i] == null)
      null
    else
      Aggregation.avg.of(values.sublist(i - size + 1, i + 1).nonNulls),
];
