import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/main.dart';
import 'package:fittodo/platform/system.dart';
import 'package:fittodo/ui/codes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

/// Instances need the id of their template to be a UUID.
const waste = '01a2aa6f-7558-72de-8805-8ecc02831596';

void main() {
  late ValueChanged<String> scan;
  final overrides = [
    cameraProvider.overrideWithValue((onCode) {
      scan = onCode;
      return const Text('Kamera');
    }),
  ];

  Future<List<Task>> tasks() =>
      (store.db.select(store.db.tasks)..where((t) => t.isTemplate.not())).get();

  appTest('a barcode orders something again', (tester) async {
    openScanner(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
    scan('4001686301234');
    await tester.pumpAndSettle();
    expect(find.text('Neuer Code'), findsOneWidget);
    expect(find.text('Kamera', skipOffstage: false), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'Milch kaufen');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task „Milch kaufen“ anlegen'));
    await tester.pumpAndSettle();
    expect(find.text('„Milch kaufen“ angelegt'), findsOneWidget);
    expect((await tasks()).single.title, 'Milch kaufen');

    // The camera keeps seeing it.
    scan('4001686301234');
    await tester.pumpAndSettle();
    expect(find.textContaining('schon offen'), findsNothing);
    scan('unbekannt');
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    scan('4001686301234');
    await tester.pumpAndSettle();
    expect(find.text('„Milch kaufen“ ist schon offen'), findsOneWidget);
    expect((await tasks()).length, 1);
  }, overrides: overrides);

  appTest('its own QR code needs no assignment', (tester) async {
    await store.write([
      const TasksCompanion(
        id: Value(waste),
        title: Value('Müll'),
        isTemplate: Value(true),
      ),
    ]);
    await tester.pumpAndSettle();
    openScanner(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
    scan('$appScheme://start/$waste');
    await tester.pumpAndSettle();
    expect(find.text('„Müll“ angelegt'), findsOneWidget);

    Navigator.pop(navigatorKey.currentContext!);
    showCodes(
      navigatorKey.currentContext!,
      'start/$waste',
      'legst du „Müll“ an',
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('QR-Code'), findsOneWidget);
    await tester.tap(find.text('Vorhandenen Code zuordnen …'));
    await tester.pumpAndSettle();
    scan('123');
    await tester.pumpAndSettle();
    expect(find.text('123'), findsOneWidget);
    await tester.tap(find.byTooltip('Zuordnung entfernen'));
    await tester.pumpAndSettle();
    expect(find.text('123'), findsNothing);
  }, overrides: overrides);

  appTest('"Heute" and "Listen" open the scanner', (tester) async {
    for (final area in ['Heute', 'Listen']) {
      await tester.tap(find.text(area).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Code scannen'));
      await tester.pumpAndSettle();
      expect(find.text('Kamera'), findsOneWidget);
      Navigator.pop(navigatorKey.currentContext!);
      await tester.pumpAndSettle();
    }
  }, overrides: [...overrides, canScanProvider.overrideWithValue(true)]);
}
