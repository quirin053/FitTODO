import 'package:drift/drift.dart' show Value;
import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/packs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart' hide Value;
import 'ui_helpers.dart';

void main() {
  test('effort in minutes', () {
    expect(effortLabel(0, 1800), '0 / 30 min');
    expect(effortLabel(720, 1800), '12 / 30 min');
    expect(effortLabel(20, 1800), '< 1 / 30 min');
    expect(effortLabel(5400, null), '1 h 30 min');
    expect(effortLabel(20, null), '< 1 min');
  });

  test('time on a task counts with and without an activity', () async {
    final h = await Harness.create();
    final id = await h.add('Lernen');
    await h.store.write([
      for (final (entry, activity) in [('a', null), ('b', 'maths')]) ...[
        EntriesCompanion(
          id: Value(entry),
          taskId: Value(id),
          activityId: Value(activity),
        ),
        for (final (metric, value) in [('time', 300.0), ('reps', 7.0)])
          EntryValuesCompanion(
            id: Value('$entry:$metric:0'),
            entryId: Value(entry),
            metricId: Value(metric),
            value: Value(value),
          ),
      ],
    ]);
    await h.settled();
    expect(h.tree.spent, {id: 600});
    await h.store.write([
      const EntriesCompanion(id: Value('a'), deleted: Value(true)),
    ]);
    await h.settled();
    expect(h.tree.spent, {id: 300});
  });

  test('a pack takes folders along, one per kind', () async {
    final h = await Harness.create();
    await h.store.write([
      for (final kind in [FolderKind.lists, FolderKind.activities])
        FoldersCompanion(
          id: Value(kind.name),
          kind: Value(kind),
          name: const Value('Schule'),
          collapsed: const Value(true),
        ),
      const TaskListsCompanion(
        id: Value('list'),
        name: Value('Klausuren'),
        folderId: Value('lists'),
      ),
      const ActivitiesCompanion(
        id: Value('learn'),
        name: Value('Lernen'),
        folderId: Value('activities'),
      ),
      const ActivitiesCompanion(
        id: Value('lost'),
        name: Value('Lesen'),
        folderId: Value('gone'),
      ),
    ]);
    await h.settled();
    final actions = h.container.read(packActions);
    final all = await actions.present(mainProfile);
    expect(all.withNeeds({'list'}), {'list', 'lists'});
    final pack = Pack.decode(all.only({'list', 'learn', 'lost'}).encode());

    final other = await Harness.create();
    await other.container.read(packActions).import(pack, mainProfile);
    await other.settled();
    final db = other.store.db;
    final folders = {
      for (final f in await db.select(db.folders).get()) f.id: f,
    };
    expect(folders, hasLength(2));
    expect(folders.values.every((f) => !f.collapsed), isTrue);
    final list = await db.select(db.taskLists).getSingle();
    expect(folders[list.folderId]!.kind, FolderKind.lists);
    final activities = {
      for (final a in await db.select(db.activities).get()) a.name: a.folderId,
    };
    expect(folders[activities['Lernen']]!.kind, FolderKind.activities);
    expect(activities['Lesen'], isNull);
  });

  test('a list leaves its folder with the profile, not when deleted', () async {
    final h = await Harness.create();
    await h.store.write([
      const FoldersCompanion(id: Value('f'), name: Value('Schule')),
      const TaskListsCompanion(id: Value('top'), folderId: Value('f')),
      const TaskListsCompanion(id: Value('sub'), parentId: Value('top')),
    ]);
    await h.settled();
    Future<TaskList> sub() async {
      await h.settled();
      return h.tree.lists.firstWhere((l) => l.id == 'sub');
    }

    await h.tasks.deleteList(h.tree.lists.firstWhere((l) => l.id == 'top'));
    expect(((await sub()).parentId, (await sub()).folderId), (null, 'f'));
    await h.tasks.listToProfile(await sub(), 'work');
    expect((await sub()).folderId, isNull);
  });

  test('put into today by hand it stays there on later days', () async {
    final h = await Harness.create(today: '2026-12-25');
    final id = await h.add('Putzen');
    expect(h.tree.isToday(h.task(id)), isFalse);
    await h.tasks.update(
      h.task(id),
      const TasksCompanion(inToday: Value(true), start: Value('2027-02-01')),
    );
    for (final day in ['2026-12-25', '2026-12-26', '2027-01-20']) {
      await h.goTo(day);
      expect(h.tree.isToday(h.task(id)), isTrue, reason: day);
    }
    await h.tasks.close(h.task(id));
    await h.settled();
    expect(h.tree.isToday(h.task(id)), isFalse);
  });

  appTest('swiping puts into today and out again, dates stay', (tester) async {
    await quickAdd(tester, 'Umzug');
    final db = store.db;
    final parent = (await db.select(db.tasks).getSingle()).id;
    await store.write([
      TasksCompanion(
        id: const Value('sub'),
        title: const Value('Putzen'),
        parentId: Value(parent),
        start: const Value('2999-01-01'),
        plannedStart: const Value('2999-01-02T08:30'),
      ),
    ]);
    await tester.pumpAndSettle();
    Future<Task> task() =>
        (db.select(db.tasks)..where((t) => t.id.equals('sub'))).getSingle();
    expect(find.text('Putzen'), findsNothing);

    await tester.tap(find.text('Umzug'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Putzen'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Putzen'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Zu heute hinzugefügt'), findsOneWidget);
    final t = await task();
    expect(
      (t.inToday, t.start, t.plannedStart),
      (true, '2999-01-01', '2999-01-02T08:30'),
    );
    Navigator.of(tester.element(find.text('Putzen'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Putzen'), findsOneWidget, reason: 'a subtask as well');

    await tester.drag(find.text('Putzen'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Aus heute entfernt'), findsOneWidget);
    expect(find.text('Putzen'), findsNothing);
  });

  appTest('moving to tomorrow takes out of today', (tester) async {
    await quickAdd(tester, 'Putzen');
    final db = store.db;
    final id = (await db.select(db.tasks).getSingle()).id;
    await store.write([
      TasksCompanion(id: Value(id), inToday: const Value(true)),
    ]);
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Putzen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Auf morgen verschieben'));
    await tester.pumpAndSettle();
    expect(find.text('Putzen'), findsNothing);
    expect((await db.select(db.tasks).getSingle()).inToday, isFalse);
  });

  appTest('an expected duration offers the clock', (tester) async {
    await quickAdd(tester, 'Einfach');
    expect(find.byTooltip('Tracken'), findsNothing);
    await quickAdd(tester, 'Aufsatz ~30');
    expect(find.text('0 / 30 min'), findsOneWidget);
    await tester.tap(find.byTooltip('Tracken'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('5 / 30 min'), findsOneWidget);
    final db = store.db;
    final task = (await db.select(db.tasks).get()).last;
    await store.write([
      TasksCompanion(id: Value(task.id), estimate: const Value(null)),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('5 min'), findsOneWidget);
    expect(find.byTooltip('Tracken'), findsOneWidget);
  });

  appTest('lists go into a folder, which folds and can go', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('a'), name: Value('Mathe')),
      const TaskListsCompanion(
        id: Value('b'),
        name: Value('Klausuren'),
        parentId: Value('a'),
      ),
      const TaskListsCompanion(id: Value('c'), name: Value('Einkauf')),
    ]);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Einkauf'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Einkauf'), findsOneWidget, reason: 'no swiping here');

    await tester.tap(find.byTooltip('Neuer Ordner'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Schule');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(CheckboxListTile, 'Klausuren'), findsNothing);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Mathe'));
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Mathe')).dx,
      greaterThan(tester.getTopLeft(find.text('Einkauf')).dx),
    );
    await tester.tap(find.text('Schule'));
    await tester.pumpAndSettle();
    expect(find.text('Mathe'), findsNothing);
    expect(find.text('Klausuren'), findsNothing);
    expect(find.text('Einkauf'), findsOneWidget);

    await tester.longPress(find.text('Einkauf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ordner …'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schule').last);
    await tester.pumpAndSettle();
    expect(find.text('Einkauf'), findsNothing);

    await tester.longPress(find.text('Schule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    for (final name in ['Mathe', 'Klausuren', 'Einkauf']) {
      expect(find.text(name), findsOneWidget);
    }
  });

  appTest('activities, rewards and skills have folders', (tester) async {
    await store.write([
      const FoldersCompanion(
        id: Value('f1'),
        kind: Value(FolderKind.activities),
        name: Value('Sport'),
      ),
      const ActivitiesCompanion(
        id: Value('run'),
        name: Value('Laufen'),
        folderId: Value('f1'),
      ),
      const RewardsCompanion(id: Value('r'), name: Value('Kino')),
      const AccountsCompanion(
        id: Value('s'),
        name: Value('Wissen'),
        kind: Value(AccountKind.skill),
      ),
    ]);
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    expect(find.text('Laufen'), findsOneWidget);
    await tester.tap(find.text('Sport'));
    await tester.pumpAndSettle();
    expect(find.text('Laufen'), findsNothing);

    await tester.tap(find.text('Belohnung'));
    await tester.pumpAndSettle();
    for (final (item, folder) in [
      ('Kino', 'Freizeit'),
      ('Wissen · Level 1', 'Schule'),
    ]) {
      await tester.longPress(find.text(item));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ordner …'));
      await tester.tap(find.text('Ordner …'));
      await tester.pumpAndSettle();
      expect(find.text('Sport'), findsNothing);
      await tester.tap(find.text('Neuer Ordner …'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, folder);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(item), findsOneWidget);
      await tester.tap(find.text(folder));
      await tester.pumpAndSettle();
      expect(find.text(item), findsNothing);
    }
  });
}
