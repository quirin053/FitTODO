import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/devices.dart';
import 'package:fittodo/data/export.dart';
import 'package:fittodo/data/from_backup.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/sync.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/data/trash.dart';
import 'package:fittodo/data/versions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

/// Trash, history of changes, single elements from a backup, the state of the
/// other devices and the automatic export.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() => initializeDateFormatting('de'));

  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('fittodo_m20'));
  tearDown(() => dir.delete(recursive: true));

  Future<String> state(Store s) async =>
      ((await s.snapshot()).map(jsonEncode).toList()..sort()).join('\n');

  group('trash', () {
    late Harness h;
    setUp(() async {
      h = await Harness.create();
      await h.store.write([
        const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
        const ActivityMetricsCompanion(
          id: Value('run:distance'),
          activityId: Value('run'),
          metricId: Value('distance'),
        ),
        const TaskListsCompanion(id: Value('sport'), name: Value('Sport')),
      ]);
      h.container.listen(activitiesProvider, (_, _) {});
      h.container.listen(measuresProvider, (_, _) {});
      await h.settled();
    });
    Future<Deleted> find(String name) async =>
        (await trashOf(h.store.db)).singleWhere((d) => d.name == name);

    test('a task returns with subtasks, targets and entries', () async {
      final id = await h.add('Marathon', lists: {'sport'});
      final part = await h.add('Schuhe', parent: id);
      final gone = await h.add('Alt', parent: id);
      await h.tasks.delete(h.task(gone));
      await h.store.write([
        TargetsCompanion(
          id: const Value('z'),
          taskId: Value(id),
          activityId: const Value('run'),
          metricId: const Value('distance'),
          value: const Value(42000),
        ),
      ]);
      await h.container
          .read(trackingActions)
          .saveEntry(
            activityId: 'run',
            taskId: id,
            at: DateTime.now(),
            sets: [
              {'distance': 10000},
            ],
          );
      await h.settled();
      expect(h.tree.tracked['z'], 10000);
      final before = await state(h.store);
      // Stamps differ, what they stand for does not.
      Future<List<Object?>> rows() async => [
        for (final l in await h.store.snapshot())
          if (l['t'] == 'tasks' || l['t'] == 'list_entries')
            {...(l['f']! as Map)}..removeWhere((k, v) => v == 0),
      ];
      final old = await rows();

      await h.tasks.delete(h.task(id));
      await h.settled();
      expect(h.tree.byId.containsKey(id), false);
      final all = await trashOf(h.store.db);
      expect(
        [for (final d in all) d.name],
        unorderedEquals(['Marathon', 'Alt']),
        reason: 'parts that went along are not listed by themselves',
      );
      expect(all.first.device, h.store.clock.device);

      final change = await recover(h.store, await find('Marathon'));
      await h.settled();
      expect(h.tree.childrenOf(h.task(id)).single.id, part);
      expect(h.tree.listsOf(h.task(id)), {'sport'});
      expect(h.tree.tracked['z'], 10000);
      expect(await rows(), old);
      expect(before, isNotEmpty);

      await change.undo();
      await h.settled();
      expect(h.tree.byId.containsKey(id), false);
    });

    test('a list returns with its tasks and its defaults', () async {
      final id = await h.add('Dehnen', lists: {'sport'});
      final out = await h.add('Yoga', lists: {'sport'});
      await h.tasks.setLists(h.task(out), {});
      await h.settled();
      final list = h.tree.lists.single;
      await h.tasks.deleteList(list);
      await h.settled();
      expect(h.tree.lists, isEmpty);
      await recover(h.store, await find('Sport'));
      await h.settled();
      expect(h.tree.lists.single.id, 'sport');
      expect(h.tree.listsOf(h.task(id)), {'sport'});
      expect(h.tree.listsOf(h.task(out)), isEmpty);
    });

    test('an entry returns with what it brought', () async {
      await h.store.write([
        const AccountsCompanion(id: Value('coins'), name: Value('Münzen')),
        const YieldsCompanion(
          id: Value('run:coins:distance'),
          owner: Value('run'),
          account: Value('coins'),
          metricId: Value('distance'),
          unit: Value('km'),
          amount: Value(5),
        ),
      ]);
      await h.settled();
      final tracking = h.container.read(trackingActions);
      await tracking.saveEntry(
        activityId: 'run',
        at: DateTime.now(),
        sets: [
          {'distance': 1000},
        ],
      );
      final db = h.store.db;
      Future<int> booked() async => (await (db.select(
        db.bookings,
      )..where((b) => b.deleted.not())).get()).length;
      final count = await booked();
      expect(count, greaterThan(0));
      final entry = await db.select(db.entries).getSingle();
      await tracking.deleteEntry(entry);
      expect(await booked(), 0);
      final d = await find('Laufen');
      expect(d.kind, Kind.entries);
      await recover(h.store, d);
      expect(await booked(), count);
      expect((await db.select(db.entries).getSingle()).deleted, false);
    });
  });

  group('devices', () {
    var now = DateTime(2026, 1, 1, 12);
    setUp(() => now = DateTime(2026, 1, 1, 12));
    Future<Store> device() async {
      final store = await Store.open(
        Db(NativeDatabase.memory()),
        now: () => now,
      );
      addTearDown(store.db.close);
      return store;
    }

    FolderSync sync(Store s, {int maxFiles = 200}) =>
        FolderSync(s, dir.path, maxFiles: maxFiles);
    Future<Device> seen(Store s) async =>
        (jsonDecode((await s.local('devices'))!) as List)
            .cast<Json>()
            .map(
              (d) => (
                id: d['id']! as String,
                seen: d['seen']! as int,
                schema: d['schema'] as int?,
                waiting: d['waiting']! as int,
                behind: d['behind']! as int,
                odd: d['odd'] as int?,
              ),
            )
            .single;
    Future<Trouble?> trouble(Store s, {int days = 3}) async => troubleOf(
      await seen(s),
      'Handy',
      now: now.millisecondsSinceEpoch,
      schema: s.db.schemaVersion,
      silentDays: days,
    );

    test('a task says which field changed when and where', () async {
      final a = await device(), b = await device();
      await a.write([
        TasksCompanion(
          id: const Value('t'),
          title: const Value('Lauf'),
          since: Value(now.millisecondsSinceEpoch),
        ),
      ]);
      await sync(a).run();
      await sync(b).run();
      now = now.add(const Duration(days: 1));
      await b.write([
        const TasksCompanion(id: Value('t'), title: Value('Laufen')),
      ]);
      now = now.add(const Duration(days: 1));
      await a.write([const TasksCompanion(id: Value('t'), due: Value('x'))]);
      await sync(b).run();
      await sync(a).run();
      await sync(b).run();
      for (final s in [a, b]) {
        final edits = await editsOf(s.db, 't');
        expect(
          [
            for (final e in edits)
              (DateTime.fromMillisecondsSinceEpoch(e.at!).day, e.device),
          ],
          [(3, a.clock.device), (2, b.clock.device), (1, a.clock.device)],
        );
        expect(edits[0].now, {'due': 'x'});
        expect(edits[1].old, {'title': 'Lauf'});
        expect(edits[1].now, {'title': 'Laufen'});
        expect(edits[2].created, true);
      }
      final edit = (await editsOf(a.db, 't'))[1];
      final change = await revert(a, edit);
      Future<Task> task() => a.db.select(a.db.tasks).getSingle();
      expect(((await task()).title, (await task()).due), ('Lauf', 'x'));
      await change.undo();
      expect((await task()).title, 'Laufen');
    });

    test('typing in small steps is one change', () async {
      final a = await device();
      for (final title in ['A', 'An', 'Ann']) {
        await a.write([
          TasksCompanion(id: const Value('t'), title: Value(title)),
        ]);
        now = now.add(const Duration(seconds: 5));
      }
      now = now.add(const Duration(hours: 1));
      await a.write([const TasksCompanion(id: Value('t'), title: Value('B'))]);
      final rows = await a.db.select(a.db.versions).get();
      expect(
        [
          for (final r in rows)
            if (r.field == 'title') jsonDecode(r.value),
        ],
        ['Ann'],
      );
    });

    test('a silent device is reported after three days', () async {
      final a = await device(), b = await device();
      await sync(b).run();
      await a.write([const TasksCompanion(id: Value('t'))]);
      await sync(a).run();
      final start = now.millisecondsSinceEpoch;
      expect(await trouble(a), isNull);
      now = now.add(const Duration(days: 2, hours: 23));
      await sync(a).run();
      expect(await trouble(a), isNull);
      now = now.add(const Duration(hours: 1));
      await sync(a).run();
      final found = (await trouble(a))!;
      expect(found.title, 'Seit 3 Tagen nichts von „Handy“');
      expect(found.at, start + 3 * 86400000);
      expect(await trouble(a, days: 0), isNull);
      // It only looks into the folder, there is nothing new from it.
      await sync(b).run();
      await sync(a).run();
      expect(await trouble(a), isNull);
    });

    test('both sides learn who has read what', () async {
      final a = await device(), b = await device();
      await a.write([const TasksCompanion(id: Value('t'))]);
      await sync(a).run();
      await sync(b).run();
      await sync(a).run();
      expect((await seen(a)).behind, 0);
      await a.write([const TasksCompanion(id: Value('u'))]);
      await sync(a).run();
      expect((await seen(a)).behind, 1);
      // Not complete yet.
      final file = Directory(
        '${dir.path}/${a.clock.device}',
      ).listSync().whereType<File>().map((f) => f.path).toList()..sort();
      final last = File(file.lastWhere((f) => f.endsWith('.jsonl')));
      final text = await last.readAsString();
      await last.writeAsString(text.split('\n').first);
      await sync(b).run();
      expect((await seen(b)).waiting, 1);
      await last.writeAsString(text);
      await sync(b).run();
      expect((await seen(b)).waiting, 0);
    });

    test('an older version is reported on both devices', () async {
      final a = await device(), b = await device();
      await sync(b).run();
      final file = File('${dir.path}/${b.clock.device}/status.json');
      final status = jsonDecode(await file.readAsString()) as Map;
      Future<void> pretend(int schema) =>
          file.writeAsString(jsonEncode({...status, 'schema': schema}));
      await pretend(18);
      await sync(a).run();
      final since = now.millisecondsSinceEpoch;
      expect((await trouble(a))!.title, '„Handy“ hat eine ältere Version');
      now = now.add(const Duration(hours: 5));
      await sync(a).run();
      expect((await trouble(a))!.at, since, reason: 'rings only once');
      await pretend(99);
      await sync(a).run();
      expect(
        (await trouble(a))!.title,
        'Dieses Gerät hat eine ältere Version als „Handy“',
      );
      await pretend(a.db.schemaVersion);
      await sync(a).run();
      expect(await trouble(a), isNull);
      // Versions before 19 write no file about themselves.
      await file.delete();
      await b.write([const TasksCompanion(id: Value('t'))]);
      await sync(b).push();
      await sync(a).run();
      expect((await seen(a)).schema, isNull);
      expect(await trouble(a), isNotNull);
    });

    test('the large file of a device stays when others are joined', () async {
      final a = await device(), b = await device();
      await a.write([
        for (var i = 0; i < 40; i++)
          TasksCompanion(id: Value('t$i'), title: Value('$i')),
      ]);
      List<String> files() => [
        for (final f in Directory('${dir.path}/${a.clock.device}').listSync())
          if (f.path.endsWith('.jsonl')) f.uri.pathSegments.last,
      ]..sort();
      await sync(a, maxFiles: 4).run();
      final base = files().single;
      await sync(b).run();
      for (var i = 0; i < 9; i++) {
        now = now.add(const Duration(minutes: 1));
        await a.write([
          TasksCompanion(id: const Value('t1'), title: Value('neu $i')),
        ]);
        await sync(a, maxFiles: 4).run();
        expect(files().first, base);
        expect(files().length, lessThanOrEqualTo(4));
      }
      await sync(b).run();
      final newcomer = await device();
      await sync(newcomer).run();
      expect(await state(b), await state(a));
      expect(await state(newcomer), await state(a));
      // Now and then everything is written anew.
      now = now.add(const Duration(days: 91));
      for (var i = 0; i < 4; i++) {
        await a.write([
          TasksCompanion(id: const Value('t1'), title: Value('spät $i')),
        ]);
        await sync(a, maxFiles: 4).run();
      }
      expect(files(), isNot(contains(base)));
      final late = await device();
      await sync(late).run();
      expect(await state(late), await state(a));
    });

    test('a list returns from a backup, all else stays', () async {
      final s = await device();
      await s.write([
        const TaskListsCompanion(id: Value('l'), name: Value('Haus')),
        const TaskListsCompanion(id: Value('m'), name: Value('Garten')),
        for (final (id, list) in [('t', 'l'), ('u', 'l'), ('v', 'm')]) ...[
          TasksCompanion(id: Value(id), title: Value(id)),
          ListEntriesCompanion(
            id: Value('$id:$list'),
            taskId: Value(id),
            listId: Value(list),
          ),
        ],
        const TasksCompanion(id: Value('t1'), parentId: Value('t')),
        const TargetsCompanion(id: Value('z'), taskId: Value('t')),
      ]);
      final lines = [
        for (final l in await s.snapshot()) jsonDecode(jsonEncode(l)) as Json,
      ];
      now = now.add(const Duration(days: 9));
      await s.write([
        const TaskListsCompanion(id: Value('l'), deleted: Value(true)),
        const TasksCompanion(id: Value('t'), deleted: Value(true)),
        const TasksCompanion(id: Value('t1'), deleted: Value(true)),
        const TargetsCompanion(id: Value('z'), deleted: Value(true)),
        const ListEntriesCompanion(id: Value('t:l'), deleted: Value(true)),
        const ListEntriesCompanion(id: Value('u:l'), deleted: Value(true)),
        const TasksCompanion(id: Value('u'), title: Value('u neu')),
        const TasksCompanion(id: Value('v'), title: Value('v neu')),
        const TasksCompanion(id: Value('w'), title: Value('w')),
      ]);
      final backup = Backup(lines);
      final list = backup.elements.singleWhere((e) => e.name == 'Haus');
      final plan = await backup.plan(s.db, list, reset: false);
      expect(plan.missing, {Kind.lists: 1, Kind.tasks: 2});
      expect(plan.changed, 1);
      final before = await state(s);
      Future<Map<String, String>> tasks() async => {
        for (final t in await (s.db.select(
          s.db.tasks,
        )..where((t) => t.deleted.not())).get())
          t.id: t.title,
      };
      final change = await s.writeRows(plan.rows);
      expect(await tasks(), {
        't': 't', 't1': '', 'u': 'u neu', 'v': 'v neu', 'w': 'w', //
      });
      expect(
        {for (final (table, _) in change.touched) table},
        {'task_lists', 'tasks', 'targets', 'list_entries'},
      );
      expect(change.touched.map((r) => r.$2), isNot(contains('m')));
      await change.undo();
      expect((await tasks()).keys, ['u', 'v', 'w']);
      expect(before, isNotEmpty);

      final all = await backup.plan(s.db, list, reset: true);
      await s.writeRows(all.rows);
      expect(await tasks(), {
        't': 't', 't1': '', 'u': 'u', 'v': 'v neu', 'w': 'w', //
      });
    });
  });

  test('the export writes readable files when something changed', () async {
    final h = await Harness.create();
    // At noon, an hour later is still the same day.
    final store = h.store, now = DateTime.now().copyWith(hour: 12);
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Haus')),
      const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
      const ActivityMetricsCompanion(
        id: Value('run:distance'),
        activityId: Value('run'),
        metricId: Value('distance'),
      ),
    ]);
    await h.settled();
    final id = await h.add(
      'Keller',
      lists: {'l'},
      more: const TasksCompanion(
        due: Value('2026-12-31'),
        priority: Value(3),
        estimate: Value(5400),
        notes: Value('Zuerst\nRegal'),
      ),
    );
    await h.add('Kisten', parent: id);
    final done = await h.add('Müll', lists: {'l'});
    await h.tasks.close(h.task(done));
    h.container.listen(measuresProvider, (_, _) {});
    await h.settled();
    await h.container
        .read(trackingActions)
        .saveEntry(
          activityId: 'run',
          at: DateTime(2026, 3, 2, 7, 30),
          sets: [
            {'distance': 8000},
          ],
          note: 'früh',
        );
    await autoExport(store, now: now);
    expect(dir.listSync(), isEmpty, reason: 'nobody asked for it');

    await store.setLocal('exportDir', dir.path);
    await store.setLocal('exportFormats', 'md csv json');
    await autoExport(store, now: now);
    File file(String name) => File('${dir.path}/FitTODO/$name');
    final tasks = await file('Tasks.md').readAsString();
    expect(
      tasks,
      contains(
        '## Haus\n\n'
        '- [ ] Keller ⏫ 📅 2026-12-31\n'
        '    Zuerst\n'
        '    Regal\n'
        '    - [ ] Kisten\n',
      ),
    );
    expect(tasks, isNot(contains('Müll')));
    expect(
      await file('Tagebuch/2026-03.md').readAsString(),
      allOf(
        contains('# März 2026\n\n## Montag, 2. März\n'),
        contains('- 07:30 Laufen: 8 km (früh)\n'),
      ),
    );
    final month = '${now.year}-${'${now.month}'.padLeft(2, '0')}';
    expect(
      await file('Tagebuch/$month.md').readAsString(),
      contains('- [x] Müll (Haus)\n'),
    );
    expect(
      await file('Tasks.csv').readAsString(),
      contains('Keller;offen;Haus;;;3;;;;2026-12-31;90;'),
    );
    expect(await file('Einträge.csv').readAsString(), contains('Laufen'));
    final json = jsonDecode(await file('fittodo.json').readAsString()) as Map;
    expect((json['tasks'] as List).length, 3);

    // Without a change nothing is written, before its time neither.
    await file('Tasks.md').delete();
    await autoExport(store, now: now.add(const Duration(days: 1)));
    expect(file('Tasks.md').existsSync(), false);
    await h.add('Neu');
    await autoExport(store, now: now.add(const Duration(days: 1, hours: 1)));
    expect(file('Tasks.md').existsSync(), false);
    final old = file('Tagebuch/2026-03.md').lastModifiedSync();
    await autoExport(store, now: now.add(const Duration(days: 2)));
    expect(await file('Tasks.md').readAsString(), contains('- [ ] Neu'));
    expect(file('Tagebuch/2026-03.md').lastModifiedSync(), old);

    await store.setLocal('exportDir', '${dir.path}/weg');
    await h.add('Noch einer');
    await autoExport(store, now: now.add(const Duration(days: 4)));
    expect(await store.local('exportError'), 'Kein Zugriff auf den Ordner');
    expect(Directory('${dir.path}/weg').existsSync(), false);
  });
}
