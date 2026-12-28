import 'package:fittodo/core/readings.dart';
import 'package:fittodo/data/importer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_connector.dart';
import 'ui_helpers.dart';

void main() {
  final fake = FakeConnector();

  appTest(
    'any value can be linked to a metric',
    (tester) async {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day - 1, 10);
      fake.readings = [
        Reading(
          '1',
          'running',
          start.millisecondsSinceEpoch,
          start.millisecondsSinceEpoch + 3600000,
          {Stat.distance: 10000, Stat.time: 3600},
        ),
      ];
      Future<void> tap(String text) async {
        await tester.tap(find.text(text).last);
        await tester.pumpAndSettle();
      }

      await tap('Mehr');
      await tester.scrollUntilVisible(find.text('Garmin'), 200);
      await tester.ensureVisible(find.text('Garmin'));
      await tester.pumpAndSettle();
      expect(find.text('Nicht verbunden'), findsOneWidget);
      await tap('Garmin');
      expect(find.text('Tageswerte'), findsNothing);
      await tap('Verbinden');
      await tester.enterText(find.byType(TextField).last, 'test-key');
      await tap('OK');
      expect(find.text('Verbunden'), findsOneWidget);
      expect(find.text('Laufen'), findsOneWidget);
      expect(find.text('10 km, Gestern'), findsOneWidget);

      await tap('Distanz');
      await tap('Neue Activity …');
      await tap('OK');
      expect(find.text('Gewicht'), findsNothing, reason: 'wrong dimension');
      await tap('Distanz');
      expect(find.text('Laufen\nDistanz'), findsOneWidget);
      var all = await store.db.select(store.db.entries).get();
      expect(all.single.source, 'garmin:1');

      await tap('Rückgängig');
      expect(find.text('Laufen\nDistanz'), findsNothing);
      all = await store.db.select(store.db.entries).get();
      expect(all.single.deleted, isTrue);

      await tester.scrollUntilVisible(find.text('Schritte'), 200);
      expect(find.text('Noch kein Wert'), findsWidgets);

      await tester.scrollUntilVisible(find.text('Verbunden'), -200);
      final asked = fake.asked.length;
      fake.error = const BusyException();
      final refresh = find.byTooltip('Jetzt abrufen');
      for (var i = 0; i < 2; i++) {
        await tester.tap(refresh);
        await tester.pumpAndSettle();
      }
      expect(
        find.textContaining('Zu viele Abrufe, nächster Versuch ab'),
        findsOneWidget,
      );
      expect(fake.asked, hasLength(asked + 1), reason: 'locked by now');
    },
    overrides: [
      connectorsProvider.overrideWithValue([fake]),
    ],
  );
}
