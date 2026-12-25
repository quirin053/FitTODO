import 'package:fittodo/core/order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the moved element changes while there is room', () {
    expect(resort([10, 99, 20], 1), {1: 15});
    expect(resort([99, 10, 20], 0), {0: -990});
    expect(resort([10, 20, 5], 2), {2: 1020});
    expect(resort([7], 0), isEmpty);
  });

  test('equal neighbours are spread out', () {
    expect(resort([0, 0, 0], 1), {0: 0, 1: 1000, 2: 2000});
    expect(resort([5, 9, 5], 1), {0: 5, 1: 1005, 2: 2005});
  });
}
