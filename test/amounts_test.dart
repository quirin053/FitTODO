import 'package:drift/drift.dart' show Insertable;
import 'package:fittodo/core/dates.dart';
import 'package:fittodo/core/period.dart';
import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/amounts.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'ui_helpers.dart' as ui;

List<Insertable> _entry(
  String id,
  String day,
  Map<String, double> values, {
  String activity = 'a',
  int at = 0,
}) => [
  EntriesCompanion(
    id: Value(id),
    activityId: Value(activity),
    day: Value(day),
    startedAt: Value(DateTime.parse(day).millisecondsSinceEpoch + at),
  ),
  for (final MapEntry(:key, :value) in values.entries)
    EntryValuesCompanion(
      id: Value('$id:$key:0'),
      entryId: Value(id),
      metricId: Value(key),
      value: Value(value),
    ),
];

void main() {
  // 2026-12-23 is a Wednesday.
  Future<Harness> create() => Harness.create(today: '2026-12-23');

  Future<Amounts> amounts(Harness h, Period p) async {
    h.container.listen(amountsProvider(p), (_, _) {});
    await h.settled();
    return h.container.read(amountsProvider(p)).requireValue;
  }

  test('each period only counts its own days', () async {
    final h = await create();
    await h.store.write([
      ..._entry('today', '2026-12-23', {'steps': 1}),
      ..._entry('again', '2026-12-23', {'steps': 1}, at: 1),
      ..._entry('monday', '2026-12-21', {'steps': 10}),
      ..._entry('sunday', '2026-12-20', {'steps': 100}),
      ..._entry('november', '2026-11-30', {'steps': 1000}),
      ..._entry('tomorrow', '2026-12-24', {'steps': 10000}),
      ..._entry('other', '2026-12-23', {'steps': 5}, activity: 'b'),
    ]);
    expect(await amounts(h, Period.day), {
      ('a', 'steps'): 2,
      ('b', 'steps'): 5,
    });
    expect((await amounts(h, Period.week))[('a', 'steps')], 10012);
    expect((await amounts(h, Period.month))[('a', 'steps')], 10112);
    expect((await amounts(h, Period.total))[('a', 'steps')], 11112);

    await h.store.write([
      const EntriesCompanion(id: Value('again'), deleted: Value(true)),
    ]);
    expect((await amounts(h, Period.day))[('a', 'steps')], 1);
    await h.goTo('2026-12-24');
    expect(await amounts(h, Period.day), {('a', 'steps'): 10000});
  });

  test('every metric is combined in its own way', () async {
    final h = await create();
    await h.store.write([
      for (final how in Aggregation.values)
        MetricsCompanion(
          id: Value(how.name),
          name: Value(how.name),
          aggregation: Value(how),
        ),
      for (final (i, v) in [4.0, 9.0, 2.0].indexed)
        ..._entry('$i', '2026-12-23', {
          for (final how in Aggregation.values) how.name: v,
        }, at: i),
    ]);
    expect(await amounts(h, Period.day), {
      ('a', 'sum'): 15,
      ('a', 'max'): 9,
      ('a', 'avg'): 5,
      ('a', 'min'): 2,
      ('a', 'last'): 2,
    });
  });

  test('an unknown period falls back to the common one', () async {
    final h = await create();
    await h.store.write([
      amountSetting(null, const AmountOptions(period: 'week')),
      amountSetting('a', const AmountOptions(period: 'decade')),
      amountSetting('b', const AmountOptions(period: AmountOptions.off)),
    ]);
    h.container.listen(settingsProvider, (_, _) {});
    await h.settled();
    expect(h.container.read(amountPeriodProvider('a')), Period.week);
    expect(h.container.read(amountPeriodProvider('b')), null);
  });

  ui.appTest('the list shows amounts, for all activities or one', (
    tester,
  ) async {
    await ui.store.write([
      const ActivitiesCompanion(id: Value('a'), name: Value('Alltag')),
      const MetricsCompanion(
        id: Value('pain'),
        name: Value('Schmerz'),
        kind: Value(MetricKind.yesNo),
      ),
      for (final (i, m) in ['steps', 'distance', 'pulse', 'pain'].indexed)
        ActivityMetricsCompanion(
          id: Value('a:$m'),
          activityId: const Value('a'),
          metricId: Value(m),
          sort: Value(i.toDouble()),
        ),
      ..._entry('old', '2020-01-01', {'steps': 500}),
      ..._entry('e', dayOf(DateTime.now()), {'steps': 8432}),
    ]);
    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Finder line(String s) => find.text(s, findRichText: true);

    await tap(find.text('Activities'));
    expect(line('8432 Schritte'), findsOneWidget);
    expect(line('Distanz 0 km'), findsOneWidget);
    expect(line('Puls –'), findsOneWidget);
    expect(line('Schmerz –'), findsOneWidget);

    await tap(find.byTooltip('Zeitraum der Werte'));
    await tap(find.widgetWithText(CheckedPopupMenuItem<String>, 'Insgesamt'));
    expect(line('8932 Schritte'), findsOneWidget);

    await tester.longPress(find.text('Alltag'));
    await tester.pumpAndSettle();
    await tap(find.text('Werte in der Liste …'));
    expect(find.text('Wie alle (Insgesamt)'), findsOneWidget);
    await tap(find.widgetWithText(ChoiceChip, 'Heute'));
    await tap(find.widgetWithText(FilterChip, 'Puls'));
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(line('8432 Schritte'), findsOneWidget);
    expect(line('Distanz 0 km'), findsOneWidget);
    expect(line('Puls –'), findsNothing);
  });
}
