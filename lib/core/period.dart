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

  /// "Diese Woche", "14.–20. Dez.", "November 2026".
  String title(String start, String today) {
    DateFormat format(String f) => DateFormat(f, 'de');
    final d = DateTime.tryParse(start), current = startOf(today);
    return switch (this) {
      Period.day => whenLabel(start, today),
      week when start == current => 'Diese Woche',
      week when start == shift(current, -1) => 'Letzte Woche',
      week => _range(d!, DateTime(d.year, d.month, d.day + 6), format),
      month => format('MMMM y').format(d!),
      total => label,
    };
  }

  static String _range(DateTime a, DateTime b, DateFormat Function(String) f) =>
      '${f(a.month == b.month ? 'd.' : 'd. MMM').format(a)}–'
      '${f(b.year == DateTime.now().year ? 'd. MMM' : 'd. MMM y').format(b)}';
}

/// Combines values by the first day of their span.
Map<String, double> totalsBy(
  Period period,
  Iterable<(String day, double value)> values,
  Aggregation aggregation,
) {
  final result = <String, double>{};
  for (final (day, value) in values) {
    result.update(
      period.startOf(day),
      (old) => aggregation.combine(old, value),
      ifAbsent: () => value,
    );
  }
  return result;
}

typedef Streak = ({int now, int best});

/// Spans in a row that reached [goal]. The present one only counts once it is
/// reached, until then it does not break the row.
Streak streakOf(
  Period period,
  Map<String, double> totals,
  double goal,
  String today,
) {
  final reached = [
    for (final MapEntry(:key, :value) in totals.entries)
      if (value >= goal) key,
  ]..sort();
  var run = 0, best = 0;
  String? last;
  for (final start in reached) {
    run = last != null && period.shift(last, 1) == start ? run + 1 : 1;
    if (run > best) best = run;
    last = start;
  }
  final current = period.startOf(today);
  final alive = last == current || last == period.shift(current, -1);
  return (now: alive ? run : 0, best: best);
}
