import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

late Store store;

Future<void> start(
  WidgetTester tester, [
  List<Override> overrides = const [],
]) async {
  await initializeDateFormatting('de');
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  store = await Store.open(Db(NativeDatabase.memory()));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [storeProvider.overrideWithValue(store), ...overrides],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  // Runs before the framework checks for pending timers.
  addTearDown(store.db.close);
}

/// Always takes the app down again. Closing the database would otherwise
/// wait forever after a failure.
void appTest(
  String name,
  Future<void> Function(WidgetTester) body, {
  List<Override> overrides = const [],
}) => testWidgets(name, (tester) async {
  await start(tester, overrides);
  try {
    await body(tester);
  } finally {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }
});

Future<void> quickAdd(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).last, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}
