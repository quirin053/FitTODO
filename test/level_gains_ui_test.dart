import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/main.dart';
import 'package:fittodo/ui/task_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<void> seed(WidgetTester tester) async {
    await store.write([
      const AccountsCompanion(
        id: Value('coin'),
        name: Value('Münzen'),
        icon: Value('coin'),
      ),
      const AccountsCompanion(
        id: Value('fit'),
        name: Value('Fitness'),
        kind: Value(AccountKind.skill),
      ),
      const RewardsCompanion(id: Value('kino'), name: Value('Kinoabend')),
    ]);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Speichern'));
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
  }

  appTest('a level brings coins and says so', (tester) async {
    await seed(tester);
    await tester.tap(find.text('Belohnung'));
    await tester.pumpAndSettle();
    expect(find.text('Level Up'), findsNothing);
    await tester.tap(find.byTooltip('Neu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Level-Up-Belohnung'));
    await tester.pumpAndSettle();
    expect(
      find.text('Level 2: 10, Level 3: 11, Level 4: 12, Level 5: 13'),
      findsOneWidget,
    );
    await tester.enterText(find.widgetWithText(TextField, 'Aufschlag'), '5');
    await tester.enterText(find.widgetWithText(TextField, 'Alle … Level'), '2');
    await tester.pumpAndSettle();
    expect(
      find.text('Level 2: 10, Level 4: 16, Level 6: 22, Level 8: 28'),
      findsOneWidget,
    );
    await save(tester);
    expect(find.text('Level Up'), findsOneWidget);
    expect(
      find.text('Alle 2 Level ab 2 · als Nächstes Level 2'),
      findsOneWidget,
    );

    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Kochen +100xp');
    await tester.tap(find.byType(TaskCheck));
    await tester.pumpAndSettle();
    expect(find.text('Level 2 · +10 Münzen'), findsOneWidget);
    expect(find.text('Rückgängig'), findsOneWidget);
    expect((await store.db.select(store.db.bookings).get()), hasLength(2));

    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    final left = await store.db.select(store.db.bookings).get();
    expect(left.every((b) => b.deleted), true);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Level 2 · +10 Münzen'), findsNothing);
  });

  appTest('a skill can bring a reward', (tester) async {
    await seed(tester);
    await tester.tap(find.text('Belohnung'));
    await tester.pumpAndSettle();
    await tester.longPress(find.textContaining('Fitness'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Level-Up-Belohnung …'));
    await tester.pumpAndSettle();
    expect(find.text('Fitness'), findsOneWidget);
    await tester.tap(find.text('Münzen').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kinoabend').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Stück'), findsOneWidget);
    await save(tester);
    expect(find.text('1 × Kinoabend'), findsOneWidget);
    final gain = await store.db.select(store.db.levelGains).getSingle();
    expect((gain.skillId, gain.rewardId, gain.account), ('fit', 'kino', null));

    await tester.tap(find.text('1 × Kinoabend'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Stück'), '3');
    await save(tester);
    expect(find.text('3 × Kinoabend'), findsOneWidget);
  });

  appTest('the standard task is found and explained', (tester) async {
    await tester.tap(find.text('Mehr'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Standard Task'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('10 XP'), findsOneWidget);
    await tester.tap(find.text('Standard Task'));
    await tester.pumpAndSettle();
    expect(find.text('Gilt für alle neuen Tasks'), findsOneWidget);
    expect(find.text('Wiederholen'), findsNothing);
    Navigator.pop(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
    final id = (await store.db.select(store.db.tasks).getSingle()).id;
    await store.write([
      TasksCompanion(
        id: Value(id),
        priority: const Value(2),
        plannedStart: const Value('+1'),
      ),
    ]);
    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Alpha');
    await tester.pumpAndSettle();
    expect(find.textContaining(' · 10 XP'), findsOneWidget);
    expect(
      find.textContaining('Geplant'),
      findsNothing,
      reason: '„Heute“ decides about that',
    );
    await quickAdd(tester, 'Alpha');
    expect(find.text('Alpha'), findsOneWidget);

    await tester.tap(find.text('Mehr'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Standard Task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zurücksetzen'));
    await tester.pumpAndSettle();
    expect(
      (await store.db.select(store.db.profiles).get()).first.defaultsId,
      null,
    );
  });
}
