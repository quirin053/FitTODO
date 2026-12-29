import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text).last).dy;

  /// The visible ones of [names] from top to bottom.
  List<String> order(WidgetTester tester, List<String> names) => [
    for (final n in names)
      if (find.text(n).evaluate().isNotEmpty) n,
  ]..sort((a, b) => top(tester, a).compareTo(top(tester, b)));

  appTest('lists, their sublists and views can be sorted', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    await store.write([
      for (final (i, (id, parent)) in const [
        ('A', null),
        ('A1', 'A'),
        ('A2', 'A'),
        ('A2x', 'A2'),
        ('A3', 'A'),
        ('B', null),
        ('B1', 'B'),
        ('C', null),
      ].indexed)
        TaskListsCompanion(
          id: Value(id),
          name: Value(id),
          parentId: Value(parent),
          sort: Value(i.toDouble()),
        ),
      const FoldersCompanion(id: Value('f'), name: Value('Ordner')),
      for (final (i, name) in ['Eins', 'Zwei'].indexed)
        ViewsCompanion(
          id: Value(name),
          name: Value(name),
          sort: Value(i.toDouble()),
        ),
    ]);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    const all = ['A', 'A1', 'A2', 'A2x', 'A3', 'B', 'B1', 'C'];
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
    expect(order(tester, all), all);
    final db = store.db;
    Future<TaskList> list(String id) =>
        (db.select(db.taskLists)..where((l) => l.id.equals(id))).getSingle();

    await tester.tap(find.byTooltip('Sortieren'));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    await drag(tester, 'C', 'A', above: true);
    expect(order(tester, all), ['C', 'A', 'A1', 'A2', 'A2x', 'A3', 'B', 'B1']);

    await drag(tester, 'A3', 'A1', above: true);
    expect(order(tester, all), ['C', 'A', 'A3', 'A1', 'A2', 'A2x', 'B', 'B1']);
    expect((await list('A3')).parentId, 'A');

    await drag(tester, 'A3', 'B1');
    expect(order(tester, all), [
      'C',
      'A',
      'A1',
      'A2',
      'A2x',
      'A3',
      'B',
      'B1',
    ], reason: 'a sublist stays in its list');

    await drag(tester, 'A', 'B');
    expect(order(tester, all), [
      'C',
      'B',
      'B1',
      'A',
      'A1',
      'A2',
      'A2x',
      'A3',
    ], reason: 'everything below comes along');

    final sort = (await list('A')).sort;
    await drag(tester, 'A', 'A2');
    expect((await list('A')).sort, sort, reason: 'still the last one');

    await drag(tester, 'A', 'Ordner');
    expect((await list('A')).folderId, 'f');
    expect((await list('A1')).folderId, null);
    expect(order(tester, all), ['A', 'A1', 'A2', 'A2x', 'A3', 'C', 'B', 'B1']);
    await drag(tester, 'A', 'Ohne Ordner');
    expect((await list('A')).folderId, null);

    await drag(tester, 'Zwei', 'Eins', above: true);
    await tester.tap(find.byTooltip('Fertig'));
    await tester.pumpAndSettle();
    expect(order(tester, ['Eins', 'Zwei']), ['Zwei', 'Eins']);
    expect(order(tester, all), ['A', 'A1', 'A2', 'A2x', 'A3', 'C', 'B', 'B1']);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
    expect(tester.takeException(), null);
  });

  appTest('activities and routines can be sorted', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    const activities = ['Laufen', 'Rad', 'Yoga'], routines = ['Früh', 'Abend'];
    await store.write([
      for (final (i, name) in activities.indexed)
        ActivitiesCompanion(
          id: Value(name),
          name: Value(name),
          sort: Value(i.toDouble()),
        ),
      const ActivitiesCompanion(
        id: Value('alt'),
        name: Value('Alt'),
        archived: Value(true),
      ),
      for (final (i, name) in routines.indexed)
        RoutinesCompanion(
          id: Value(name),
          name: Value(name),
          sort: Value(i.toDouble()),
        ),
      const FoldersCompanion(
        id: Value('f'),
        kind: Value(FolderKind.activities),
        name: Value('Sport'),
      ),
    ]);
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    expect(order(tester, activities), activities);
    expect(find.text('Archiviert (1)'), findsOneWidget);

    await tester.tap(find.byTooltip('Sortieren'));
    await tester.pumpAndSettle();
    expect(find.text('Archiviert (1)'), findsNothing);
    await drag(tester, 'Yoga', 'Laufen', above: true);
    expect(order(tester, activities), ['Yoga', 'Laufen', 'Rad']);
    await drag(tester, 'Rad', 'Sport');
    final db = store.db;
    final rad = await (db.select(
      db.activities,
    )..where((a) => a.id.equals('Rad'))).getSingle();
    expect(rad.folderId, 'f');
    await drag(tester, 'Abend', 'Früh', above: true);
    await tester.tap(find.byTooltip('Fertig'));
    await tester.pumpAndSettle();
    expect(order(tester, activities), ['Rad', 'Yoga', 'Laufen']);
    expect(order(tester, routines), ['Abend', 'Früh']);
    expect(find.text('Archiviert (1)'), findsOneWidget);
    expect(tester.takeException(), null);
  });
}
