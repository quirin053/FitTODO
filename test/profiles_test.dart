import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/data/tree.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Harness h;

  Tree here() => h.container.read(hereProvider);
  Set<String> shown() => {for (final t in here().tasks) t.title};
  Future<void> show(String profile) async {
    await h.store.setLocal('profile', profile);
    await h.settled();
  }

  setUp(() async {
    h = await Harness.create(today: '2026-12-24');
    h.container
      ..listen(hereProvider, (_, _) {})
      ..listen(balancesProvider, (_, _) {})
      ..listen(activitiesProvider, (_, _) {})
      ..listen(totalLevelProvider, (_, _) {});
    await h.store.write([
      const ProfilesCompanion(id: Value('job'), name: Value('Arbeit')),
    ]);
    await h.settled();
  });

  test('an old database is the main profile without any change', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    Db open() => Db(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    const owned = [
      ('tasks', 'profile'),
      ('task_lists', 'profile'),
      ('views', 'profile'),
      ('activities', 'profiles'),
      ('accounts', 'profiles'),
      ('rewards', 'profiles'),
    ];
    final old = await Store.open(open());
    await old.write([
      const TasksCompanion(id: Value('t'), title: Value('Alt')),
      const TaskListsCompanion(id: Value('l'), name: Value('Liste')),
      const ViewsCompanion(id: Value('v'), name: Value('Ansicht')),
      const ActivitiesCompanion(id: Value('a'), name: Value('Laufen')),
      const AccountsCompanion(id: Value('s'), name: Value('Skill')),
      const RewardsCompanion(id: Value('r'), name: Value('Kino')),
    ]);
    await old.db.close();
    raw.execute('DROP TABLE profiles');
    for (final (table, column) in owned) {
      raw.execute('ALTER TABLE $table DROP COLUMN $column');
    }
    raw.execute('PRAGMA user_version = 6');
    final before = {
      for (final (table, _) in owned)
        table: {...raw.select('SELECT * FROM $table').single},
    };

    final db = open();
    addTearDown(db.close);
    await Store.open(db);
    for (final (table, column) in owned) {
      expect(raw.select('SELECT * FROM $table').single, {
        ...before[table]!,
        column: mainProfile,
      });
    }
    expect((await db.select(db.profiles).getSingle()).id, mainProfile);
  });

  test('tasks and lists only show in their own profile', () async {
    await h.add('Privat');
    await h.tasks.saveList(
      const TaskListsCompanion(name: Value('Privatliste')),
    );
    await show('job');
    expect(shown(), isEmpty);
    final id = await h.add('Bericht');
    await h.add('Zahlen', parent: id);
    await h.tasks.saveList(const TaskListsCompanion(name: Value('Projekt')));
    await h.settled();
    expect(shown(), {'Bericht', 'Zahlen'});
    expect(here().lists.map((l) => l.name), ['Projekt']);
    await show(mainProfile);
    expect(shown(), {'Privat'});
    expect(here().lists.map((l) => l.name), ['Privatliste']);
    // Whatever works in the background still sees all of them.
    expect(h.tree.tasks, hasLength(3));
  });

  test('a list takes everything in it to another profile and back', () async {
    await h.store.write([
      const TaskListsCompanion(id: Value('p')),
      const TaskListsCompanion(id: Value('sub'), parentId: Value('p')),
      const TaskListsCompanion(id: Value('other')),
    ]);
    await h.settled();
    final a = await h.add('a', lists: {'p', 'other'});
    final part = await h.add('teil', parent: a);
    await h.add('b', lists: {'sub'});
    await h.add('c', lists: {'other'});
    // Closed so long ago that it is no longer loaded.
    await h.store.write([
      const TasksCompanion(
        id: Value('alt'),
        title: Value('alt'),
        status: Value(Status.done),
        closedAt: Value(1),
      ),
      const ListEntriesCompanion(
        id: Value('alt:sub'),
        taskId: Value('alt'),
        listId: Value('sub'),
      ),
    ]);
    await h.settled();

    final list = h.tree.lists.firstWhere((l) => l.id == 'p');
    final change = await h.tasks.listToProfile(list, 'job');
    await h.settled();
    expect(shown(), {'c'});
    await show('job');
    expect(shown(), {'a', 'teil', 'b'});
    expect(here().lists.map((l) => l.id), {'p', 'sub'});
    // The list that stayed behind only waits.
    expect(here().listsOf(h.task(part)), {'p'});
    final old = await (h.store.db.select(
      h.store.db.tasks,
    )..where((t) => t.id.equals('alt'))).getSingle();
    expect(old.profile, 'job');

    await change.undo();
    await show(mainProfile);
    expect(shown(), {'a', 'teil', 'b', 'c'});
    expect(here().listsOf(h.task(a)), {'p', 'other'});
  });

  test('subtasks follow their parent and can leave it', () async {
    final a = await h.add('a'), b = await h.add('b', parent: a);
    await h.tasks.toProfile([h.task(b)], 'job');
    await h.settled();
    expect(shown(), {'a'});
    expect(h.task(b).parentId, isNull);
    await h.tasks.toProfile([h.task(a)], 'job');
    await h.tasks.setParents(h.task(b), [h.task(a)]);
    await h.settled();
    expect(h.tree.profileOf(h.task(b)), 'job');
    await h.tasks.toProfile([h.task(a), h.task(b)], mainProfile);
    await h.settled();
    expect(shown(), {'a', 'b'});
    expect(h.task(b).parentId, a, reason: 'moved together');
  });

  test('templates work for a profile that is not shown', () async {
    await show('job');
    await h.add(
      'Wochenbericht',
      more: const TasksCompanion(
        isTemplate: Value(true),
        rrule: Value('FREQ=DAILY'),
        repeatFrom: Value('2026-12-24'),
      ),
    );
    await show(mainProfile);
    await h.repeat();
    expect(shown(), isEmpty);
    final template = h.tree.templates.single;
    expect(h.tree.tasks.single.templateId, template.id);
    expect(h.tree.profileOf(h.tree.tasks.single), 'job');

    await h.tasks.toProfile([template], mainProfile);
    await h.settled();
    expect(shown(), {'Wochenbericht'}, reason: 'the open one goes along');
    expect(here().templates, hasLength(1));
    final trees = h.container.read(recurrence);
    expect(await trees.outdated(h.tree, h.tree.templates.single), isEmpty);
  });

  test('deleting a profile moves its content to the main one', () async {
    await show('job');
    final id = await h.add('Bericht');
    await h.store.write([
      const AccountsCompanion(
        id: Value('code'),
        kind: Value(AccountKind.skill),
        profiles: Value('job'),
      ),
    ]);
    await h.tasks.close(h.task(id));
    await h.settled();
    expect(h.container.read(totalLevelProvider).xp, 10);

    final change = await h.store.write([
      const ProfilesCompanion(id: Value('job'), deleted: Value(true)),
    ]);
    await h.settled();
    expect(h.container.read(profileProvider), mainProfile);
    expect(shown(), {'Bericht'});
    expect(here().ownAccounts.map((a) => a.id), ['code']);
    expect(h.container.read(totalLevelProvider).xp, 10);

    await change.undo();
    await h.settled();
    expect(h.container.read(profileProvider), 'job');
    await show(mainProfile);
    expect(shown(), isEmpty);
    expect(h.container.read(totalLevelProvider).xp, 0);
  });

  test('skills, currencies and activities are shared one by one', () async {
    await h.store.write([
      const AccountsCompanion(
        id: Value('code'),
        kind: Value(AccountKind.skill),
        profiles: Value('main job'),
      ),
      const AccountsCompanion(id: Value('fit'), kind: Value(AccountKind.skill)),
      const AccountsCompanion(id: Value('coin'), profiles: Value('job')),
      const ActivitiesCompanion(id: Value('run'), profiles: Value('main job')),
      const ActivitiesCompanion(id: Value('swim')),
      for (final (id, account, xp) in [
        ('b1', 'code', 30.0),
        ('b2', 'fit', 5.0),
      ])
        BookingsCompanion(
          id: Value(id),
          account: Value(account),
          amount: Value(xp),
        ),
    ]);
    await h.settled();
    List<String> accounts() => [for (final a in here().ownAccounts) a.id];
    List<String> activities() => [
      for (final a in h.container.read(ownActivitiesProvider)) a.id,
    ];
    expect(accounts(), unorderedEquals(['code', 'fit']));
    expect(activities(), unorderedEquals(['run', 'swim']));
    expect(h.container.read(totalLevelProvider).xp, 35);
    await show('job');
    expect(accounts(), unorderedEquals(['code', 'coin']));
    expect(activities(), ['run']);
    expect(h.container.read(totalLevelProvider).xp, 30);
  });
}
