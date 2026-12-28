import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/main.dart';
import 'package:fittodo/ui/task_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<void> fill(WidgetTester tester) async {
    await store.write([
      for (final (i, id) in ['haus', 'garten'].indexed)
        TaskListsCompanion(
          id: Value(id),
          name: Value(id),
          sort: Value(i.toDouble()),
        ),
      for (final (i, t) in ['Umzug', 'Fest', 'Kisten', 'Rasen'].indexed)
        TasksCompanion(
          id: Value(t),
          title: Value(t),
          sort: Value(i.toDouble()),
          since: const Value(1),
        ),
      TaskActions.entry('Kisten', 'haus'),
      TaskActions.entry('Rasen', 'garten'),
    ]);
    await tester.pumpAndSettle();
  }

  Future<Map<String, Set<String>>> lists() async {
    final result = <String, Set<String>>{};
    for (final e in await store.db.select(store.db.listEntries).get()) {
      if (!e.deleted) (result[e.taskId] ??= {}).add(e.listId);
    }
    return result;
  }

  appTest('existing tasks become subtasks and stay in their list', (
    tester,
  ) async {
    await fill(tester);
    openTask(navigatorKey.currentContext!, 'Umzug');
    await tester.pumpAndSettle();
    final pick = find.byTooltip('Aus vorhandenen Tasks wählen');
    await tester.scrollUntilVisible(
      pick,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(pick);
    await tester.pumpAndSettle();
    expect(find.text('Umzug'), findsNothing);
    await tester.tap(find.text('haus'));
    await tester.tap(find.text('Fest'));
    await tester.pumpAndSettle();
    expect(find.text('2 ausgewählt'), findsOneWidget);
    await tester.tap(find.text('Hinzufügen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Als Subtasks ergänzt: 2'), findsOneWidget);
    expect((await lists())['Kisten'], {'haus'});

    openTask(navigatorKey.currentContext!, 'Kisten');
    await tester.pumpAndSettle();
    final chip = find.widgetWithText(FilterChip, 'In Listen zeigen');
    expect(tester.widget<FilterChip>(chip).selected, true);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(chip).selected, false);

    // A second parent next to the first one.
    await tester.tap(find.byTooltip('Aktionen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übergeordnete Tasks …'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Umzug').first,
          )
          .value,
      true,
    );
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Rasen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Rasen'), findsOneWidget);
    final kisten = await (store.db.select(
      store.db.tasks,
    )..where((t) => t.id.equals('Kisten'))).getSingle();
    expect(kisten.parentId, 'Umzug');
  });

  appTest('the menu of a list adds or moves tasks', (tester) async {
    await fill(tester);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    Future<void> open() async {
      await tester.longPress(find.text('garten'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tasks hinzufügen …'));
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.text('Rasen'), findsNothing, reason: 'already there');
    await tester.tap(find.text('Kisten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zusätzlich'));
    await tester.pumpAndSettle();
    expect((await lists())['Kisten'], {'haus', 'garten'});

    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    await open();
    await tester.tap(find.text('haus'));
    await tester.tap(find.text('Ohne Liste'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verschieben'));
    await tester.pumpAndSettle();
    expect(await lists(), {
      for (final t in ['Kisten', 'Rasen', 'Umzug', 'Fest']) t: {'garten'},
    });
  });

  appTest('goals get a reward', (tester) async {
    await store.write([
      const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
      const ActivityMetricsCompanion(
        id: Value('run:distance'),
        activityId: Value('run'),
        metricId: Value('distance'),
      ),
      const GoalsCompanion(
        id: Value('g'),
        activityId: Value('run'),
        metricId: Value('distance'),
        value: Value(5000),
      ),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laufen').first);
    await tester.pumpAndSettle();
    final reward = find.text('Belohnung');
    await tester.scrollUntilVisible(
      reward,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(reward);
    await tester.pumpAndSettle();
    await tester.tap(find.text('0 XP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '150');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final goal = await store.db.select(store.db.goals).getSingle();
    expect(goal.xp, 150);
    expect(goal.rewardFrom, isNotNull);
    expect(find.text('150 XP'), findsWidgets);
  });
}
