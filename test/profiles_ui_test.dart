import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  final switcher = find
      .byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.label?.startsWith('Profil ') ?? false),
      )
      .hitTestable();

  Future<void> addJob(WidgetTester tester) async {
    await store.write([
      const ProfilesCompanion(
        id: Value('job'),
        name: Value('Arbeit'),
        sort: Value(1),
      ),
    ]);
    await tester.pumpAndSettle();
  }

  Future<void> switchTo(WidgetTester tester, String name) async {
    await tester.tap(switcher);
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  appTest('a new profile starts empty and can share a skill', (tester) async {
    await store.write([
      const AccountsCompanion(
        id: Value('code'),
        name: Value('Coding'),
        kind: Value(AccountKind.skill),
      ),
      const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
    ]);
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Einkaufen');
    expect(switcher, findsNothing, reason: 'nothing to switch yet');

    await tester.tap(find.text('Mehr'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Profile'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.ensureVisible(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Neues Profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Arbeit');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Coding'));
    await tester.pumpAndSettle();
    final account = await store.db.select(store.db.accounts).getSingle();
    expect(account.profiles.split(' '), hasLength(2));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsOneWidget);
    await switchTo(tester, 'Arbeit');
    expect(find.text('Einkaufen'), findsNothing);
    await quickAdd(tester, 'Bericht');
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    expect(find.text('Laufen'), findsNothing);
    await tester.tap(find.text('Belohnung'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Coding'), findsOneWidget);

    // A long press takes the next one.
    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();
    await tester.longPress(switcher);
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsOneWidget);
    expect(find.text('Bericht'), findsNothing);
  });

  appTest('a list moves with its tasks from the menu', (tester) async {
    await addJob(tester);
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Projekt')),
      const TasksCompanion(id: Value('t'), title: Value('Bericht')),
      const ListEntriesCompanion(
        id: Value('t:l'),
        taskId: Value('t'),
        listId: Value('l'),
      ),
    ]);
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Projekt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In anderes Profil …'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arbeit'));
    await tester.pumpAndSettle();
    expect(find.text('Projekt'), findsNothing);
    await switchTo(tester, 'Arbeit');
    await tester.tap(find.text('Projekt'));
    await tester.pumpAndSettle();
    expect(find.text('Bericht'), findsOneWidget);
  });

  appTest('the last profile of an activity cannot be taken away', (
    tester,
  ) async {
    await addJob(tester);
    await store.write([
      const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
    ]);
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Laufen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile …'));
    await tester.pumpAndSettle();
    Future<String> profiles() async =>
        (await store.db.select(store.db.activities).getSingle()).profiles;
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(await profiles(), 'main');
    await tester.tap(find.text('Arbeit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    expect(await profiles(), 'job');
  });
}
