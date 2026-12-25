import 'dart:convert';
import 'dart:io';

import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/quick_tasks.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/sync.dart';
import 'package:fittodo/data/sync_runner.dart';
import 'package:fittodo/platform/background.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

void main() {
  late Directory dir;
  final day = DateTime(2026, 12, 24, 12);

  setUpAll(() => initializeDateFormatting('de'));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fittodo');
    addTearDown(() => dir.delete(recursive: true));
  });

  /// As in the app, where something always listens to the data.
  Future<Harness> create({String? today}) async {
    final h = await Harness.create(today: today);
    await reload(h.container);
    return h;
  }

  Future<File> put(String name, Object content, {DateTime? at}) async {
    final file = await File('${dir.path}/$name').create(recursive: true);
    await file.writeAsBytes(
      content is String ? utf8.encode(content) : content as List<int>,
    );
    await file.setLastModified(at ?? day);
    return file;
  }

  Future<int> take(Harness h) async {
    final count = await h.container.read(inbox).take(dir.path);
    await h.settled();
    return count;
  }

  List<String> titles(Harness h) => [for (final t in h.tree.tasks) t.title];

  test('every line becomes a task with the full short syntax', () async {
    // Read a day later, so "tomorrow" is today.
    final h = await create(today: '2026-12-25');
    await h.store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Büro')),
    ]);
    final file = await put(
      'Eingang/notiz.txt',
      '- Müll rausbringen @morgen 18:00 p2\r\n\r\n'
          'Steuer abgeben !31.12. #Büro ~2h\r\nWäsche *täglich\np1\n',
    );
    expect(await take(h), 4);
    expect(file.existsSync(), false);
    Task task(String title) =>
        h.tree.byId.values.firstWhere((t) => t.title == title);
    final waste = task('Müll rausbringen'), tax = task('Steuer abgeben');
    expect((waste.plannedStart, waste.priority), ('2026-12-25T18:00', 2));
    expect(h.tree.remindersOf(waste), hasLength(1));
    expect((tax.due, tax.estimate), ('2026-12-31', 7200));
    expect(h.tree.entriesOf(tax).single.listId, 'l');
    expect(task('Wäsche').isTemplate, true);
    expect(waste.sort, lessThan(tax.sort));
    expect(titles(h), contains('p1'), reason: 'nothing gets lost');
  });

  test('two devices make one task, and what was done with it stays', () async {
    final a = await create(), b = await create();
    Future<void> sync() async {
      for (final h in [a, b, a]) {
        await FolderSync(h.store, dir.path).run();
        await h.settled();
      }
    }

    await put('eingang/x.txt', 'Milch\nMilch\nBrot');
    expect(await take(a), 3);
    final milk = a.tree.tasks.firstWhere((t) => t.title == 'Milch');
    await a.tasks.close(milk);
    await a.tasks.update(
      a.tree.tasks.firstWhere((t) => t.title == 'Brot'),
      const TasksCompanion(title: Value('Vollkornbrot')),
    );
    await a.settled();
    // The other device was offline and still has the file.
    await put('eingang/x.txt', 'Milch\nMilch\nBrot');
    expect(await take(b), 3);
    await sync();
    for (final h in [a, b]) {
      expect(h.tree.tasks, hasLength(3));
      expect(titles(h), contains('Vollkornbrot'));
      expect(h.task(milk.id).status, Status.done);
    }

    // Read again although the tasks are known by now.
    await put(
      'eingang/x.sync-conflict-20261224-120000-ABCDEFG.txt',
      'Milch\nMilch\nBrot',
    );
    expect(await take(b), 0);
    expect(dir.listSync().last, isA<Directory>());
    expect(Directory('${dir.path}/eingang').listSync(), isEmpty);
  });

  test('the same line counts again in a later file', () async {
    final h = await create();
    await put('eingang/auto.txt', 'Blumen gießen');
    expect(await take(h), 1);
    final first = h.tree.tasks.single;
    final later = DateTime.now().add(const Duration(days: 7));
    await put('eingang/auto.txt', 'Blumen gießen', at: later);
    expect(await take(h), 0, reason: 'the first one is still open');
    await h.tasks.close(first);
    await put('eingang/auto.txt', 'Blumen gießen', at: later);
    expect(await take(h), 1);
    expect(h.tree.tasks.where((t) => t.status == Status.open), hasLength(1));

    await h.store.write([
      for (final t in h.tree.tasks)
        TasksCompanion(id: Value(t.id), deleted: const Value(true)),
    ]);
    await h.settled();
    await put('eingang/auto.txt', 'Blumen gießen');
    expect(await take(h), 0, reason: 'older than the deletion');
    expect(titles(h), isEmpty);
  });

  test('a file named like a profile belongs to it', () async {
    final h = await create();
    await h.store.write([
      const ProfilesCompanion(id: Value('w'), name: Value('Arbeit')),
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Büro'),
        profile: Value('w'),
      ),
    ]);
    await h.settled();
    await put('eingang/arbeit.md', 'Bericht #Büro');
    await put('eingang/rest.txt', 'Bericht #Büro');
    await take(h);
    expect(
      {for (final t in h.tree.tasks) t.title: t.profile},
      {'Bericht': 'w', 'Bericht #Büro': mainProfile},
    );
  });

  test('other files and those just being written stay', () async {
    final h = await create();
    await put('eingang/.syncthing.a.txt.tmp', 'A');
    await put('eingang/.a.txt', 'A');
    await put('eingang/bild.png', 'A');
    await put('notiz.txt', 'A');
    await put('eingang/neu.txt', 'A', at: DateTime.now());
    expect(await take(h), 0);
    expect(dir.listSync(recursive: true).whereType<File>(), hasLength(5));
  });

  test('texts of PowerShell and old programs are readable', () {
    expect(decodeText(utf8.encode('\uFEFFMüll')), 'Müll');
    expect(decodeText([0xFF, 0xFE, 0x4D, 0, 0xFC, 0, 0x6C, 0]), 'Mül');
    expect(decodeText(latin1.encode('Müll')), 'Müll');
  });

  test('the open app and the background both read the folder', () async {
    final h = await create();
    await put('eingang/a.txt', 'Aus der App');
    h.container.listen(syncProvider, (_, _) {});
    await h.container.read(syncProvider.notifier).setFolder(dir.path);
    await h.settled();
    expect(titles(h), ['Aus der App']);
    expect(h.container.read(syncProvider).error, null);

    h.container.listen(recurrence, (_, _) {});
    await put('eingang/b.txt', 'Im Hintergrund');
    await runAlone(h.container, 'sync');
    expect(titles(h), contains('Im Hintergrund'));
    // Already on its way to the others.
    final other = await create();
    await FolderSync(other.store, dir.path).run();
    await other.settled();
    expect(titles(other), hasLength(2));
  });
}
