import 'package:fittodo/data/packs.dart';
import 'package:fittodo/ui/packs_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

final _pack = Pack(
  {
    'tags': [
      {'id': 't', 'name': 'Mathe', 'color': 0xFF0284C7},
    ],
    'activities': [
      {'id': 'a', 'name': 'Lernen'},
      {'id': 'b', 'name': 'Laufen'},
    ],
    'taggings': [
      {'id': 'a:t', 'owner': 'a', 'tag_id': 't'},
    ],
    'task_lists': [
      {'id': 'l', 'name': 'Schule'},
    ],
  },
  id: 'probe',
  name: 'Probe',
  about: 'Zum Testen',
);

void main() {
  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, Widget page) async {
    Navigator.of(tester.element(find.byType(NavigationBar)))
        .push(MaterialPageRoute<void>(builder: (_) => page));
    await tester.pumpAndSettle();
  }

  bool? checked(WidgetTester tester, String name) => tester
      .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, name))
      .value;

  appTest('the settings lead to the ready-made packs', (tester) async {
    await tap(tester, find.text('Mehr'));
    await tester.scrollUntilVisible(
      find.text('Packs'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Packs'));
    expect(find.text('Pack erstellen …'), findsOneWidget);
    expect(find.text('Mitgeliefert'), findsOneWidget);
  });

  appTest('a part of a pack is imported and taken back', (tester) async {
    await open(tester, ImportPackPage(_pack));
    expect(find.text('Importieren: 4'), findsOneWidget);
    await tap(tester, find.text('Laufen'));
    // Lernen needs its tag.
    await tap(tester, find.text('Mathe'));
    expect(checked(tester, 'Mathe'), isTrue);
    expect(find.text('wird gebraucht'), findsOneWidget);

    await tap(tester, find.text('Importieren: 3'));
    expect(find.text('„Probe“ importiert'), findsOneWidget);
    Future<List<String>> activities() async => [
      for (final a in await store.db.select(store.db.activities).get())
        if (!a.deleted) a.name,
    ];
    expect(await activities(), ['Lernen']);
    await tap(tester, find.text('Rückgängig'));
    expect(await activities(), isEmpty);
  });

  appTest('what is there already is marked', (tester) async {
    await open(tester, ImportPackPage(_pack));
    await tap(tester, find.text('Importieren: 4'));
    await open(tester, ImportPackPage(_pack));
    expect(find.textContaining('schon vorhanden'), findsNWidgets(4));
    expect(find.textContaining('Importieren:'), findsNothing);

    // Everything is missing in a new profile, apart from the tag.
    await tap(tester, find.byType(DropdownButton<String>));
    await tap(tester, find.text('Neues Profil').last);
    await tap(tester, find.text('Importieren: 3'));
    expect([
      for (final p in await store.db.select(store.db.profiles).get()) p.name,
    ], contains('Probe'));
  });

  appTest('the export lists the profile and counts what comes along', (
    tester,
  ) async {
    await open(tester, ImportPackPage(_pack));
    await tap(tester, find.text('Importieren: 4'));
    await open(tester, const ExportPackPage());
    expect(find.textContaining('Speichern:'), findsNothing);
    await tap(tester, find.text('Lernen'));
    expect(find.text('Speichern: 2'), findsOneWidget);
    expect(checked(tester, 'Mathe'), isTrue);
    expect(checked(tester, 'Laufen'), isFalse);
  });
}
