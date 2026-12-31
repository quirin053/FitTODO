import 'dart:math';

/// What [units] bring at [amount] per unit. With an exponent above 1 long
/// distances bring more than several short ones.
double earn(double units, double amount, double exponent) => units <= 0
    ? 0
    // Hides binary rounding such as 2.9999999.
    : (amount * pow(units, exponent) * 1e6).round() / 1e6;

/// How far purchases have driven up a price. Each adds 1, and without any it
/// falls by 1 every [coolDays]. [times] and [now] are milliseconds.
double heat(Iterable<int> times, int now, double? coolDays) {
  var heat = 0.0, last = 0;
  double cooled(int at) => coolDays == null || coolDays <= 0
      ? heat
      : max(0, heat - (at - last) / (coolDays * Duration.millisecondsPerDay));
  for (final t in times.toList()..sort()) {
    heat = cooled(t) + 1;
    last = t;
  }
  return cooled(now);
}

/// What something costs at first, and how purchases change that.
typedef Pricing = ({
  double base,
  double factor,
  double surcharge,
  double? coolDays,
});

/// Price after [heat] purchases: a factor per purchase, a fixed surcharge per
/// purchase, or both.
double priceAt(double base, double heat, double factor, double surcharge) =>
    (base * pow(factor, heat) + surcharge * heat).roundToDouble();

extension PricingAt on Pricing {
  /// Price at [now] after purchases at the times [sold] and [more] others.
  double at(Iterable<int> sold, int now, {int more = 0}) =>
      priceAt(base, heat(sold, now, coolDays) + more, factor, surcharge);
}

/// The balance somebody entered: a new one, or a change such as "+50" or
/// "-20". Never below zero, or below the debts there were.
double? correctedBalance(String input, double balance) {
  final text = input.replaceAll(' ', '').replaceAll(',', '.');
  final number = double.tryParse(text);
  if (number == null || !number.isFinite) return null;
  final change = text.startsWith('+') || text.startsWith('-');
  return max(min(0, balance), change ? balance + number : number);
}

typedef Level = ({int level, double xp, double needed});

/// The first level takes [base] experience, each further one [factor] times
/// as much.
Level levelOf(double xp, double base, double factor) {
  var level = 1, needed = base;
  while (xp >= needed && level < 1000) {
    xp -= needed;
    needed *= factor;
    level++;
  }
  return (level: level, xp: max(0, xp), needed: needed);
}

/// When and how much reaching a level brings: [base] at [first], and more with
/// each further step of [every] levels, by a factor, a fixed surcharge or both.
typedef LevelSteps = ({
  int first,
  int every,
  int? last,
  double base,
  double factor,
  double surcharge,
});

extension LevelStepsAt on LevelSteps {
  bool includes(int level) =>
      level >= first &&
      level <= (last ?? level) &&
      (level - first) % max(1, every) == 0;

  /// The first level above [level] that brings something, null for none.
  int? after(int level) {
    final step = max(1, every);
    final next = level < first
        ? first
        : first + ((level - first) ~/ step + 1) * step;
    return next <= (last ?? next) ? next : null;
  }

  /// What reaching [level] brings. Whole amounts stay whole.
  double at(int level) {
    final n = (level - first) / max(1, every);
    // Steep factors would end in infinity.
    final amount = (base * pow(factor, n) + surcharge * n).clamp(0.0, 1e9);
    final whole = base == base.roundToDouble();
    return whole ? amount.roundToDouble() : (amount * 100).round() / 100;
  }
}
