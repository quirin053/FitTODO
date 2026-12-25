import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/ui/quick_add.dart';
import 'package:fittodo/ui/task_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<void> openList(WidgetTester tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('buy'), name: Value('Einkauf')),
      const PlacesCompanion(id: Value('shop'), name: Value('Lidl-Markt')),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einkauf'));
    await tester.pumpAndSettle();
  }

  Future<void> addTemplates(WidgetTester tester) async {
    await store.write([
      const TasksCompanion(
        id: Value('lidl'),
        label: Value('Lidl'),
        isTemplate: Value(true),
        priority: Value(3),
      ),
      const PlaceTriggersCompanion(
        id: Value('p'),
        templateId: Value('lidl'),
        placeId: Value('shop'),
        passOn: Value(true),
      ),
      TaskActions.entry('lidl', 'buy', sort: 1),
      const TasksCompanion(
        id: Value('week'),
        label: Value('Woche'),
        title: Value('Wocheneinkauf'),
        isTemplate: Value(true),
      ),
      TaskActions.entry('week', 'buy', sort: 2),
      const TasksCompanion(
        id: Value('call'),
        title: Value('Anruf'),
        isTemplate: Value(true),
      ),
    ]);
    await tester.pumpAndSettle();
  }

  Future<List<Task>> tasks() async => [
    for (final t in await store.db.select(store.db.tasks).get())
      if (!t.isTemplate && !t.deleted) t,
  ];

  appTest('the buttons of a list fill in new tasks', (tester) async {
    await openList(tester);
    expect(find.byType(ChoiceChip), findsNothing);
    await addTemplates(tester);
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    expect(find.text('Anruf'), findsNothing, reason: 'it is in no list');

    await tester.tap(find.widgetWithText(ChoiceChip, 'Lidl'));
    await tester.pumpAndSettle();
    expect(find.text('Titel für „Lidl“'), findsOneWidget);
    expect(find.text('Priorität Hoch · Lidl-Markt betreten'), findsOneWidget);
    await quickAdd(tester, 'Milch');
    // It stays for the next one.
    await quickAdd(tester, 'Eier p3');
    expect(
      {for (final t in await tasks()) (t.title, t.priority)},
      {('Milch', 3), ('Eier', 1)},
    );
    final places = await store.db.select(store.db.placeTriggers).get();
    expect(places.where((p) => !p.passOn), hasLength(2));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Lidl'));
    await tester.pumpAndSettle();
    expect(find.text('Task hinzufügen'), findsOneWidget);
  });

  appTest('a title of the template is offered once', (tester) async {
    await openList(tester);
    await addTemplates(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Woche'));
    await tester.pumpAndSettle();
    final field = find.byType(TextField).last;
    expect(tester.widget<TextField>(field).controller!.text, 'Wocheneinkauf');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await tasks()).single.title, 'Wocheneinkauf');
    expect(find.text('Task hinzufügen'), findsOneWidget);
  });

  appTest('templates without a list are offered elsewhere', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('buy'), name: Value('Einkauf')),
    ]);
    await addTemplates(tester);
    expect(find.widgetWithText(ChoiceChip, 'Anruf'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsOneWidget);
    // A long press on the plus shows all of them.
    await tester.longPress(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Lidl'));
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    await quickAdd(tester, 'Milch');
    expect((await tasks()).single.priority, 3);

    await tester.pumpAndSettle(const Duration(seconds: 5)); // hint is gone

    // A long press on a button opens the menu of the template.
    await tester.longPress(find.widgetWithText(ChoiceChip, 'Anruf'));
    await tester.pumpAndSettle();
    expect(find.text('Jetzt auslösen'), findsOneWidget);
  });

  appTest('the undo bar leaves the input line free', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('buy'), name: Value('Einkauf')),
    ]);
    await addTemplates(tester);
    for (final keyboard in [0.0, 300.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      await quickAdd(tester, 'Milch /Lidl');
      final note = tester.getRect(
        find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first,
      );
      final bar = tester.getRect(find.byType(QuickAddBar));
      expect(note.bottom, lessThanOrEqualTo(bar.top), reason: '$keyboard');
      expect(note.top, greaterThan(0));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Anruf'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Anruf'));
      await tester.pumpAndSettle();
    }
    // The same goes for what is done in the list above.
    await tester.pumpAndSettle(const Duration(seconds: 5));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TaskCheck).first);
    await tester.pumpAndSettle();
    expect(find.text('Erledigt'), findsOneWidget);
    expect(
      tester.getRect(find.text('Rückgängig')).bottom,
      lessThan(tester.getRect(find.byType(QuickAddBar)).top),
    );
  });

  appTest('a new template for a list gets a place', (tester) async {
    await openList(tester);
    await tester.tap(find.byTooltip('Ansicht anpassen'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Vorlagen dieser Liste …'));
    await tester.tap(find.text('Vorlagen dieser Liste …'));
    await tester.pumpAndSettle();
    expect(find.text('Vorlagen: Einkauf'), findsOneWidget);
    await tester.tap(find.byTooltip('Neue Vorlage'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Baumarkt');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Titel, leer = jedes Mal eingeben'), findsOneWidget);
    await tester.ensureVisible(find.text('Ort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ort'));
    await tester.pumpAndSettle();
    expect(find.text('Am Ort erinnern'), findsOneWidget);
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(InputChip, 'Lidl-Markt betreten'),
      findsOneWidget,
    );
    final place = await store.db.select(store.db.placeTriggers).getSingle();
    expect(place.passOn, isTrue);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Baumarkt'), findsOneWidget);
    // Started by hand it asks for the title.
    await tester.tap(find.byTooltip('Jetzt auslösen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Schrauben !morgen');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final task = (await tasks()).single;
    expect((task.title, task.due != null), ('Schrauben', true));
  });
}
