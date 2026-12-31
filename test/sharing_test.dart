import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/folder.dart';
import 'package:fittodo/data/news.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/sharing.dart';
import 'package:fittodo/data/sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('fittodo_wg'));
  tearDown(() => dir.delete(recursive: true));

  Future<Harness> person() async {
    final h = await Harness.create();
    h.container
      ..listen(spacesProvider, (_, _) {})
      ..listen(foldersProvider, (_, _) {});
    return h;
  }

  Future<void> exchange(List<Harness> all) async {
    for (var i = 0; i < 2; i++) {
      for (final h in all) {
        expect((await syncSpaces(h.store)).$2, isEmpty);
        await h.settled();
      }
    }
  }

  /// Anna has shared a folder with one list and one task.
  Future<Harness> anna() async {
    final a = await person();
    await a.store.write([
      const FoldersCompanion(id: Value('f'), name: Value('Haushalt')),
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Putzen'),
        folderId: Value('f'),
      ),
    ]);
    await a.settled();
    await a.add('Bad', lists: {'l'});
    final share = a.container.read(sharing);
    expect(await share.extent('f', isProfile: false), (lists: 1, tasks: 1));
    await share.share('f', isProfile: false, path: dir.path, name: 'Anna');
    await exchange([a]);
    return a;
  }

  Future<Harness> ben({String name = 'Ben'}) async {
    final b = await person(), share = b.container.read(sharing);
    final (space, people) = await share.look(dir.path);
    expect(space.name, 'Haushalt');
    expect(people.keys, contains('Anna'));
    await share.join(space, dir.path, name);
    await exchange([b]);
    return b;
  }

  Space space(Harness h) => h.container.read(spacesProvider)['f']!;

  test('sharing, joining and who takes part', () async {
    final a = await anna(), b = await ben();
    await exchange([a, b]);
    expect(b.tree.lists.single.name, 'Putzen');
    expect(b.tree.tasks.single.title, 'Bad');
    for (final h in [a, b]) {
      expect(space(h).name, 'Haushalt');
      expect([for (final x in space(h).people) x.name], ['Anna', 'Ben']);
    }
    expect((space(a).me?.name, space(b).me?.name), ('Anna', 'Ben'));
    // The same name on a second phone is the same person.
    final second = await ben(name: ' ben');
    await exchange([a, b, second]);
    expect(space(a).people, hasLength(2));
    expect(space(second).me?.id, space(b).me?.id);
    // The history says whose device it was.
    final device = deviceNameProvider(b.store.clock.device);
    a.container.listen(device, (_, _) {});
    await a.settled();
    expect(a.container.read(device), startsWith('Ben'));
  });

  test('leaving is private and joining again deletes nothing', () async {
    final a = await anna(), b = await ben();
    await exchange([a, b]);
    final lost = await a.add('Alt', lists: {'l'});
    await exchange([a, b]);
    await b.tasks.delete(b.task(lost));
    await b.settled();
    await exchange([b, a]);

    await b.container.read(sharing).leave('f', keep: false);
    await b.settled();
    expect(b.tree.tasks, isEmpty);
    expect(b.tree.lists, isEmpty);
    expect(b.container.read(spacesProvider), isEmpty);
    await exchange([a, b]);
    expect([for (final t in a.tree.tasks) t.title], ['Bad']);
    Set<String> left(Harness h) => {
      for (final x in h.tree.people.values)
        if (x.leftAt != null) x.name,
    };
    expect(left(a), {'Ben'});
    expect(
      [for (final x in a.tree.peopleFor(a.tree.tasks.single)) x.name],
      ['Anna'],
    );

    final (again, _) = await b.container.read(sharing).look(dir.path);
    await b.container.read(sharing).join(again, dir.path, 'Ben');
    await exchange([b, a, b]);
    for (final h in [a, b]) {
      expect([for (final t in h.tree.tasks) t.title], ['Bad']);
      expect(h.tree.lists, hasLength(1));
      expect(left(h), isEmpty);
      expect({for (final x in h.tree.people.values) x.name}, {'Anna', 'Ben'});
    }
  });

  test('leaving can keep a private copy', () async {
    final a = await anna(), b = await ben();
    await exchange([a, b]);
    await b.container.read(sharing).leave('f', keep: true);
    await b.settled();
    await b.tasks.update(
      b.tree.tasks.single,
      const TasksCompanion(title: Value('Nur bei Ben')),
    );
    await exchange([a, b]);
    expect(a.tree.tasks.single.title, 'Bad');
    expect(b.tree.tasks.single.title, 'Nur bei Ben');
  });

  test('deleting for all reaches the others and can be undone', () async {
    final a = await anna(), b = await ben();
    await exchange([a, b]);
    final gone = await a.container.read(sharing).deleteForAll('f');
    await exchange([a, b]);
    expect(b.tree.tasks, isEmpty);
    expect(b.container.read(spacesProvider), isEmpty);
    final desk = b.container.read(newsroom);
    expect(
      [for (final n in await desk.read()) (n.title, desk.describe(n))],
      [('Haushalt', 'Für alle gelöscht von Anna')],
    );
    await gone.undo();
    await exchange([a, b]);
    expect(b.tree.tasks.single.title, 'Bad');
  });

  test('a moved folder gets everything again', () async {
    final a = await anna();
    final other = await Directory(p.join(dir.path, 'neu')).create();
    final share = a.container.read(sharing);
    await share.relocate(space(a), other.path);
    await exchange([a]);
    expect((await SpaceSync.read(Folder(other.path)))?.id, 'f');
    final b = await person();
    final (found, _) = await b.container.read(sharing).look(other.path);
    await b.container.read(sharing).join(found, other.path, 'Ben');
    await exchange([b]);
    expect(b.tree.tasks.single.title, 'Bad');
  });

  test('wrong folders are refused', () async {
    final a = await anna(),
        b = await person(),
        share = b.container.read(sharing);
    Matcher fails(String text) => throwsA(
      isA<SharingException>().having((e) => e.message, 'text', contains(text)),
    );
    await b.store.setLocal('syncDir', dir.path);
    expect(share.look(dir.path), fails('privater'));
    await pumpEventQueue();
    await b.store.setLocal('syncDir', null);
    final empty = await Directory(p.join(dir.path, 'x')).create();
    await expectLater(share.look(empty.path), fails('noch nichts'));
    await a.store.write([const FoldersCompanion(id: Value('g'))]);
    await expectLater(
      a.container
          .read(sharing)
          .share('g', isProfile: false, path: dir.path, name: 'Anna'),
      fails('schon'),
    );
    expect(await SpaceSync.read(Folder(dir.path)), isNotNull);
  });
}
