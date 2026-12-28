import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/ui/icons.dart';
import 'package:fittodo/ui/task_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  appTest('swipe completes a task, undo brings it back', (tester) async {
    await store.write([
      const SettingsCompanion(id: Value('swipeRight'), value: Value('done')),
    ]);
    await quickAdd(tester, 'Einkaufen');
    expect(find.text('Einkaufen'), findsOneWidget);
    await tester.drag(find.text('Einkaufen'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsNothing);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsOneWidget);
  });

  appTest('the description keeps what is typed after a pause', (tester) async {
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
  });

  appTest('subtasks are hidden until asked for', (tester) async {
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
    await tester.tap(find.text('Ohne Liste'));
    await tester.pumpAndSettle();
    expect(find.text('Teil'), findsNothing);
    await tester.tap(find.byTooltip('Subtasks einblenden'));
    await tester.pumpAndSettle();
    expect(find.text('Teil'), findsOneWidget);
  });

  appTest('short syntax is shown, can be turned off, and repeats', (
    tester,
  ) async {
    final field = find.byType(TextField).last;
    await tester.enterText(field, 'Wischen *täglich p1');
    await tester.pump();
    expect(find.text('Priorität hoch'), findsOneWidget);
    await tester.tap(find.byTooltip('Als Text behalten').last);
    await tester.pump();
    expect(find.text('Priorität hoch'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Wischen p1'), findsOneWidget, reason: 'first instance');
    final tasks = await store.db.select(store.db.tasks).get();
    expect(tasks.where((t) => t.isTemplate).single.rrule, 'FREQ=DAILY');
    expect(tasks.where((t) => !t.isTemplate).single.priority, 0);
  });

  appTest('a time target opens the timer with the remaining time', (
    tester,
  ) async {
    await quickAdd(tester, 'Laufen gehen');
    final task = await store.db.select(store.db.tasks).getSingle();
    const run = Value('run');
    await store.write([
      const ActivitiesCompanion(id: run, name: Value('Laufen')),
      const ActivityMetricsCompanion(
        id: Value('run:time'),
        activityId: run,
        metricId: Value('time'),
      ),
      TaskActions.target(task.id, 'run', 'time', 1800),
      TasksCompanion(id: Value(task.id), autoComplete: const Value(true)),
      EntriesCompanion(
        id: const Value('e'),
        activityId: run,
        taskId: Value(task.id),
      ),
      const EntryValuesCompanion(
        id: Value('e:time:0'),
        entryId: Value('e'),
        metricId: Value('time'),
        value: Value(600),
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Laufen 10/30 min'), findsOneWidget);
    await tester.tap(find.byTooltip('Tracken'));
    await tester.pumpAndSettle();
    expect(find.text('20:00'), findsOneWidget);

    // Tracking the rest closes the task.
    await store.write([
      const EntryValuesCompanion(id: Value('e:time:0'), value: Value(1800)),
    ]);
    await tester.pumpAndSettle();
    expect(
      (await store.db.select(store.db.tasks).getSingle()).status,
      Status.done,
    );
  });

  appTest('templates with relative dates can be opened and changed', (
    tester,
  ) async {
    await quickAdd(tester, 'Bericht *täglich @morgen !3t p1');
    await tester.pumpAndSettle(const Duration(seconds: 5)); // hint is gone
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vorlagen'));
    await tester.pumpAndSettle();
    expect(find.text('Jeden Tag'), findsOneWidget);
    expect(find.text('1 Tag später'), findsOneWidget);
    await tester.tap(find.text('Bericht'));
    await tester.pumpAndSettle();
    expect(find.text('Nächstes Mal: Morgen'), findsOneWidget);
    expect(find.text('Fällig: 3 Tage später'), findsOneWidget);
    await tester.ensureVisible(find.text('Jeden Tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jeden Tag'));
    await tester.pumpAndSettle();
    for (final unit in ['Jahr', 'Monat', 'Woche']) {
      await tester.tap(find.text(unit));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Öfter'));
    await tester.ensureVisible(find.text('Stapeln'));
    await tester.tap(find.text('Stapeln'));
    await tester.ensureVisible(find.text('Übernehmen'));
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    final t = (await store.db.select(store.db.tasks).get()).firstWhere(
      (t) => t.isTemplate,
    );
    expect(t.rrule, startsWith('FREQ=WEEKLY;INTERVAL=2;BYDAY='));
    expect(t.backlog, Backlog.stack);
  });

  appTest('a reminder is added and removed', (tester) async {
    await quickAdd(tester, 'Kochen @morgen 18:00 !fr');
    expect(
      (await store.db.select(store.db.reminders).getSingle()).anchor,
      Anchor.plannedStart,
      reason: 'a time of day reminds by itself',
    );
    await tester.tap(find.text('Heute').last);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alle offenen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kochen'));
    await tester.pumpAndSettle();
    expect(find.text('Geplant ab: Zur Zeit'), findsOneWidget);
    await tester.ensureVisible(find.text('Erinnern'));
    await tester.tap(find.text('Erinnern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 Tag vorher').last);
    await tester.pumpAndSettle();
    final all = await store.db.select(store.db.reminders).get();
    expect((all.last.anchor, all.last.minutes), (Anchor.due, 1440));
    expect(find.text('Fällig: 1 Tag vorher'), findsOneWidget);
  });

  appTest('earning, buying and redeeming', (tester) async {
    Future<void> create(String kind, String name) async {
      await tester.tap(find.byTooltip('Neu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(kind).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Belohnung'));
    await tester.pumpAndSettle();
    await create('Währung', 'Münzen');
    await create('Skill', 'Fitness');
    expect(find.text('Fitness · Level 1'), findsOneWidget);
    await tester.tap(find.byTooltip('Neu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reward').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Kino');
    await tester.enterText(find.widgetWithText(TextField, 'Grundpreis'), '20');
    await tester.pumpAndSettle();
    expect(find.text('Nächste Preise: 20, 22, 24, 27, 29'), findsOneWidget);
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Kino'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Nicht genug Münzen'), findsOneWidget);

    await tester.tap(find.text('Heute').last);
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Laufen');
    await tester.tap(find.text('Laufen').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fitness'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fitness'));
    await tester.tap(find.text('Münzen').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '30');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('30 Münzen'), findsOneWidget);
    Navigator.of(tester.element(find.text('30 Münzen'))).pop();
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(NavigationBar)))
        .clearSnackBars();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TaskCheck));
    await tester.pumpAndSettle();
    expect(find.textContaining('+10 XP · +30 Münzen'), findsOneWidget);

    await tester.tap(find.text('Belohnung'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Kino'), const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einlösen'));
    await tester.pumpAndSettle();
    expect(find.text('Inventar'), findsNothing);
    expect(find.text('22'), findsOneWidget, reason: 'the next one costs more');
  });

  appTest('experience can be corrected in the settings', (tester) async {
    await tester.tap(find.text('Mehr'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Erweitert'), 200);
    await tester.ensureVisible(find.text('Erweitert'));
    await tester.pumpAndSettle();
    expect(find.text('XP anpassen'), findsNothing);
    await tester.tap(find.text('Erweitert'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('XP anpassen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('XP anpassen'));
    await tester.pumpAndSettle();
    for (final (input, balance) in [('120', '120 XP'), ('+30', '150 XP')]) {
      await tester.tap(find.text('Allgemein'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), input);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(balance), findsOneWidget);
    }
    expect(find.text('Level 2 · ohne Skill'), findsOneWidget);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(find.text('120 XP'), findsOneWidget);
  });

  appTest('settings are stored', (tester) async {
    await tester.tap(find.text('Mehr'));
    await tester.pumpAndSettle();
    expect(find.text('Ordner wählen …'), findsOneWidget);
    const title = 'Bei Uhrzeit erinnern';
    await tester.scrollUntilVisible(find.text(title), 200);
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    final all = await store.db.select(store.db.settings).get();
    expect({for (final s in all) s.id: s.value}['autoRemind'], '0');
  });

  appTest('stacking together with foreign entries shows a warning', (
    tester,
  ) async {
    await store.write([
      const TasksCompanion(
        id: Value('t'),
        title: Value('Laufen gehen'),
        plannedStart: Value('2020-01-01'),
        countExternal: Value(true),
      ),
    ]);
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Laufen gehen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wiederholen …'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Achtung'), findsNothing);
    await tester.ensureVisible(find.text('Stapeln'));
    await tester.tap(find.text('Stapeln'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Achtung'), findsOneWidget);
  });

  appTest('a long press on an icon changes it', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Haushalt')),
    ]);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(IconBadge));
    await tester.pumpAndSettle();
    Future<TaskList> list() => store.db.select(store.db.taskLists).getSingle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is CircleAvatar && w.backgroundColor == Color(appColors[5]),
      ),
    );
    await tester.pumpAndSettle();
    expect((await list()).color, appColors[5], reason: 'without an icon');
    expect((await list()).icon, 'list');
    await tester.tap(find.byIcon(appIcons['home']!).last);
    await tester.pumpAndSettle();
    expect((await list()).icon, 'home');
    expect((await list()).color, appColors[5]);
  });

  appTest('the arrow puts new tasks on top or below', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Einkauf')),
    ]);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einkauf'));
    await tester.pumpAndSettle();
    List<String> shown() => [
      for (final t in tester.widgetList<TaskTile>(find.byType(TaskTile)))
        t.task.title,
    ];
    await quickAdd(tester, 'Brot');
    await quickAdd(tester, 'Milch');
    expect(shown(), ['Brot', 'Milch']);
    await tester.tap(find.byIcon(Icons.arrow_downward));
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Eier');
    expect(shown(), ['Eier', 'Brot', 'Milch']);
    await tester.enterText(find.byType(TextField).last, 'Tee\nReis');
    await tester.pumpAndSettle();
    expect(shown(), ['Tee', 'Reis', 'Eier', 'Brot', 'Milch']);
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Salz');
    expect(shown().last, 'Salz');
  });

  appTest('experience can be typed, also above 100', (tester) async {
    await quickAdd(tester, 'Umzug');
    await tester.longPress(find.text('Umzug'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wb_sunny_outlined), findsNothing);
    Navigator.pop(tester.element(find.text('Planen …')));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Umzug'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);
    await tester.tap(find.text('Umzug'));
    await tester.pumpAndSettle();
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    await tester.scrollUntilVisible(
      find.text('10 XP'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(top('Belohnung'), greaterThan(top('Subtasks')));
    expect(top('Belohnung'), greaterThan(top('Erfasst')));
    await tester.tap(find.text('10 XP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '250');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('250 XP'), findsOneWidget);
    expect((await store.db.select(store.db.tasks).getSingle()).xp, 250);
  });

  appTest('an activity with an own metric can be created and tracked', (
    tester,
  ) async {
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Neue Activity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Lesen');
    await tester.tap(find.text('Eigene …'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Name').last,
      'Seiten',
    );
    await tester.enterText(find.byType(TextField).last, 'S.');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anlegen').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+10'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('+1'));
    await tester.pumpAndSettle();
    expect(find.text('9 S.'), findsOneWidget, reason: 'long press subtracts');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final value = await store.db.select(store.db.entryValues).getSingle();
    expect(value.value, 9);
  });

  appTest('wide windows use the side navigation, dark mode works', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 760);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    for (final tab in ['Listen', 'Activities', 'Mehr', 'Heute']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
    }
    expect(
      Theme.of(tester.element(find.byType(NavigationRail))).brightness,
      Brightness.dark,
    );
  });
}
