import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/core/period.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  appTest('lists, activities and rewards switch each for itself', (
    tester,
  ) async {
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Einkauf')),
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
        period: Value(Period.week),
        value: Value(20000),
      ),
      const RoutinesCompanion(id: Value('r'), name: Value('Zirkel')),
      const AccountsCompanion(
        id: Value('s'),
        kind: Value(AccountKind.skill),
        name: Value('Fitness'),
      ),
      const AccountsCompanion(
        id: Value('c'),
        kind: Value(AccountKind.currency),
        name: Value('Münzen'),
      ),
      const RewardsCompanion(id: Value('k'), name: Value('Kino')),
      const PricesCompanion(
        id: Value('k:c'),
        rewardId: Value('k'),
        account: Value('c'),
        amount: Value(50),
      ),
    ]);
    await tester.pumpAndSettle();
    double height(String text) => tester
        .getSize(
          find.ancestor(of: find.text(text), matching: find.byType(ListTile)),
        )
        .height;
    Future<void> go(String area) async {
      await tester.tap(find.text(area).last);
      await tester.pumpAndSettle();
    }

    Future<void> toggle(String mode) async {
      await tester.tap(find.byTooltip(mode));
      await tester.pumpAndSettle();
    }

    await go('Listen');
    final dense = height('Einkauf');
    await toggle('Lockere Ansicht');
    expect(height('Einkauf'), greaterThan(dense));

    await go('Activities');
    final activity = height('Laufen'), routine = height('Zirkel');
    await toggle('Kompakte Ansicht');
    expect(height('Laufen'), lessThan(activity));
    expect(height('Zirkel'), lessThan(routine));

    await go('Belohnung');
    final loose = [
      for (final t in ['Kino', 'Münzen', 'Fitness · Level 1']) height(t),
    ];
    await toggle('Kompakte Ansicht');
    for (final (i, t) in ['Kino', 'Münzen', 'Fitness · Level 1'].indexed) {
      expect(height(t), lessThan(loose[i]), reason: t);
    }

    // Everybody keeps the own choice.
    await go('Listen');
    expect(find.byTooltip('Kompakte Ansicht'), findsOneWidget);
    await go('Activities');
    expect(find.byTooltip('Lockere Ansicht'), findsOneWidget);
  });

  appTest('the title fits beside all buttons on a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    await store.write([
      const ProfilesCompanion(id: Value('work'), name: Value('Arbeit')),
      const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activities').last);
    await tester.pumpAndSettle();
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Activities'),
    );
    // Takes 92 in the real font, the one of the tests is far wider.
    expect(tester.getRect(title).width, greaterThan(70));
    expect(tester.takeException(), isNull);
  });
}
