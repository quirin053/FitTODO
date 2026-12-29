import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/ui/rewards_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

const _names = ['Münzen', 'Fit', 'Sterne', 'Herzen'];

Future<void> _open(WidgetTester tester) async {
  await store.write([
    for (final (i, name) in _names.indexed)
      AccountsCompanion(
        id: Value(name),
        name: Value(name),
        sort: Value(i.toDouble()),
      ),
    for (final (i, name) in ['Kino', 'Eis', 'Buch'].indexed)
      RewardsCompanion(
        id: Value(name),
        name: Value(name),
        sort: Value(i.toDouble()),
      ),
    const FoldersCompanion(
      id: Value('f'),
      kind: Value(FolderKind.rewards),
      name: Value('Essen'),
    ),
    const FoldersCompanion(
      id: Value('g'),
      kind: Value(FolderKind.rewards),
      name: Value('Medien'),
      collapsed: Value(true),
      sort: Value(1),
    ),
  ]);
  await tester.tap(find.text('Belohnung'));
  await tester.pumpAndSettle();
}

void main() {
  appTest('a price has one line per currency', (tester) async {
    await _open(tester);
    await tester.tap(find.byTooltip('Neu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reward'));
    await tester.pumpAndSettle();
    final amounts = find.widgetWithText(TextField, 'Grundpreis');
    expect(amounts, findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Urlaub');
    await tester.enterText(amounts, '20');
    await tester.tap(find.text('Weitere Währung'));
    await tester.pumpAndSettle();
    await tester.enterText(amounts.last, '5');
    await tester.enterText(find.widgetWithText(TextField, 'Faktor').last, '2');
    await tester.enterText(
      find.widgetWithText(TextField, 'Abkühlung').last,
      '7',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nächste Preise: 20, 22, 24, 27, 29'), findsOneWidget);
    expect(find.text('Nächste Preise: 5, 10, 20, 40, 80'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(DropdownMenuItem<String>, 'Münzen'),
      findsOneWidget,
      reason: 'just the first line, no second time in the menu',
    );
    await tester.tap(find.text('Sterne').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Speichern'));
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final db = store.db;
    Future<Map<String, double>> prices() async => {
      for (final p in await db.select(db.prices).get())
        if (p.amount > 0) p.account: p.amount,
    };
    expect(await prices(), {'Münzen': 20, 'Sterne': 5});
    expect(
      {
        for (final p in await db.select(db.prices).get())
          p.account: (p.factor, p.surcharge, p.coolDays),
      },
      {'Münzen': (1.1, 0, null), 'Sterne': (2, 0, 7)},
    );

    await tester.tap(find.text('Urlaub'));
    await tester.pumpAndSettle();
    expect(amounts, findsNWidgets(2));
    await tester.enterText(amounts.first, '');
    await tester.ensureVisible(find.text('Speichern'));
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(await prices(), {'Sterne': 5});
  });

  appTest('everything can be sorted', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    await _open(tester);
    final db = store.db;
    List<String> shown() => [
      for (final i in tester.widgetList<Icon>(
        find.descendant(
          of: find.byType(CharacterCard).first,
          matching: find.byType(Icon),
        ),
      ))
        i.semanticLabel!,
    ];
    double top(String text) => tester.getTopLeft(find.text(text).last).dy;
    Future<Reward> reward(String id) =>
        (db.select(db.rewards)..where((r) => r.id.equals(id))).getSingle();
    expect(shown(), ['Münzen', 'Fit', 'Sterne']);

    await tester.tap(find.byTooltip('Sortieren'));
    await tester.pumpAndSettle();
    await drag(tester, 'Herzen', 'Münzen', above: true);
    expect(shown(), ['Herzen', 'Münzen', 'Fit']);

    await drag(tester, 'Buch', 'Kino', above: true);
    expect(top('Buch'), lessThan(top('Kino')));
    expect((await reward('Buch')).folderId, isNull);

    await drag(tester, 'Eis', 'Essen');
    expect((await reward('Eis')).folderId, 'f');
    await drag(tester, 'Kino', 'Medien');
    expect((await reward('Kino')).folderId, 'g');
    expect(find.text('Kino'), findsNothing, reason: 'the folder is closed');
    await drag(tester, 'Eis', 'Ohne Ordner');
    expect((await reward('Eis')).folderId, isNull);
    expect(top('Eis'), lessThan(top('Buch')));

    await drag(tester, 'Buch', 'Essen', above: true);
    expect(
      (await reward('Buch')).folderId,
      'f',
      reason: 'as far up as it goes',
    );

    await drag(tester, 'Medien', 'Essen', above: true);
    expect(top('Medien'), lessThan(top('Essen')));

    await drag(tester, 'Währungen', 'Inventar', above: true);
    await tester.tap(find.byTooltip('Fertig'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
    expect(top('Währungen'), lessThan(top('Shop')));
  });
}
