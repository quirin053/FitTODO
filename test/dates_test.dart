import 'package:fittodo/core/dates.dart';
import 'package:fittodo/core/period.dart';
import 'package:fittodo/core/units.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  test('the day starts at the configured hour', () {
    expect(todayAt(DateTime(2026, 3, 1, 3, 59), 4), '2026-02-28');
    expect(todayAt(DateTime(2026, 3, 1, 4), 4), '2026-03-01');
    expect(todayAt(DateTime(2026, 3, 1), 0), '2026-03-01');
  });

  test('days ignore daylight saving and cross years', () {
    expect(addDays('2026-03-28', 1), '2026-03-29');
    expect(addDays('2026-10-24', 2), '2026-10-26');
    expect(daysBetween('2026-03-28', '2026-03-30T08:00'), 2);
    expect(addDays('2028-02-28', 1), '2028-02-29');
    expect(addDays('2026-12-31', 1), '2027-01-01');
  });

  test('calendar weeks follow their Thursday', () {
    expect(weekOf('2026-12-28'), 53);
    expect(weekOf('2027-01-03'), 53, reason: 'the first days of 2027');
    expect(weekOf('2027-01-04'), 1);
    expect(weekOf('2024-12-30'), 1, reason: 'the last days of 2024');
    expect(weekOf('2026-01-01'), 1);
    expect(Period.week.title('2026-12-14', '2026-12-28'), endsWith('· KW 51'));
  });

  test('relative dates resolve against the occurrence', () {
    expect(resolveWhen('+4', '2026-12-28'), '2027-01-01');
    expect(resolveWhen('+1T18:00', '2026-12-28'), '2026-12-29T18:00');
    expect(resolveWhen('2026-05-01', '2026-12-28'), '2026-05-01');
    expect(resolveWhen(null, '2026-12-28'), null);
    expect(toRelative('2027-01-01T09:30', '2026-12-28'), '+4T09:30');
    expect(toRelative('2026-12-01', '2026-12-28'), '2026-12-01');
  });

  test('labels', () {
    const today = '2026-12-24';
    expect(whenLabel('2026-12-24T18:00', today), 'Heute 18:00');
    expect(whenLabel('2026-12-25', today), 'Morgen');
    expect(whenLabel('2026-12-28', today), 'Montag');
    expect(whenLabel('2027-01-04', today), '4.1.2027');
    expect(whenLabel('+0', today), 'Am selben Tag');
    expect(whenLabel('+4T18:00', today), '4 Tage später 18:00');
  });

  test('urgency grows with priority and towards the due date', () {
    const today = '2026-12-24';
    expect(urgency(0, null, today), 0);
    expect(urgency(3, null, today), 50);
    expect(urgency(0, '2027-01-20', today), 0);
    expect(urgency(0, '2026-12-31', today), 25);
    expect(urgency(0, '2026-12-24T20:00', today), 50);
    expect(urgency(3, '2026-12-01', today), 100);
  });

  test('numbers and durations', () {
    expect(Dimension.distance.format(1500, 'km'), '1,5 km');
    expect(Dimension.distance.format(1500, 'm'), '1500 m');
    expect(Dimension.count.format(10, 'Wdh.'), '10 Wdh.');
    expect(formatNumber(100), '100');
    expect(formatNumber(0.25), '0,25');
    expect(parseNumber(' 2,5 '), 2.5);
    expect(formatDuration(65), '1:05');
    expect(formatDuration(3909.7), '1:05:09');
    expect(formatDuration(-5), '-0:05');
  });
}
