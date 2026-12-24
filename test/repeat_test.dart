import 'package:fittodo/core/repeat.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void expectDays(Repeat r, String from, List<String> days) {
    expect(r.from(from).take(days.length).toList(), days, reason: r.rule);
    final again = Repeat.parse(r.rule);
    expect(again.from(from).take(days.length).toList(), days);
    expect(again.label, r.label);
  }

  test('days and weeks', () {
    expectDays(const Repeat(RepeatUnit.day, interval: 3), '2026-02-26', [
      '2026-02-26', '2026-03-01', '2026-03-04', //
    ]);
    expectDays(const Repeat(RepeatUnit.week), '2026-12-24', [
      '2026-12-24', '2026-12-31', '2027-01-07', //
    ]);
    expectDays(
      const Repeat(RepeatUnit.week, interval: 2, weekdays: {5, 1}),
      '2026-12-24',
      ['2026-12-25', '2027-01-04', '2027-01-08', '2027-01-18'],
    );
  });

  test('daylight saving does not shift days', () {
    expectDays(const Repeat(RepeatUnit.day), '2026-03-28', [
      '2026-03-28', '2026-03-29', '2026-03-30', //
    ]);
    expectDays(const Repeat(RepeatUnit.day), '2026-10-24', [
      '2026-10-24', '2026-10-25', '2026-10-26', //
    ]);
  });

  test('months use their last day if they are too short', () {
    expectDays(const Repeat(RepeatUnit.month), '2028-01-31', [
      '2028-01-31', '2028-02-29', '2028-03-31', '2028-04-30', //
    ]);
    expectDays(const Repeat(RepeatUnit.month, monthDay: -1), '2026-02-01', [
      '2026-02-28', '2026-03-31', //
    ]);
    expectDays(const Repeat(RepeatUnit.month, monthDay: 15), '2026-12-24', [
      '2027-01-15', '2027-02-15', //
    ]);
  });

  test('nth weekday of a month', () {
    expectDays(
      const Repeat(RepeatUnit.month, weekdays: {2}, nth: 2),
      '2026-12-01',
      ['2026-12-08', '2027-01-12', '2027-02-09'],
    );
    expectDays(
      const Repeat(RepeatUnit.month, weekdays: {5}, nth: -1),
      '2026-12-01',
      ['2026-12-25', '2027-01-29', '2027-02-26'],
    );
  });

  test('leap day every year', () {
    expectDays(const Repeat(RepeatUnit.year), '2028-02-29', [
      '2028-02-29', '2029-02-28', '2030-02-28', '2031-02-28', '2032-02-29', //
    ]);
  });

  test('labels', () {
    String label(String rule) => Repeat.parse(rule).label;
    expect(label('FREQ=DAILY'), 'Jeden Tag');
    expect(
      label('FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE'),
      'Alle 2 Wochen: Mo, Mi',
    );
    expect(label('FREQ=MONTHLY;BYDAY=-1FR'), 'Jeden Monat am letzten Freitag');
    expect(label('FREQ=MONTHLY;BYMONTHDAY=-1'), 'Jeden Monat am letzten Tag');
  });
}
