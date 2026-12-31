import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/spaces.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// One device of a person: its database, the private folder of that person,
/// and whether it has the shared one.
class Phone {
  Phone(this.store, this.home, this.shared);
  final Store store;
  final String home;
  final String? shared;

  Db get db => store.db;

  Future<void> sync() async {
    await FolderSync(store, home, maxFiles: 5).run();
    if (shared case final path?) {
      await SpaceSync(store, 's', path, maxFiles: 5).run();
    }
  }

  Future<Task?> task(String id) =>
      (db.select(db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  Future<List<String>> open() async => [
    for (final t
        in await (db.select(db.tasks)
              ..where((t) => t.deleted.not())
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get())
      t.id,
  ];
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  var now = DateTime(2026, 1, 1);
  setUp(() async {
    now = DateTime(2026, 1, 1);
    dir = await Directory.systemTemp.createTemp('fittodo_spaces');
    for (final f in ['a', 'b', 's']) {
      await Directory(p.join(dir.path, f)).create();
    }
  });
  tearDown(() => dir.delete(recursive: true));

  Future<Phone> phone(String person, {bool joined = true}) async {
    final store = await Store.open(Db(NativeDatabase.memory()), now: () => now);
    addTearDown(store.db.close);
    final shared = p.join(dir.path, 's');
    if (joined) await store.setLocal(spaceDir('s'), shared);
    return Phone(store, p.join(dir.path, person), joined ? shared : null);
  }

  /// Several rounds, so that everything has passed through every folder.
  Future<void> exchange(List<Phone> phones) async {
    for (var i = 0; i < 3; i++) {
      for (final x in phones) {
        now = now.add(const Duration(seconds: 1));
        await x.sync();
      }
    }
  }

  const root = FoldersCompanion(id: Value('s'), space: Value('s'));
  Future<Change> write(Phone x, List<Insertable> rows) {
    now = now.add(const Duration(seconds: 1));
    return x.store.write(rows);
  }

  TaskListsCompanion list(String id, {String? folder, String? parent}) =>
      TaskListsCompanion(
        id: Value(id),
        name: Value(id),
        folderId: Value(folder),
        parentId: Value(parent),
      );
  TasksCompanion task(String id, {String? parent}) =>
      TasksCompanion(id: Value(id), title: Value(id), parentId: Value(parent));
  ListEntriesCompanion entry(String task, String list, {bool gone = false}) =>
      ListEntriesCompanion(
        id: Value('$task:$list'),
        taskId: Value(task),
        listId: Value(list),
        deleted: Value(gone),
      );

  /// Everything in the shared folder as text.
  Future<String> outside() async => [
    await for (final f in Directory(
      p.join(dir.path, 's'),
    ).list(recursive: true))
      if (f is File && f.path.endsWith('.jsonl')) await f.readAsString(),
  ].join('\n');

  test('shares a folder with its lists and tasks, and nothing else', () async {
    final a = await phone('a'), b = await phone('b');
    await write(a, [
      const FoldersCompanion(id: Value('s'), name: Value('Haushalt')),
      list('in', folder: 's'),
      list('below', parent: 'in'),
      list('secretlist'),
      task('one'),
      task('part', parent: 'one'),
      task('two'),
      task('secrettask'),
      entry('one', 'in'),
      entry('one', 'secretlist'),
      entry('two', 'below'),
      const TagsCompanion(id: Value('secrettag'), name: Value('secrettag')),
      const TaggingsCompanion(
        id: Value('one:secrettag'),
        owner: Value('one'),
        tagId: Value('secrettag'),
      ),
      const RemindersCompanion(id: Value('secretring'), taskId: Value('one')),
      const TasksCompanion(id: Value('one'), inToday: Value(true)),
      const YieldsCompanion(
        id: Value('one:secretgold:'),
        owner: Value('one'),
        account: Value('secretgold'),
        amount: Value(3),
      ),
    ]);
    await write(a, [root]);
    await write(b, [root]);
    await exchange([a, b]);
    expect(await b.open(), ['one', 'part', 'two']);
    expect((await b.db.select(b.db.folders).getSingle()).name, 'Haushalt');
    expect((await b.task('one'))!.inToday, isFalse);
    expect([
      for (final e in await b.db.select(b.db.listEntries).get()) e.id,
    ], unorderedEquals(['one:in', 'two:below']));
    expect(await outside(), isNot(contains('secret')));
    expect(await outside(), isNot(contains('in_today')));

    // Both ways, field by field.
    await write(a, [
      const TasksCompanion(id: Value('one'), title: Value('Putzen')),
    ]);
    await write(b, [
      const TasksCompanion(id: Value('one'), priority: Value(3)),
      task('new'),
      entry('new', 'in'),
    ]);
    await exchange([a, b]);
    for (final x in [a, b]) {
      final t = (await x.task('one'))!;
      expect((t.title, t.priority), ('Putzen', 3));
      expect(await x.open(), containsAll(['new']));
    }
  });

  test('devices without the shared folder see and change it too', () async {
    final a = await phone('a'), tablet = await phone('a', joined: false);
    final b = await phone('b');
    await write(a, [root, list('in', folder: 's')]);
    await write(b, [root]);
    await exchange([a, tablet, b]);
    await write(b, [task('t'), entry('t', 'in')]);
    await exchange([b, a, tablet]);
    expect((await tablet.task('t'))!.space, 's');
    await write(tablet, [
      const TasksCompanion(id: Value('t'), title: Value('Vom Tablet')),
      task('u'),
      entry('u', 'in'),
    ]);
    await exchange([tablet, a, b]);
    expect((await b.task('t'))!.title, 'Vom Tablet');
    expect(await b.open(), ['t', 'u']);
  });

  test('a task that is taken out stays here and goes for the others', () async {
    final a = await phone('a'), second = await phone('a');
    final b = await phone('b');
    await write(a, [
      root,
      list('in', folder: 's'),
      task('t'),
      entry('t', 'in'),
    ]);
    await write(b, [root]);
    await exchange([a, second, b]);
    final out = await write(a, [entry('t', 'in', gone: true)]);
    // Whoever hears of it first must not delete it for the others.
    await exchange([a, b, second]);
    expect(await b.open(), isEmpty);
    expect(await a.open(), ['t']);
    expect(await second.open(), ['t']);
    expect((await second.task('t'))!.space, isNull);

    // Later changes stay private.
    await write(a, [
      const TasksCompanion(id: Value('t'), title: Value('geheim')),
    ]);
    await exchange([a, second, b]);
    expect((await second.task('t'))!.title, 'geheim');
    expect(await outside(), isNot(contains('geheim')));

    await out.undo();
    await exchange([a, second, b]);
    expect((await b.task('t'))!.deleted, isFalse);
    expect(await b.open(), ['t']);
  });

  test('a device without the folder can take something out', () async {
    final a = await phone('a'), tablet = await phone('a', joined: false);
    final b = await phone('b');
    await write(a, [
      root,
      list('in', folder: 's'),
      task('t'),
      entry('t', 'in'),
    ]);
    await write(b, [root]);
    await exchange([a, tablet, b]);
    await write(tablet, [entry('t', 'in', gone: true)]);
    await exchange([tablet, a, b]);
    expect(await b.open(), isEmpty);
    expect(await a.open(), ['t']);
    expect(await tablet.open(), ['t']);
  });

  test('deleting counts for everybody and can be undone', () async {
    final a = await phone('a'), b = await phone('b');
    await write(a, [
      root,
      list('in', folder: 's'),
      task('t'),
      entry('t', 'in'),
    ]);
    await write(b, [root]);
    await exchange([a, b]);
    final gone = await write(b, [
      const TasksCompanion(id: Value('t'), deleted: Value(true)),
    ]);
    await exchange([a, b]);
    expect(await a.open(), isEmpty);
    await gone.undo();
    await exchange([a, b]);
    expect(await a.open(), ['t']);
  });

  test('a whole profile is shared, but not what is private in it', () async {
    final a = await phone('a'), b = await phone('b');
    const own = Value('s');
    await write(a, [
      const ProfilesCompanion(id: own, name: Value('WG')),
      const TaskListsCompanion(id: Value('l'), profile: own),
      const TasksCompanion(id: Value('t'), profile: own, title: Value('t')),
      task('part', parent: 't'),
      const ViewsCompanion(id: Value('v'), profile: own, name: Value('v')),
      const FoldersCompanion(id: Value('f'), name: Value('f'), profiles: own),
      const AccountsCompanion(
        id: Value('gold'),
        name: Value('Gold'),
        profiles: own,
        space: own,
      ),
      const AccountsCompanion(
        id: Value('secretskill'),
        name: Value('secretskill'),
        profiles: own,
      ),
      const YieldsCompanion(
        id: Value('t:gold:'),
        owner: Value('t'),
        account: Value('gold'),
        amount: Value(5),
      ),
      const YieldsCompanion(
        id: Value('t:secretskill:'),
        owner: Value('t'),
        account: Value('secretskill'),
      ),
    ]);
    await write(a, [const ProfilesCompanion(id: own, space: own)]);
    await write(b, [const ProfilesCompanion(id: own, space: own)]);
    await exchange([a, b]);
    expect(await b.open(), ['part', 't']);
    expect((await b.task('t'))!.profile, 's');
    expect((await b.db.select(b.db.views).getSingle()).profile, 's');
    expect((await b.db.select(b.db.folders).getSingle()).profiles, 's');
    expect((await b.db.select(b.db.accounts).getSingle()).name, 'Gold');
    expect((await b.db.select(b.db.yields).getSingle()).amount, 5);
    expect(await outside(), isNot(contains('secret')));
  });

  test('nothing outside of the space can be reached from it', () async {
    final a = await phone('a');
    await write(a, [
      root,
      task('mine'),
      const AccountsCompanion(id: Value('gold'), name: Value('Gold')),
    ]);
    String line(String table, String id, Map<String, Object?> f) => jsonEncode({
      't': table,
      'id': id,
      'f': f,
      'm': {'*': a.store.clock.stamp(now.millisecondsSinceEpoch, 9)},
    });
    await Directory(p.join(dir.path, 's', 'evil')).create();
    final name = '${a.store.clock.stamp(0).substring(0, 12)}evildev1.jsonl';
    await File(p.join(dir.path, 's', 'evil', name)).writeAsString(
      FolderSync.encode([
        line('tasks', 'mine', {'title': 'x', 'deleted': 1}),
        line('accounts', 'gold', {'name': 'x'}),
        line('bookings', 'b', {'account': 'gold', 'amount': 99}),
        line('settings', 'dayStart', {'value': '5'}),
        line('profiles', 'main', {'deleted': 1}),
        line('yields', 'mine:gold:', {'owner': 'mine', 'account': 'gold'}),
        line('tasks', 'ok', {'title': 'ok', 'profile': 'elsewhere'}),
      ]),
    );
    await a.sync();
    expect((await a.task('mine'))!.title, 'mine');
    expect(await a.open(), ['mine', 'ok']);
    expect((await a.task('ok'))!.profile, mainProfile);
    expect((await a.db.select(a.db.accounts).getSingle()).name, 'Gold');
    expect(await a.db.select(a.db.bookings).get(), isEmpty);
    expect(await a.db.select(a.db.settings).get(), isEmpty);
    expect(await a.db.select(a.db.yields).get(), isEmpty);
    expect((await a.db.select(a.db.profiles).getSingle()).deleted, isFalse);
  });

  test('a clock far ahead does not take the own one along', () async {
    final a = await phone('a'), b = await phone('b');
    await write(a, [root, list('in', folder: 's')]);
    await write(b, [root]);
    await exchange([a, b]);
    final real = now;
    now = now.add(const Duration(days: 400));
    await write(b, [task('t'), entry('t', 'in')]);
    await SpaceSync(b.store, 's', b.shared!).push();
    now = real;
    await expectLater(a.sync(), throwsA(isA<FutureClockException>()));
    expect(
      a.store.clock.last.compareTo(
        a.store.clock.stamp(
          real.add(const Duration(days: 1)).millisecondsSinceEpoch,
        ),
      ),
      lessThan(0),
    );
    // Once it is that late, it counts.
    now = real.add(const Duration(days: 400));
    await a.sync();
    expect(await a.open(), ['t']);
  });

  test('an old backup leaves alone what is shared', () async {
    final a = await phone('a'), b = await phone('b');
    await write(a, [
      root,
      list('in', folder: 's'),
      task('t'),
      entry('t', 'in'),
      task('mine'),
    ]);
    await write(b, [root]);
    await exchange([a, b]);
    final backup = await a.store.snapshot();
    await write(a, [
      const SettingsCompanion(id: Value('me:s'), value: Value('anna')),
      const SettingsCompanion(id: Value('theme'), value: Value('x')),
    ]);
    await write(b, [
      const TasksCompanion(id: Value('t'), title: Value('neu')),
      task('later'),
      entry('later', 'in'),
    ]);
    await write(a, [
      const TasksCompanion(id: Value('mine'), title: Value('neu')),
    ]);
    await exchange([a, b]);
    await a.store.restore(backup);
    await exchange([a, b]);
    expect((await a.task('mine'))!.title, 'mine');
    for (final x in [a, b]) {
      expect((await x.task('t'))!.title, 'neu');
      expect(await x.open(), containsAll(['later']));
    }
    final settings = await a.store.db.select(a.store.db.settings).get();
    expect(
      [
        for (final s in settings)
          if (!s.deleted) s.id,
      ],
      ['me:s'],
    );

    // Unless everybody should go back.
    await a.store.restore(backup, shared: true);
    await exchange([a, b]);
    for (final x in [a, b]) {
      expect((await x.task('t'))!.title, 't');
      expect((await x.task('t'))!.space, 's');
      expect(await x.open(), isNot(contains('later')));
    }

    // On a new phone it becomes private.
    final fresh = await phone('c', joined: false);
    await fresh.store.restore(backup);
    expect((await fresh.task('t'))!.space, '-s');
  });

  test('random changes converge for two people with two devices', () async {
    for (var seed = 0; seed < 6; seed++) {
      final random = Random(seed);
      final phones = [
        await phone('a'), await phone('a', joined: false), //
        await phone('b'), await phone('b'),
      ];
      await write(phones[0], [root, list('in', folder: 's'), list('own')]);
      await write(phones[2], [root]);
      await exchange(phones);
      for (var step = 0; step < 100; step++) {
        now = now.add(Duration(seconds: random.nextInt(60)));
        final x = phones[random.nextInt(4)], id = 't${random.nextInt(5)}';
        switch (random.nextInt(7)) {
          case 0 || 1:
            await x.sync();
          case 2:
            final undo = await x.store.write([entry(id, 'in')]);
            if (random.nextInt(4) == 0) await undo.undo();
          case 3:
            await x.store.write([entry(id, 'in', gone: true)]);
          case 4:
            await x.store.write([
              TasksCompanion(id: Value(id), deleted: Value(random.nextBool())),
            ]);
          default:
            await x.store.write([
              TasksCompanion(
                id: Value(id),
                title: Value('$seed-$step'),
                priority: Value(random.nextInt(4)),
              ),
            ]);
        }
      }
      for (var i = 0; i < 3; i++) {
        await exchange(phones);
      }
      Future<String> all(Phone x) async =>
          ((await x.store.snapshot()).map(jsonEncode).toList()..sort()).join(
            '\n',
          );
      expect(await all(phones[1]), await all(phones[0]), reason: 'a $seed');
      expect(await all(phones[3]), await all(phones[2]), reason: 'b $seed');
      // What both people have in the space is equal.
      Future<Map<String, String>> shared(Phone x) async => {
        for (final t in await x.db.select(x.db.tasks).get())
          if (t.space == 's' && !t.deleted) t.id: '${t.title} ${t.priority}',
      };
      final one = await shared(phones[0]), two = await shared(phones[2]);
      for (final id in one.keys.toSet().intersection(two.keys.toSet())) {
        expect(one[id], two[id], reason: '$seed $id');
      }
      for (final f in ['a', 'b', 's']) {
        await Directory(p.join(dir.path, f)).delete(recursive: true);
        await Directory(p.join(dir.path, f)).create();
      }
    }
  });
}
