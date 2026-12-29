import 'package:fittodo/core/dates.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/ui/goals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart' show Value;
import 'ui_helpers.dart';

void main() {
  final today = dayOf(DateTime.now());

  Future<void> activities(WidgetTester tester) async {
    await store.write([
      for (final (id, name) in [('run', 'Laufen'), ('bike', 'Rad')]) ...[
        ActivitiesCompanion(id: Value(id), name: Value(name)),
        ActivityMetricsCompanion(
          id: Value('$id:time'),
          activityId: Value(id),
          metricId: const Value('time'),
        ),
        EntriesCompanion(
          id: Value('e-$id'),
          activityId: Value(id),
          day: Value(today),
          startedAt: Value(DateTime.parse(today).millisecondsSinceEpoch),
        ),
      ],
    ]);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  appTest('a goal over several activities', (tester) async {
    await activities(tester);
    await tap(tester, find.text('Activities'));
    await tap(tester, find.text('Goal'));
    await tester.enterText(find.widgetWithText(TextField, 'Mindestens'), '3');
    await tap(tester, find.text('Speichern'));
    expect(find.textContaining('Wähle mindestens eine Activity'), findsOne);
    await tap(tester, find.widgetWithText(FilterChip, 'Laufen'));
    await tap(tester, find.widgetWithText(FilterChip, 'Rad'));
    await tap(tester, find.text('Speichern'));
    expect(find.text('Laufen, Rad'), findsOneWidget);
    expect(find.text('1 von 3 Tagen pro Woche'), findsOneWidget);

    await tap(tester, find.text('Laufen'));
    await tester.scrollUntilVisible(
      find.text('1 von 3 Tagen pro Woche'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.text('1 von 3 Tagen pro Woche'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Einträge'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'pro Jahr'));
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Sport');
    await tap(tester, find.text('Speichern'));
    expect(find.text('Sport'), findsOneWidget);
    expect(find.text('2 von 3 Einträgen pro Jahr'), findsOneWidget);
    await tester.drag(find.byType(GoalCard), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Goal gelöscht'), findsOneWidget);
    expect(find.text('Sport'), findsNothing);
  });

  appTest('days off are entered and ended early', (tester) async {
    await tap(tester, find.text('Mehr'));
    await tester.scrollUntilVisible(
      find.text('Auszeiten'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Auszeiten'));
    await tap(tester, find.byTooltip('Neue Auszeit'));
    await tester.enterText(find.byType(TextField).last, 'Urlaub');
    await tap(tester, find.text('Speichern'));
    expect(find.text('Urlaub'), findsOneWidget);
    Navigator.of(tester.element(find.text('Urlaub'))).pop();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Heute'));
    expect(find.textContaining('Urlaub bis '), findsOneWidget);
    await tap(tester, find.text('Beenden'));
    expect(find.textContaining('Urlaub bis '), findsNothing);
    await tap(tester, find.text('Rückgängig'));
    expect(find.textContaining('Urlaub bis '), findsOneWidget);
  });

  appTest('a reward starts its time', (tester) async {
    await activities(tester);
    await store.write([
      const RewardsCompanion(id: Value('r'), name: Value('Zocken')),
      const PurchasesCompanion(id: Value('p'), rewardId: Value('r')),
    ]);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Belohnung'));
    await tap(tester, find.text('Zocken').last);
    await tester.enterText(find.widgetWithText(TextField, 'Laufzeit'), '60');
    await tester.pumpAndSettle();
    expect(find.text('Zeit zählt für'), findsOneWidget);
    await tap(tester, find.text('Speichern'));
    expect(find.text('1 h'), findsOneWidget);
    await tester.tap(find.text('Einlösen'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('„Zocken“ läuft 1 h'), findsOneWidget);
    expect(find.textContaining(RegExp('59:5|1:00:00')), findsOneWidget);
    // The clock never settles.
    await tester.tap(find.textContaining(RegExp('59:5|1:00:00')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Speichern'), findsNothing);
    await tester.tap(find.text('Beenden'));
    await tester.pumpAndSettle();
    expect(find.text('Beendet'), findsOneWidget);
    expect(find.textContaining('59:5'), findsNothing);
  });

  appTest('a tag brings something', (tester) async {
    await store.write([
      const TagsCompanion(id: Value('m'), name: Value('Mathe')),
      const AccountsCompanion(
        id: Value('math'),
        name: Value('Rechnen'),
        kind: Value(AccountKind.skill),
      ),
      const TasksCompanion(id: Value('t'), title: Value('Übung')),
      TaskActions.tag('t', 'm'),
    ]);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Listen'));
    await tap(tester, find.text('Alle offenen'));
    await tap(tester, find.text('Übung'));
    await tester.scrollUntilVisible(
      find.widgetWithText(InputChip, 'Mathe'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.longPress(find.widgetWithText(InputChip, 'Mathe'));
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(TextButton, 'Ertrag'));
    await tap(tester, find.text('Speichern'));
    expect(find.textContaining('10 Rechnen pro min'), findsOneWidget);
    final y = await store.db.select(store.db.yields).getSingle();
    expect((y.owner, y.account, y.metricId), ('m', 'math', 'time'));
    await store.write([
      const TasksCompanion(id: Value('t'), xp: Value(5)),
      Ledger.gives('t', 'coin'),
    ]);
    Navigator.of(tester.element(find.text('Tag ändern'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Die Tags bringen die XP in Rechnen.'), findsOneWidget);
  });
}
