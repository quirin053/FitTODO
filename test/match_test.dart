import 'package:fittodo/core/match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names are found by their words', () {
    expect(matchRank('ste', 'Steuer abgeben'), 0);
    expect(matchRank('STEUER', 'Steuer abgeben'), 0);
    expect(matchRank('abg ste', 'Steuer abgeben'), 1);
    expect(matchRank('arbeit', 'Zu „Arbeit“ wechseln'), 1);
    expect(matchRank('euer', 'Steuer abgeben'), 2);
    expect(matchRank('steuer büro', 'Steuer abgeben'), null);
    expect(matchRank('', 'Steuer abgeben'), 0);
  });
}
