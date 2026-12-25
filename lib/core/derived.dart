import 'dart:math';

/// Values of one set by metric id.
typedef Values = Map<String, double>;

/// Ids of the metrics a [Derived] value is made of.
typedef Inputs = ({
  String? time,
  String? distance,
  String? reps,
  String? weight,
});

/// Worked out from what was tracked, never stored.
enum Derived {
  pace('Pace', 'min/km'),
  speed('Tempo', 'km/h', usual: false),
  volume('Volumen', 'kg'),
  oneRep('Maximalgewicht', 'kg');

  const Derived(this.label, this.unit, {this.usual = true});
  final String label, unit;

  /// Shown unless somebody turns it off.
  final bool usual;

  bool get _isMove => this == pace || this == speed;

  bool fits(Inputs i) => _isMove
      ? i.time != null && i.distance != null
      : i.reps != null && i.weight != null;

  /// For all [entries] together, each with its sets. Null if none has what it
  /// takes. Seconds per kilometre, kilometres per hour or grams.
  double? of(Iterable<List<Values>> entries, Inputs i) {
    if (_isMove) {
      var time = 0.0, distance = 0.0;
      for (final sets in entries) {
        double sum(String? id) => sets.fold(0, (sum, s) => sum + (s[id] ?? 0));
        final t = sum(i.time), d = sum(i.distance);
        // Only one of them would distort the others.
        if (t <= 0 || d <= 0) continue;
        time += t;
        distance += d;
      }
      if (distance == 0) return null;
      return this == pace ? time / distance * 1000 : distance / time * 3.6;
    }
    final parts = [
      for (final s in entries.expand((sets) => sets))
        if ((s[i.reps], s[i.weight]) case (final reps?, final weight?)
            when reps > 0 && weight > 0)
          if (this == volume)
            reps * weight
          // Epley. Many repetitions say little about a single one.
          else if (reps <= 12)
            reps == 1 ? weight : weight * (1 + reps / 30),
    ];
    if (parts.isEmpty) return null;
    return parts.reduce(this == volume ? (a, b) => a + b : max);
  }
}

typedef Suggestion = ({double value, bool raised});

/// What to try next, from the last sets of an exercise. Each has a [value] such
/// as the weight, and what was [reached] with it. Once [after] sets reached
/// [full], it goes on by [raise] from the value that all of them had. Otherwise
/// the best value stays. With a negative [raise] less is better.
Suggestion? suggest(
  Iterable<({double value, double reached})> sets, {
  required double raise,
  required int after,
  required double full,
}) {
  int better(double a, double b) => raise < 0 ? a.compareTo(b) : b.compareTo(a);
  final all = [for (final s in sets) s.value]..sort(better);
  if (all.isEmpty) return null;
  final done = [
    for (final s in sets)
      if (s.reached >= full) s.value,
  ]..sort(better);
  if (after > 0 && done.length >= after) {
    final next = done[after - 1] + raise;
    if (next > 0 && better(next, all.first) < 0) {
      return (value: next, raised: true);
    }
  }
  return (value: all.first, raised: false);
}
