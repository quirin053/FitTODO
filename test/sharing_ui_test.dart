import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/roles.dart';
import 'package:fittodo/data/sharing.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/ui/sharing.dart';
import 'package:fittodo/ui/space_stats_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'ui_helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('fittodo_wg'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// Files only move in real time.
  Future<void> real(WidgetTester tester) async {
    for (var i = 0; i < 80; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }

  Future<void> hold(WidgetTester tester, String text) async {
    await tester.longPress(find.text(text));
    await tester.pumpAndSettle();
  }

  final chooser = folderChooser.overrideWithValue((_, _) async => dir.path);

  appTest('a folder is shared, rewarded and left', overrides: [chooser], (
    tester,
  ) async {
    await store.write([
      const FoldersCompanion(id: Value('f'), name: Value('Haushalt')),
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Putzen'),
        folderId: Value('f'),
      ),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen').last);
    await tester.pumpAndSettle();
    await hold(tester, 'Haushalt');
    await tester.tap(find.text('Teilen …'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 Liste und 0 Tasks'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Anna');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ordner wählen …'));
    await real(tester);
    expect(find.text('Das bist du'), findsOneWidget);
    expect(find.text('Wird abgeglichen'), findsOneWidget);
    await tester.tap(find.text('Alle'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SpacePage)),
    );
    expect(container.read(spacesProvider)['f']!.pays, Pays.everyone);

    await tester.tap(find.byTooltip('Zurück'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.group_outlined), findsOneWidget);
    await hold(tester, 'Haushalt');
    await tester.tap(find.text('Verlassen oder löschen …'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verlassen und behalten'));
    await real(tester);
    expect(find.byIcon(Icons.group_outlined), findsNothing);
    expect(find.text('Putzen'), findsOneWidget);
  });

  appTest('joining offers the names that are taken', overrides: [chooser], (
    tester,
  ) async {
    await tester.runAsync(() async {
      final a = await Harness.create();
      await a.store.write([
        const FoldersCompanion(id: Value('f'), name: Value('Haushalt')),
        const TaskListsCompanion(
          id: Value('l'),
          name: Value('Putzen'),
          folderId: Value('f'),
        ),
      ]);
      a.container.listen(foldersProvider, (_, _) {});
      await a.settled();
      await a.container
          .read(sharing)
          .share('f', isProfile: false, path: dir.path, name: 'Anna');
      await syncSpaces(a.store);
    });
    await tester.tap(find.text('Listen').last);
    await tester.pumpAndSettle();
    await tester.longPress(find.byTooltip('Neuer Ordner'));
    await real(tester);
    expect(find.text('„Haushalt“ beitreten'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Anna'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Ben');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beitreten'));
    await real(tester);
    expect(find.text('Anna'), findsOneWidget);
    await tester.tap(find.byTooltip('Zurück'));
    await tester.pumpAndSettle();
    expect(find.text('Putzen'), findsOneWidget);
  });

  appTest('a task shows who it is up to and who did it', (tester) async {
    await store.write([
      const FoldersCompanion(
        id: Value('f'),
        name: Value('Haushalt'),
        space: Value('f'),
      ),
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Putzen'),
        folderId: Value('f'),
      ),
      for (final (id, name) in const [('a', 'Anna'), ('b', 'Ben')])
        PeopleCompanion(
          id: Value(id),
          name: Value(name),
          space: const Value('f'),
        ),
      for (final (key, value) in const [('me:f', 'a'), ('since:f', '1')])
        SettingsCompanion(id: Value(key), value: Value(value)),
      const TasksCompanion(id: Value('t'), title: Value('Bad'), xp: Value(10)),
      const ListEntriesCompanion(
        id: Value('t:l'),
        taskId: Value('t'),
        listId: Value('l'),
      ),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Putzen'));
    await tester.pumpAndSettle();
    await hold(tester, 'Bad');
    await tester.scrollUntilVisible(
      find.text('Zuweisen …'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Zuweisen …'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Ben'));
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Ben'), findsOneWidget);

    await tester.tap(find.text('Bad'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Belohnung für'));
    // Two lines of large text fit in.
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    await tester.pumpAndSettle();
    final choice = find.textContaining('Wie eingestellt');
    final box = find.ancestor(
      of: choice,
      matching: find.byType(DropdownButton<Pays?>),
    );
    expect(tester.getSize(choice).height, greaterThan(48));
    expect(tester.getRect(box).bottom >= tester.getRect(choice).bottom, isTrue);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Anna'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.text('Belohnung für')),
    );
    Task task() => container.read(treeProvider).byId['t']!;
    expect(container.read(treeProvider).assignedTo(task()), {'a', 'b'});
    await container.read(taskActions).close(task());
    await tester.pumpAndSettle();
    expect(find.text('Erledigt von'), findsOneWidget);
    expect(container.read(balancesProvider).value?['xp'], 10);
    await tester.tap(find.widgetWithText(FilterChip, 'Anna').last);
    await tester.pumpAndSettle();
    expect(container.read(balancesProvider).value?['xp'] ?? 0, 0);

    final page = tester.element(find.text('Belohnung für'));
    ScaffoldMessenger.of(page).clearSnackBars(); // covers the last switch
    openSpace(page, 'f');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Melden: Erledigte Tasks'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Melden: Erledigte Tasks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Melden: Erledigte Tasks'));
    await tester.pumpAndSettle();
    expect(container.read(rolesProvider).news('f'), {News.assigned, News.done});
  });

  appTest('new things in a shared profile are for everybody or not', (
    tester,
  ) async {
    await store.setLocal('profile', 'wg');
    await store.write([
      const ProfilesCompanion(
        id: Value('wg'),
        name: Value('WG'),
        space: Value('wg'),
      ),
      for (final (id, name, color) in const [
        ('a', 'Anna', 0xFF257DE0),
        ('b', 'Ben', 0xFFE76624),
      ])
        PeopleCompanion(
          id: Value(id),
          name: Value(name),
          color: Value(color),
          space: const Value('wg'),
        ),
      const SettingsCompanion(id: Value('me:wg'), value: Value('a')),
      const TasksCompanion(
        id: Value('t'),
        title: Value('Bad'),
        profile: Value('wg'),
        space: Value('wg'),
        xp: Value(10),
      ),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belohnung'));
    await tester.pumpAndSettle();
    Future<void> add(String name, String choice) async {
      await tester.tap(find.byTooltip('Neu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Währung').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
    }

    await add('Gold', 'Für alle');
    await add('Taschengeld', 'Nur für mich');
    final page = tester.element(find.byTooltip('Neu'));
    final container = ProviderScope.containerOf(page);
    final tree = container.read(treeProvider);
    expect(
      {for (final a in tree.purses) a.name: a.space},
      {'Gold': 'wg', 'Taschengeld': null},
    );
    expect(find.byIcon(Icons.group_outlined), findsOneWidget);

    unawaited(openSpaceStats(page, 'wg'));
    await container.read(taskActions).close(tree.byId['t']!);
    await tester.pumpAndSettle();
    expect(find.text('Erledigt je Person'), findsOneWidget);
    for (final text in ['Nach Listen', 'Level und Guthaben']) {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find.byType(Scrollable).last,
      );
    }
    expect(find.textContaining('Gold: 0'), findsWidgets);
  });
}
