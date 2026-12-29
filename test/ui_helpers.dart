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

/// Drags the handle beside [name] to just below or above [target].
Future<void> drag(
  WidgetTester tester,
  String name,
  String target, {
  bool above = false,
}) async {
  Finder row(String text) => find
      .ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Row && w.children.lastOrNull is ReorderableDragStartListener,
        ),
      )
      .first;
  final handle = find.descendant(
    of: row(name),
    matching: find.byIcon(Icons.drag_indicator),
  );
  await tester.ensureVisible(handle);
  await tester.pumpAndSettle();
  final from = tester.getCenter(handle);
  final to = find.text(target).last;
  final gesture = await tester.startGesture(from);
  await tester.pump(const Duration(milliseconds: 50));
  final box = tester.getRect(to);
  // Rows make way as soon as the edge of the dragged one passes their middle.
  final goal = above
      ? box.top + 4
      : box.bottom + (from.dy > box.bottom ? 26 : 6);
  for (var i = 1; i <= 60; i++) {
    await gesture.moveTo(Offset(from.dx, from.dy + (goal - from.dy) * i / 60));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pumpAndSettle();
  await gesture.up();
  await tester.pumpAndSettle();
}
