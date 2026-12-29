import 'package:fittodo/core/dates.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/ui/activity_page.dart';
import 'package:fittodo/ui/history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart' show Value;
import 'ui_helpers.dart';

void main() {
  Future<void> activity(String name, List<String> metrics) => store.write([
    ActivitiesCompanion(id: const Value('a'), name: Value(name)),
    for (final (i, m) in metrics.indexed)
      ActivityMetricsCompanion(
        id: Value('a:$m'),
        activityId: const Value('a'),
        metricId: Value(m),
        sort: Value(i.toDouble()),
      ),
  ]);

  appTest('sets are tracked and corrected', (tester) async {
    await activity('Bankdrücken', ['reps', 'weight']);
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tracken'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('+10').first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('+10').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Satz fertig'));
    await tester.pumpAndSettle();
    expect(find.text('1. 20 Wdh. mit 10 kg'), findsNothing);
    expect(find.text('1. 20 Wdh. · 10 kg'), findsOneWidget);
    await tester.tap(find.text('Satz wiederholen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bankdrücken'));
    await tester.pumpAndSettle();
    final entry = find.textContaining('2 × 20 Wdh. mit 10 kg · Volumen 400 kg');
    await tester.scrollUntilVisible(
      entry,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // The message about the saved entry covers it for a while.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Satz entfernen').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.textContaining('20 Wdh. · 10 kg'), findsOneWidget);
  });

  appTest('a goal shows its progress and the chart its history', (
    tester,
  ) async {
    await activity('Laufen', ['distance']);
    final today = dayOf(DateTime.now());
    await store.write([
      for (final (id, day, km) in [
        ('e1', today, 6.0),
        ('e2', addDays(today, -7), 4.0),
      ]) ...[
        EntriesCompanion(
          id: Value(id),
          activityId: const Value('a'),
          day: Value(day),
          startedAt: Value(DateTime.parse(day).millisecondsSinceEpoch),
        ),
        EntryValuesCompanion(
          id: Value('$id:distance:0'),
          entryId: Value(id),
          metricId: const Value('distance'),
          value: Value(km * 1000),
        ),
      ],
    ]);
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laufen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Goal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Mindestens'), '10');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('6 von 10 km pro Woche'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byTooltip('Früher'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final chart = tester.widget<HistoryChart>(find.byType(HistoryChart));
    expect(chart.values.sublist(9), [0, 4, 6]);
    expect(chart.goals, [(10, 'Goal 10')]);
    expect(find.textContaining('Diese Woche · KW '), findsOneWidget);
    await tester.tap(
      find.byTooltip(RegExp(r'^Letzte Woche · KW \d+: 4 km · Ø 1 km$')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Letzte Woche · KW '), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(EntryList),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: find.byType(EntryList), matching: find.text('4 km')),
      findsOneWidget,
    );
    expect(find.text('6 km'), findsNothing);
  });

  appTest('a goal can have a limit or be a range', (tester) async {
    await activity('Schlaf', ['distance']);
    final today = dayOf(DateTime.now());
    await store.write([
      EntriesCompanion(
        id: const Value('e'),
        activityId: const Value('a'),
        day: Value(today),
        startedAt: Value(DateTime.parse(today).millisecondsSinceEpoch),
      ),
      const EntryValuesCompanion(
        id: Value('e:distance:0'),
        entryId: Value('e'),
        metricId: Value('distance'),
        value: Value(8000),
      ),
    ]);
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schlaf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Goal'));
    await tester.pumpAndSettle();
    final least = find.widgetWithText(TextField, 'Mindestens'),
        most = find.widgetWithText(TextField, 'Höchstens');
    await tester.enterText(least, '9');
    await tester.enterText(most, '7');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.textContaining('von klein nach groß'), findsOneWidget);
    await tester.enterText(least, '7');
    await tester.enterText(most, '9');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('8 von 7 bis 9 km pro Woche'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.tap(find.text('8 von 7 bis 9 km pro Woche'));
    await tester.pumpAndSettle();
    await tester.enterText(least, '');
    await tester.enterText(most, '5');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('8 von höchstens 5 km pro Woche'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(HistoryChart),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final chart = tester.widget<HistoryChart>(find.byType(HistoryChart));
    expect(chart.goals, [(5, 'Höchstens 5')]);
  });

  test('grid lines have round distances', () {
    expect(niceStep(6), 2);
    expect(niceStep(20), 5);
    expect(niceStep(390), 100);
    expect(niceStep(.3), closeTo(.1, 1e-9));
  });
}
