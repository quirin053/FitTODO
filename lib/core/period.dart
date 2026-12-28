import 'package:intl/intl.dart';

import 'dates.dart';
import 'units.dart';

/// Spans of time that goals and the history use. Weeks begin on Monday.
enum Period {
  day('Tag', 'pro Tag', 'Tage'),
  week('Woche', 'pro Woche', 'Wochen'),
  month('Monat', 'pro Monat', 'Monate'),
  total('Insgesamt', 'insgesamt', '');

  const Period(this.label, this.per, this.many);
  final String label, per, many;

  /// First day of the span that [day] belongs to.
  String startOf(String day) => switch (this) {
    Period.day => day,
    week => addDays(day, 1 - DateTime.parse(day).weekday),
    month => '${day.substring(0, 7)}-01',
    total => '',
  };

  /// First day [n] spans after the one that begins on [start].
  String shift(String start, int n) => switch (this) {
    Period.day => addDays(start, n),
    week => addDays(start, 7 * n),
    month => _month(DateTime.parse(start), n),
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

/// Spans in a row that kept to [goal]. The present one does not break the row
/// until it is over, unless a limit is exceeded for good. It counts once
/// [goal] is reached, with a limit only when it is over.
Streak streakOf(
  Period period,
  Map<String, double> totals,
  Bounds goal,
  Aggregation aggregation,
  String today,
) {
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
    run = last != null && period.shift(last, 1) == start ? run + 1 : 1;
    if (run > best) best = run;
    last = start;
  }
  final broken =
      (aggregation == Aggregation.sum || aggregation == Aggregation.max) &&
      goal.exceeded(totals[current] ?? 0);
  final alive =
      !broken && (last == current || last == period.shift(current, -1));
  return (now: alive ? run : 0, best: best);
}
