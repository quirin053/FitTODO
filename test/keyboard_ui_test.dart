import 'package:fittodo/data/db.dart';
import 'package:fittodo/ui/activity_page.dart';
import 'package:fittodo/ui/icons.dart';
import 'package:fittodo/ui/lists_page.dart';
import 'package:fittodo/ui/search_page.dart';
import 'package:fittodo/ui/task_page.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart' show Value;
import 'ui_helpers.dart';

void main() {
  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? hold,
  }) async {
    if (hold != null) await tester.sendKeyDownEvent(hold);
    await tester.sendKeyEvent(key);
    if (hold != null) await tester.sendKeyUpEvent(hold);
    await tester.pumpAndSettle();
  }

  Future<void> ctrl(WidgetTester tester, LogicalKeyboardKey key) =>
      press(tester, key, hold: LogicalKeyboardKey.controlLeft);

  Future<void> look(WidgetTester tester, String text) async {
    await ctrl(tester, LogicalKeyboardKey.keyK);
    await tester.enterText(find.byType(TextField).last, text);
    await tester.pumpAndSettle();
  }

  Future<void> data() => store.write([
    const TasksCompanion(id: Value('t'), title: Value('Steuer abgeben')),
    const TaskListsCompanion(id: Value('l'), name: Value('Büro')),
    const ActivitiesCompanion(id: Value('a'), name: Value('Laufen')),
    const ActivityMetricsCompanion(
      id: Value('a:distance'),
      activityId: Value('a'),
      metricId: Value('distance'),
    ),
  ]);

  appTest('the palette finds tasks, activities and actions', (tester) async {
    await data();
    await tester.pumpAndSettle();
    await look(tester, 'abg');
    expect(find.text('Strg+K'), findsNothing);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(TaskPage), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);

    // From anywhere, the second result by arrow.
    await look(tester, 'laufen');
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(ActivityPage), findsOneWidget);

    await look(tester, 'liste');
    await tester.tap(find.text('Neue Liste …'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Garten');
    await press(tester, LogicalKeyboardKey.enter);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final lists = await store.db.select(store.db.taskLists).get();
    expect(lists.map((l) => l.name), contains('Garten'));
  });

  appTest('the palette opens menus and creates tasks', (tester) async {
    await data();
    await tester.pumpAndSettle();
    await look(tester, 'steuer');
    await press(
      tester,
      LogicalKeyboardKey.enter,
      hold: LogicalKeyboardKey.shiftLeft,
    );
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Duplizieren'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(BottomSheet), findsNothing);

    await look(tester, 'Blumen gießen #Büro p1');
    // Nothing else fits.
    await press(tester, LogicalKeyboardKey.enter);
    final task = (await store.db.select(store.db.tasks).get()).last;
    expect((task.title, task.priority), ('Blumen gießen', 3));
    expect(await store.db.select(store.db.listEntries).get(), hasLength(1));

    // A second time closes it.
    await ctrl(tester, LogicalKeyboardKey.keyK);
    expect(find.byType(Dialog), findsOneWidget);
    await ctrl(tester, LogicalKeyboardKey.keyK);
    expect(find.byType(Dialog), findsNothing);
  });

  appTest('shortcuts reach the areas, search and input', (tester) async {
    await ctrl(tester, LogicalKeyboardKey.digit2);
    expect(find.text('Meine Listen'), findsOneWidget);
    await ctrl(tester, LogicalKeyboardKey.keyF);
    expect(find.byType(SearchPage), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(SearchPage), findsNothing);
    await ctrl(tester, LogicalKeyboardKey.keyF);
    await ctrl(tester, LogicalKeyboardKey.keyN);
    expect(find.byType(SearchPage), findsNothing);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).last)
          .focusNode
          .hasFocus,
      isTrue,
    );
  });

  appTest('a right click does what a long press does', (tester) async {
    await data();
    await tester.pumpAndSettle();
    Future<void> click(Finder at) async {
      await tester.tap(at, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
    }

    await ctrl(tester, LogicalKeyboardKey.digit2);
    await click(find.text('Büro'));
    expect(find.text('Unterliste anlegen …'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    // The icon inside has a menu of its own.
    await click(
      find.descendant(
        of: find.byType(ListsPage),
        matching: find.byType(IconBadge),
      ),
    );
    expect(find.text('Symbol und Farbe'), findsOneWidget);
    expect(find.text('Unterliste anlegen …'), findsNothing);
    await press(tester, LogicalKeyboardKey.escape);

    await tester.tap(find.text('Alle offenen'));
    await tester.pumpAndSettle();
    await click(find.text('Steuer abgeben'));
    expect(find.text('Duplizieren'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);

    await look(tester, 'laufen tracken');
    await press(tester, LogicalKeyboardKey.enter);
    await tester.tap(find.text('+10'));
    await tester.pumpAndSettle();
    await click(find.text('+1'));
    expect(find.text('9 km'), findsOneWidget);
  });
}
