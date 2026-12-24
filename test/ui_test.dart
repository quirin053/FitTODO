import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Store store;

  Future<void> start(WidgetTester tester) async {
    await initializeDateFormatting('de');
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = await Store.open(Db(NativeDatabase.memory()));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storeProvider.overrideWithValue(store)],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    // Runs before the framework checks for pending timers.
    addTearDown(store.db.close);
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> quickAdd(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).last, text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('swipe completes a task, undo brings it back', (tester) async {
    await start(tester);
    await quickAdd(tester, 'Einkaufen');
    expect(find.text('Einkaufen'), findsOneWidget);
    await tester.drag(find.text('Einkaufen'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsNothing);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('the description keeps what is typed after a pause', (
    tester,
  ) async {
    await start(tester);
    await quickAdd(tester, 'Einkaufen');
    await tester.tap(find.text('Einkaufen'));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextField, 'Beschreibung (Markdown)');
    await tester.tap(field);
    await tester.enterText(field, '# Liste');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('# Liste'), findsOneWidget, reason: 'still editing');
    await tester.enterText(find.text('# Liste'), '# Liste\n\n- Milch');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Milch'), findsOneWidget, reason: 'formatted');
    expect(
      (await store.db.select(store.db.tasks).getSingle()).notes,
      '# Liste\n\n- Milch',
    );
    await stop(tester);
  });

  testWidgets('subtasks are hidden until asked for', (tester) async {
    await start(tester);
    await quickAdd(tester, 'Projekt');
    await tester.longPress(find.text('Projekt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Subtask hinzufügen …'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Teil');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nicht zugeordnet'));
    await tester.pumpAndSettle();
    expect(find.text('Teil'), findsNothing);
    await tester.tap(find.byTooltip('Subtasks einblenden'));
    await tester.pumpAndSettle();
    expect(find.text('Teil'), findsOneWidget);
    await stop(tester);
  });
}
