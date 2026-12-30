import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<Set<String>> skillsOf(String title) async {
    final db = store.db;
    final task = await (db.select(
      db.tasks,
    )..where((t) => t.title.equals(title))).getSingle();
    final yields = await (db.select(
      db.yields,
    )..where((y) => y.owner.equals(task.id))).get();
    return {for (final y in yields) y.account};
  }

  Future<void> choose(WidgetTester tester) async {
    await tester.tap(find.text('Vorgaben für neue Tasks …'));
    await tester.pumpAndSettle();
    expect(find.text('Gilt für neue Tasks in „Haushalt“'), findsOneWidget);
    expect(find.text('Wiederholen'), findsNothing);
    final skill = find.widgetWithText(FilterChip, 'Ordnung');
    await tester.scrollUntilVisible(
      skill,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(skill);
    await tester.pumpAndSettle();
    await tester.tap(skill);
    await tester.pumpAndSettle();
    Navigator.pop(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
  }

  appTest('new tasks of a list come with its skill', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Haushalt')),
      const AccountsCompanion(
        id: Value('s'),
        name: Value('Ordnung'),
        kind: Value(AccountKind.skill),
      ),
    ]);
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Vorher #Haushalt');
    expect(await skillsOf('Vorher'), isEmpty);

    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Haushalt'));
    await tester.pumpAndSettle();
    await choose(tester);

    await tester.tap(find.text('Haushalt'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Staubsaugen');
    await tester.pumpAndSettle();
    expect(find.text('10 XP · +Ordnung'), findsOneWidget);
    await quickAdd(tester, 'Staubsaugen');
    expect(await skillsOf('Staubsaugen'), {'s'});

    // The view leads to the same defaults.
    await tester.tap(find.byTooltip('Ansicht anpassen'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Vorgaben für neue Tasks …'));
    await choose(tester);
    await quickAdd(tester, 'Lüften');
    expect(await skillsOf('Lüften'), isEmpty, reason: 'switched off again');
    Navigator.pop(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
  });

  appTest('a list named from elsewhere brings its defaults', (tester) async {
    await store.write([
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Haushalt'),
        defaultsId: Value('d'),
      ),
      const TasksCompanion(id: Value('d'), isTemplate: Value(true)),
      const AccountsCompanion(
        id: Value('s'),
        name: Value('Ordnung'),
        kind: Value(AccountKind.skill),
      ),
      const YieldsCompanion(
        id: Value('d:s:'),
        owner: Value('d'),
        account: Value('s'),
      ),
    ]);
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Wischen #Haushalt');
    expect(await skillsOf('Wischen'), {'s'});
  });

  appTest('a sublist names whose defaults it uses', (tester) async {
    await store.write([
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Haushalt'),
        defaultsId: Value('d'),
      ),
      const TaskListsCompanion(
        id: Value('k'),
        name: Value('Küche'),
        parentId: Value('l'),
      ),
      const TasksCompanion(
        id: Value('d'),
        isTemplate: Value(true),
        xp: Value(5),
      ),
    ]);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Küche'));
    await tester.pumpAndSettle();
    expect(find.text('Vorgaben entfernen'), findsNothing);
    await tester.tap(find.text('Bisher die von „Haushalt“, danach eigene'));
    await tester.pumpAndSettle();
    expect(find.text('Gilt für neue Tasks in „Küche“'), findsOneWidget);
    Navigator.pop(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Küche'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dann gelten die von „Haushalt“'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Küche'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Spülen');
    await tester.pumpAndSettle();
    expect(find.text('5 XP'), findsOneWidget);
  });
}
