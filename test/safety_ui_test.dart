import 'dart:convert';

import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/from_backup.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/ui/from_backup_page.dart';
import 'package:fittodo/ui/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  /// Opens an entry of "Mehr".
  Future<void> more(WidgetTester tester, String title) async {
    await tester.tap(find.text('Mehr'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(title),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Future<void> put(WidgetTester tester, List<TasksCompanion> tasks) async {
    await store.write(tasks);
    await tester.pumpAndSettle();
  }

  appTest('the trash finds a task and brings it back', (tester) async {
    await put(tester, [
      for (final t in ['Keller', 'Garten'])
        TasksCompanion(
          id: Value(t),
          title: Value(t),
          inToday: const Value(true),
        ),
      const TasksCompanion(
        id: Value('part'),
        title: Value('Regal'),
        parentId: Value('Keller'),
      ),
    ]);
    await put(tester, [
      for (final id in ['Keller', 'part', 'Garten'])
        TasksCompanion(id: Value(id), deleted: const Value(true)),
    ]);
    expect(find.text('Keller'), findsNothing);
    await more(tester, 'Papierkorb');
    expect(find.text('Garten'), findsOneWidget);
    expect(find.text('Regal'), findsNothing, reason: 'comes with its task');
    await tester.enterText(find.byType(TextField).last, 'kell');
    await tester.pumpAndSettle();
    expect(find.text('Garten'), findsNothing);
    await tester.tap(find.byTooltip('Wiederherstellen'));
    await tester.pumpAndSettle();
    expect(find.text('Wiederhergestellt'), findsOneWidget);
    expect(find.text('Nichts gefunden'), findsOneWidget);
    final left = await (store.db.select(
      store.db.tasks,
    )..where((t) => t.deleted.not())).get();
    expect({for (final t in left) t.id}, {'Keller', 'part'});
  });

  appTest('a task shows its changes and takes one back', (tester) async {
    // What happens within a minute counts as one change.
    final before = DateTime.now().subtract(const Duration(days: 1));
    await store.apply([
      {
        't': 'tasks',
        'id': 't',
        'f': {
          'title': 'Keller',
          'in_today': 1,
          'priority': 0,
          'since': before.millisecondsSinceEpoch,
        },
        'm': {'*': store.clock.stamp(before.millisecondsSinceEpoch)},
      },
    ]);
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Haus')),
      const TasksCompanion(id: Value('t'), priority: Value(3)),
      const ListEntriesCompanion(
        id: Value('t:l'),
        taskId: Value('t'),
        listId: Value('l'),
      ),
    ]);
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Keller'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Verlauf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verlauf'));
    await tester.pumpAndSettle();
    expect(find.text('Verlauf: Keller'), findsOneWidget);
    expect(find.text('Priorität: Keine → Hoch'), findsOneWidget);
    expect(find.textContaining('Angelegt'), findsOneWidget);
    expect(find.text('Liste „Haus“ hinzugefügt'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Priorität: Keine → Hoch'),
          matching: find.byType(ListTile),
        ),
        matching: find.byTooltip('Zurücknehmen'),
      ),
    );
    await tester.pumpAndSettle();
    expect((await store.db.select(store.db.tasks).getSingle()).priority, 0);
    // Too fast for the state in between to be kept.
    for (final gone in [true, false]) {
      await store.write([
        TasksCompanion(id: const Value('t'), deleted: Value(gone)),
      ]);
    }
    await tester.pumpAndSettle();
    expect(find.text('Wiederhergestellt'), findsOneWidget);
  });

  appTest('„Heute“ says when a device is silent', (tester) async {
    final now = DateTime.now();
    await store.setLocal('syncDir', '/gibt/es/nicht');
    await store.setLocal(
      'devices',
      jsonEncode([
        {
          'id': 'abcdefgh',
          'seen': now.subtract(const Duration(days: 5)).millisecondsSinceEpoch,
          'schema': store.db.schemaVersion,
          'waiting': 0,
          'behind': 2,
        },
      ]),
    );
    await store.write([
      const SettingsCompanion(
        id: Value('device:abcdefgh'),
        value: Value('Laptop'),
      ),
    ]);
    await tester.pumpAndSettle();
    const text = 'Seit 5 Tagen nichts von „Laptop“';
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 Dateien'), findsOneWidget);
    await tester.tap(find.text('Probleme melden'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(text), findsNothing);
  });

  appTest('a list comes out of a backup', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Haus')),
      const TasksCompanion(id: Value('t'), title: Value('Keller')),
      const TasksCompanion(id: Value('u'), title: Value('Dach')),
      for (final id in ['t', 'u'])
        ListEntriesCompanion(
          id: Value('$id:l'),
          taskId: Value(id),
          listId: const Value('l'),
        ),
    ]);
    final backup = Backup([
      for (final l in await store.snapshot()) jsonDecode(jsonEncode(l)) as Json,
    ]);
    await store.write([
      const TaskListsCompanion(id: Value('l'), deleted: Value(true)),
      const TasksCompanion(id: Value('t'), deleted: Value(true)),
      const TasksCompanion(id: Value('u'), title: Value('Dachboden')),
    ]);
    await tester.pumpAndSettle();
    Navigator.push(
      tester.element(find.byType(Shell)),
      MaterialPageRoute<void>(builder: (_) => FromBackupPage(backup)),
    ).ignore();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haus'));
    await tester.pumpAndSettle();
    expect(find.text('Kommt zurück: Listen 1, Tasks 1'), findsOneWidget);
    expect(find.text('Auch Geändertes zurücksetzen'), findsOneWidget);
    await tester.tap(find.text('Zurückholen'));
    await tester.pumpAndSettle();
    expect(find.text('Aus dem Backup geholt'), findsOneWidget);
    final tasks = await store.db.select(store.db.tasks).get();
    expect(
      {for (final t in tasks) t.title: t.deleted},
      {'Keller': false, 'Dachboden': false},
    );
  });
}
