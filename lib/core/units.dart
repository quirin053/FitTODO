import 'dart:math' show ln10, log, min;
import 'dart:math' as math;

/// How several values of a metric become one.
enum Aggregation {
  sum('Summe'),
  max('Höchstwert'),
  avg('Durchschnitt'),
  min('Minimum'),
  last('Letzter Wert');

  const Aggregation(this.label);
  final String label;

  /// [values] from first to last, each one as it was tracked. An average of
  /// averages would be wrong.
  double of(Iterable<double> values) => values.isEmpty
      ? 0
      : switch (this) {
          sum => values.reduce((a, b) => a + b),
          max => values.reduce(math.max),
          avg => values.reduce((a, b) => a + b) / values.length,
          min => values.reduce(math.min),
          last => values.last,
        };
}

/// Fixed metric dimensions. Values are stored in the unit with factor 1.
enum Dimension {
  time('Zeit', {'s': 1, 'min': 60, 'h': 3600}),
  distance('Distanz', {'mm': .001, 'cm': .01, 'm': 1, 'km': 1000}),
  mass('Masse', {'g': 1, 'kg': 1000, 't': 1000000}),
  volume('Volumen', {'ml': 1, 'l': 1000}),
  energy('Energie', {'kJ': 1, 'kcal': 4.184}),

  /// Plain numbers. The unit is a free label such as "Wdh." or "Seiten".
  count('Anzahl', {});

  const Dimension(this.label, this.units);
  final String label;
  final Map<String, double> units;

  double factor(String unit) => units[unit] ?? 1;

  /// The unit values are stored in, null for plain numbers.
  String? get base => units.entries.where((u) => u.value == 1).firstOrNull?.key;

  /// "1,5 km" for 1500 m shown in km.
  String format(double value, String unit) =>
      '${formatNumber(value / factor(unit))} $unit'.trimRight();
}

/// What a metric asks for.
enum MetricKind {
  amount('Menge'),
  scale('Skala'),
  yesNo('Ja/Nein'),
  choice('Auswahl');

  const MetricKind(this.label);
  final String label;
}

/// The possible answers of a metric that is no amount. Entries hold numbers:
/// 0 or 1 for no and yes, otherwise the position from 1.
class Answers {
  Answers(this.kind, String stored)
    : labels = kind == MetricKind.yesNo
          ? const ['Nein', 'Ja']
          : [
              for (final l in stored.split('\n'))
                if (l.trim().isNotEmpty) l.trim(),
            ];

  final MetricKind kind;
  final List<String> labels;

  int get _first => kind == MetricKind.yesNo ? 0 : 1;

  /// Every answer with its value.
  Map<double, String> get all => {
    for (final (i, l) in labels.indexed) (i + _first).toDouble(): l,
  };

  /// The name of the answer, or what several of them make together.
  String format(double value) =>
      all[value] ??
      '${formatNumber(value)} '
          '${kind == MetricKind.yesNo ? '× Ja' : 'von ${labels.length}'}';

  /// Understands the name of an answer, its beginning or its number.
  double? parse(String text) {
    final wanted = text.trim().toLowerCase();
    if (wanted.isEmpty) return null;
    for (final MapEntry(key: value, value: label) in all.entries) {
      if (label.toLowerCase() == wanted) return value;
    }
    if (parseNumber(wanted) case final number?) {
      return all.containsKey(number) ? number : null;
    }
    final starts = [
      for (final MapEntry(key: value, value: label) in all.entries)
        if (label.toLowerCase().startsWith(wanted)) value,
    ];
    return starts.length == 1 ? starts.single : null;
  }
}

/// Two decimals, or as many as it takes to show two digits of a small number.
String formatNumber(double v) {
  final size = v.abs();
  final digits = size > 0 && size < .1
      ? min(8, 1 - (log(size) / ln10).floor())
      : 2;
  final s = v.toStringAsFixed(digits);
  return s.replaceFirst(RegExp(r'\.?0+$'), '').replaceFirst('.', ',');
}

double? parseNumber(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

/// "45 min", "2 h" or "1 h 30 min".
String durationLabel(int seconds) {
  final minutes = (seconds / 60).round(), h = minutes ~/ 60, m = minutes % 60;
  return [if (h > 0) '$h h', if (m > 0 || h == 0) '$m min'].join(' ');
}

/// "12 / 30 min" for the time spent on something and what was expected.
String effortLabel(double spent, int? estimate) {
  if (estimate == null && spent >= 60) return durationLabel(spent.round());
  final done = spent > 0 && spent < 60 ? '< 1' : '${(spent / 60).round()}';
  return estimate == null
      ? '$done min'
      : '$done / ${(estimate / 60).round()} min';
}

/// "1:05:09" or "5:09". Negative while a timer runs past zero.
String formatDuration(num seconds) {
  final s = seconds.abs().floor();
  String two(int n) => n.toString().padLeft(2, '0');
  final h = s ~/ 3600, m = s ~/ 60 % 60;
  final text = h > 0 ? '$h:${two(m)}:${two(s % 60)}' : '$m:${two(s % 60)}';
  return seconds < 0 && s > 0 ? '-$text' : text;
}
