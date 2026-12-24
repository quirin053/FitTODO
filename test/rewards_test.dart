import 'package:fittodo/core/rewards.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('long distances bring more', () {
    expect(earn(5, 10, 1.2), 68);
    expect(earn(10, 10, 1.2), 158);
    expect(earn(3, 10, 1), 30);
    expect(earn(0, 10, 1.2), 0);
    expect(earn(.3, 10, 1), 3, reason: 'no rounding error');
  });

  test('every purchase raises the price', () {
    expect(
      [for (var n = 0; n < 4; n++) priceAt(100, n.toDouble(), 1.1, 0)],
      [100, 110, 121, 133],
    );
    expect(priceAt(100, 3, 1, 25), 175);
  });

  test('prices cool down', () {
    const day = Duration.millisecondsPerDay;
    expect(heat([0, 0, 0], 100 * day, null), 3, reason: 'without cooling');
    expect(heat([0, 0], day, 2), 1.5);
    expect(heat([0, 0], 10 * day, 2), 0);
    expect(heat([0, 10 * day], 10 * day, 2), 1, reason: 'never below zero');
    expect(heat([], day, 2), 0);
  });

  test('levels', () {
    expect(levelOf(0, 100, 1.5), (level: 1, xp: 0, needed: 100));
    expect(levelOf(99, 100, 1.5), (level: 1, xp: 99, needed: 100));
    expect(levelOf(100, 100, 1.5), (level: 2, xp: 0, needed: 150));
    expect(levelOf(260, 100, 1.5), (level: 3, xp: 10, needed: 225));
    expect(levelOf(-50, 100, 1.5).xp, 0);
  });
}
