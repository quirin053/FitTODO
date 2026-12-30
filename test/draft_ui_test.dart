import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/trash.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<List<Task>> tasks({bool deleted = false}) async => [
    for (final t in await store.db.select(store.db.tasks).get())
      if (t.deleted == deleted) t,
  ];

  Future<void> open(WidgetTester tester, [String text = '']) async {
    await tester.enterText(find.byType(TextField).last, text);
    await tester.tap(find.byTooltip('Mit allen Optionen anlegen'));
    await tester.pumpAndSettle();
  }

  appTest('a new task opens with what was typed', (tester) async {
    await open(tester, 'Steuer p1');
    expect(find.text('Neuer Task'), findsOneWidget);
    expect(find.text('Subtask hinzufügen'), findsOneWidget);
    // The title is changed and left at once.
    await tester.enterText(find.byType(TextField).first, 'Steuer 2026');
    await tester.tap(find.byTooltip('Fertig'));
    await tester.pumpAndSettle();
    final task = (await tasks()).single;
    expect((task.title, task.priority), ('Steuer 2026', 3));
    expect(task.plannedStart, isNotNull, reason: 'it was added in "Heute"');
    expect(find.text('Task hinzufügen'), findsOneWidget);
  });

  appTest('one without a title is gone again', (tester) async {
    await open(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(await tasks(), isEmpty);
    expect(await trashOf(store.db), isEmpty, reason: 'nothing was lost');
    expect(find.text('Rückgängig'), findsNothing);

    // Without a title, but with something else to bring back.
    await open(tester);
    await tester.tap(find.text('Hoch'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(await tasks(), isEmpty);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(find.text('Ohne Titel'), findsOneWidget);
    await store.write([
      TasksCompanion(
        id: Value((await tasks()).single.id),
        deleted: const Value(true),
      ),
    ]);
    await tester.pumpAndSettle();

    // A title typed there keeps it, even if it is not saved yet.
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'Müll');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect((await tasks()).single.title, 'Müll');
  });

  appTest('a task thrown away can come back', (tester) async {
    await open(tester, 'Keller');
    await tester.tap(find.text('Verwerfen'));
    await tester.pumpAndSettle();
    expect(await tasks(), isEmpty);
    expect((await trashOf(store.db)).single.name, 'Keller');
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect((await tasks()).single.title, 'Keller');
  });

  appTest('what would be an entry becomes a task here', (tester) async {
    await store.write([
      const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
      const ActivityMetricsCompanion(
        id: Value('run:distance'),
        activityId: Value('run'),
        metricId: Value('distance'),
      ),
    ]);
    await tester.pumpAndSettle();
    await open(tester, '= Laufen 5km');
    await tester.tap(find.byTooltip('Fertig'));
    await tester.pumpAndSettle();
    expect((await tasks()).single.title, 'Laufen');
    expect(await store.db.select(store.db.entries).get(), isEmpty);
    expect(await store.db.select(store.db.targets).get(), hasLength(1));
  });

  appTest('subtasks come before targets, the switches after both', (
    tester,
  ) async {
    await store.write([
      const TasksCompanion(id: Value('a'), title: Value('Umzug')),
      const TasksCompanion(
        id: Value('b'),
        title: Value('Kisten'),
        parentId: Value('a'),
      ),
    ]);
    await tester.pumpAndSettle();
    await open(tester, 'Umzug planen >Umzug');
    await tester.tap(find.byTooltip('Fertig'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alle offenen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Umzug').first);
    await tester.pumpAndSettle();
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Subtasks'), lessThan(top('Ziele')));
    expect(top('Ziele'), lessThan(top('Automatisch abschließen')));
    final before = (await tasks()).firstWhere((t) => t.id == 'a').autoComplete;
    await tester.tap(find.text('Automatisch abschließen'));
    await tester.pumpAndSettle();
    final after = (await tasks()).firstWhere((t) => t.id == 'a').autoComplete;
    expect(after, !before);
  });
}
