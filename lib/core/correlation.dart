import 'dart:math';

/// Two values of the same span, such as a day, called by its first day.
typedef Point = ({String span, double x, double y});

/// Matches what [a] and [b] know about the same span, or [b] about the
/// [partner] of it. Spans that only one of them knows stay out.
List<Point> pairUp(
  Map<String, double> a,
  Map<String, double> b, {
  required bool Function(String span) where,
  required String Function(String span) partner,
  required bool Function(String span) known,
}) => [
  for (final MapEntry(key: span, value: x) in a.entries)
    if (where(span))
      if (partner(span) case final other when known(other))
        if (b[other] case final y?) (span: span, x: x, y: y),
]..sort((a, b) => a.span.compareTo(b.span));

/// How two metrics move together.
typedef Relation = ({
  /// Pearson, from -1 to 1.
  double r,

  /// The line through the points.
  double slope,
  double start,

  /// Mean of y where x is below its [middle], and where it is not.
  double middle,
  double below,
  double above,
});

/// Fewer points than this say nothing.
const fewPoints = 10;

/// Null with less than three points, or if one side never changes.
Relation? relate(List<Point> points) {
  final n = points.length;
  if (n < 3) return null;
  double mean(Iterable<double> v) => v.reduce((a, b) => a + b) / v.length;
  final mx = mean(points.map((p) => p.x)), my = mean(points.map((p) => p.y));
  var xx = 0.0, yy = 0.0, xy = 0.0;
  for (final p in points) {
    xx += (p.x - mx) * (p.x - mx);
    yy += (p.y - my) * (p.y - my);
    xy += (p.x - mx) * (p.y - my);
  }
  // Binary rounding is no change.
  if (xx <= 1e-12 * mx * mx * n || yy <= 1e-12 * my * my * n) return null;
  final sorted = [for (final p in points) p.x]..sort();
  var middle = sorted[n ~/ 2];
  // Something has to be below it.
  if (middle == sorted.first) {
    middle = sorted.firstWhere((x) => x > middle);
  }
  return (
    r: (xy / sqrt(xx * yy)).clamp(-1, 1),
    slope: xy / xx,
    start: my - xy / xx * mx,
    middle: middle,
    below: mean([
      for (final p in points)
        if (p.x < middle) p.y,
    ]),
    above: mean([
      for (final p in points)
        if (p.x >= middle) p.y,
    ]),
  );
}

/// Whether chance alone would hardly bring [r] with [n] points: twice the
/// usual error.
bool isClear(double r, int n) => n >= fewPoints && r.abs() > 2 / sqrt(n);
