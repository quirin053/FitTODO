import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import 'db.dart';
import 'folder.dart';
import 'providers.dart';
import 'spaces.dart';
import 'store.dart';
import 'sync.dart';
import 'tree.dart';

/// Shown to the user as it is.
class SharingException implements Exception {
  const SharingException(this.message);
  final String message;
}

/// A folder or profile that is shared, as this device knows it.
typedef Space = ({
  String id,
  String name,
  bool isProfile,
  Pays pays,

  /// Null on a device that only hears of it from the own others.
  String? path,

  /// Null until a name was entered.
  Person? me,
  List<Person> people,
});

final _pathsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.like('space:%')))
      .watch()
      .map((rows) => {for (final r in rows) r.key.substring(6): r.value});
});

/// All shared folders and profiles by id.
final spacesProvider = Provider<Map<String, Space>>((ref) {
  final paths = ref.watch(_pathsProvider).value ?? const {};
  final people = ref.watch(peopleProvider).value ?? const {};
  final settings = ref.watch(settingsProvider).value ?? const {};
  Space space(String id, String name, Pays pays, {required bool isProfile}) => (
    id: id,
    name: name,
    isProfile: isProfile,
    pays: pays,
    path: paths[id],
    me: people[settings['me:$id']],
    people: [
      for (final x in people.values)
        if (x.space == id) x,
    ],
  );
  return {
    for (final x in ref.watch(treeProvider).profiles)
      if (x.space == x.id) x.id: space(x.id, x.name, x.pays, isProfile: true),
    for (final f in ref.watch(foldersProvider).value ?? <ItemFolder>[])
      if (f.space == f.id) f.id: space(f.id, f.name, f.pays, isProfile: false),
  };
});

final sharing = Provider(Sharing.new);

/// Starts, joins and ends spaces.
class Sharing {
  Sharing(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);
  Tree get tree => ref.read(treeProvider);

  /// The same name in a space is the same person, on whatever device it was
  /// entered.
  static String personId(String space, String name) => const Uuid().v5(
    Namespace.url.value,
    '$space/${name.trim().toLowerCase()}',
  );

  /// Told apart by most people, in this order and on light and dark.
  static const colors = [
    0xFF257DE0, 0xFFE76624, 0xFF00A888, 0xFFD28E05, //
    0xFFE24D8B, 0xFF0AAC23, 0xFF7A5CE8, 0xFFDC3C3D,
  ];

  /// The first color that nobody of [people] has. Of [others] only the number
  /// is known.
  static int _color(List<Person> people, int others) {
    final used = {for (final p in people) p.color};
    final order = [
      for (var i = 0; i < colors.length; i++)
        colors[(i + others) % colors.length],
    ];
    return order.firstWhere((c) => !used.contains(c), orElse: () => order[0]);
  }

  static SettingsCompanion _me(String space, String person) =>
      SettingsCompanion(id: Value('me:$space'), value: Value(person));

  /// How much everybody would see: lists, and tasks with all their parts.
  Future<({int lists, int tasks})> extent(
    String id, {
    required bool isProfile,
  }) {
    final lists = [
      for (final l in tree.lists)
        if (isProfile ? tree.home(l.profile) == id : _top(l).folderId == id)
          l.id,
    ];
    return store.db
        .customSelect(
          '''
WITH RECURSIVE inside(id) AS (
  SELECT t.id FROM tasks t WHERE ${isProfile ? 't.profile = ?1' : '''
EXISTS (SELECT 1 FROM list_entries e WHERE e.task_id = t.id AND e.deleted = 0
  AND e.list_id IN (SELECT value FROM json_each(?1)))'''}
  UNION SELECT t.id FROM tasks t JOIN inside ON t.parent_id = inside.id
)
SELECT COUNT(*) n FROM inside JOIN tasks t ON t.id = inside.id
WHERE t.deleted = 0''',
          variables: [Variable(isProfile ? id : jsonEncode(lists))],
        )
        .getSingle()
        .then((r) => (lists: lists.length, tasks: r.read<int>('n')));
  }

  TaskList _top(TaskList l) {
    final byId = {for (final x in tree.lists) x.id: x}, seen = <String>{};
    while (seen.add(l.id)) {
      l = byId[l.parentId] ?? l;
    }
    return l;
  }

  /// Fails if the folder at [path] already serves something else.
  Future<void> _check(String path) async {
    final own = await store.local('syncDir');
    if (own != null &&
        (p.equals(own, path) ||
            p.isWithin(own, path) ||
            p.isWithin(path, own))) {
      throw const SharingException(
        'Das ist dein privater Sync-Ordner. Nimm einen eigenen Ordner, '
        'den du mit den anderen teilst.',
      );
    }
    final used = await store.spaces.joined();
    if (used.values.any((other) => p.equals(other, path))) {
      throw const SharingException('In diesem Ordner ist schon etwas geteilt');
    }
    if (!await Folder(path).exists()) {
      throw const SharingException('Kein Zugriff auf den Ordner');
    }
  }

  Future<void> _mark(
    Folder folder,
    String id, {
    required bool isProfile,
    required String name,
  }) async {
    for (final sub in await folder.folders()) {
      if ((await folder.files(sub)).any((f) => f.endsWith('.jsonl'))) {
        throw const SharingException(
          'Der Ordner wird schon von FitTODO genutzt',
        );
      }
    }
    try {
      await SpaceSync.mark(folder, (
        id: id,
        kind: isProfile ? 'profiles' : 'folders',
        name: name,
      ));
    } on FileSystemException {
      throw const SharingException('In den Ordner lässt sich nichts schreiben');
    }
  }

  /// Exchanges a [space] through another folder from now on, or on another own
  /// device for the first time.
  Future<void> relocate(Space space, String path) async {
    if (space.path case final old? when p.equals(old, path)) return;
    await _check(path);
    final folder = Folder(path), found = await SpaceSync.read(folder);
    if (found == null) {
      await _mark(
        folder,
        space.id,
        isProfile: space.isProfile,
        name: space.name,
      );
    } else if (found.id != space.id) {
      throw SharingException('In diesem Ordner ist „${found.name}“ geteilt');
    }
    await store.setLocal(spaceDir(space.id), path);
  }

  /// Shares the folder or profile [id] through the empty folder at [path].
  Future<void> share(
    String id, {
    required bool isProfile,
    required String path,
    required String name,
  }) async {
    await _check(path);
    final folder = Folder(path);
    if (await SpaceSync.read(folder) != null) {
      throw const SharingException(
        'In diesem Ordner ist schon etwas geteilt. Tritt ihm bei, statt '
        'etwas Neues zu teilen.',
      );
    }
    final title = isProfile
        ? tree.profiles.firstWhere((x) => x.id == id).name
        : (ref.read(foldersProvider).value ?? <ItemFolder>[])
              .firstWhere((f) => f.id == id)
              .name;
    await _mark(folder, id, isProfile: isProfile, name: title);
    await store.setLocal(spaceDir(id), path);
    await store.write([
      if (isProfile)
        ProfilesCompanion(id: Value(id), space: Value(id))
      else
        FoldersCompanion(id: Value(id), space: Value(id)),
    ]);
    await introduce(id, name);
  }

  /// What the folder at [path] shares and who takes part so far, with the id
  /// of each name.
  Future<(SpaceFile, Map<String, String>)> look(String path) async {
    await _check(path);
    final folder = Folder(path), space = await SpaceSync.read(folder);
    if (space == null) {
      throw const SharingException(
        'Hier ist noch nichts geteilt. Hat Syncthing den Ordner schon '
        'vollständig übertragen?',
      );
    }
    final names = <String, (String, String)>{};
    for (final sub in await folder.folders()) {
      for (final file in await folder.files(sub)) {
        if (!file.endsWith('.jsonl')) continue;
        try {
          await for (final line in folder.lines('$sub/$file')) {
            if (!line.startsWith('{"t":"people"')) continue;
            final json = jsonDecode(line) as Json;
            final id = json['id']! as String;
            final name = (json['f']! as Map)['name'] as String?;
            final stamp = Store.stampIn(jsonEncode(json['m']), 'name');
            if (name == null || stamp.compareTo(names[id]?.$2 ?? '') < 0) {
              continue;
            }
            names[id] = (name, stamp);
          }
        } on FormatException {
          continue; // still on its way
        } on FileSystemException {
          continue;
        }
      }
    }
    return (
      space,
      {
        for (final MapEntry(key: id, value: (name, _))
            in names.entries.sortedBy((e) => e.value.$1.toLowerCase()))
          name: id,
      },
    );
  }

  /// Takes part in [space]. On another own device it is known already, then
  /// only the folder was missing.
  Future<void> join(SpaceFile space, String path, String name) async {
    final id = space.id, isProfile = space.kind == 'profiles';
    final (_, names) = await look(path);
    await store.setLocal(spaceDir(id), path);
    if (!(await store.spaces.roots()).contains(id)) {
      await store.write([
        SettingsCompanion(
          id: Value('since:$id'),
          value: Value('${DateTime.now().millisecondsSinceEpoch}'),
        ),
      ]);
      final old = await store.spaces.elements(leftFrom(id));
      // Barely newer than before, so whatever the others did since wins.
      await store.writeRows(auto: true, [
        for (final (table, item) in old)
          (table, {'id': item, 'space': id, 'deleted': 0}),
      ]);
      await store.write([
        if (isProfile)
          ProfilesCompanion(id: Value(id), space: Value(id))
        else
          FoldersCompanion(
            id: Value(id),
            space: Value(id),
            profiles: Value(ref.read(profileProvider)),
          ),
      ]);
    }
    await introduce(id, name, names);
  }

  /// Makes the user the person of that [name] in space [id]. Others that are
  /// not here yet may be [known] from its folder.
  Future<void> introduce(
    String id,
    String name, [
    Map<String, String> known = const {},
  ]) async {
    final people = await (store.db.select(
      store.db.people,
    )..where((x) => x.space.equals(id))).get();
    // Somebody who was renamed since keeps the id of the first name.
    final same = {...known, for (final x in people) x.name: x.id}.entries
        .firstWhereOrNull(
          (e) => e.key.toLowerCase() == name.trim().toLowerCase(),
        );
    await store.write([
      if (same == null)
        PeopleCompanion(
          id: Value(personId(id, name)),
          space: Value(id),
          name: Value(name.trim()),
          color: Value(
            _color(people, people.isEmpty ? known.length : people.length),
          ),
        ),
      if (same != null)
        // Back again. The rest of a person not here yet comes by itself.
        PeopleCompanion(
          id: Value(same.value),
          space: Value(id),
          leftAt: const Value(null),
        ),
      _me(id, same?.value ?? personId(id, name)),
      if (await _setting('since:$id') == null)
        SettingsCompanion(
          id: Value('since:$id'),
          value: Value('${DateTime.now().millisecondsSinceEpoch}'),
        ),
    ]);
  }

  /// Only this person leaves, on all own devices. What was shared becomes
  /// private or, unless it should be [keep]t, goes.
  Future<void> leave(String id, {required bool keep}) async {
    final path = (await store.spaces.joined())[id], me = tree.roles.me(id);
    if (path != null && me != null) {
      await store.write([
        PeopleCompanion(
          id: Value(me),
          leftAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      ]);
      try {
        await SpaceSync(store, id, path).run();
      } on Exception catch (e) {
        // The others do not get to know, leaving works all the same.
        await store.log('Verlassen nicht mitgeteilt: $e');
      }
    }
    await store.setLocal(spaceDir(id), null);
    await store.spaces.clear(id);
    final gone = {...await store.spaces.elements(id, deleted: true)};
    await store.writeRows(auto: true, [
      for (final (table, item) in await store.spaces.elements(id))
        (
          table,
          // Joining again brings back only what went with this.
          gone.contains((table, item))
              ? {'id': item, 'space': null}
              : {'id': item, 'space': leftFrom(id), if (!keep) 'deleted': 1},
        ),
    ]);
  }

  /// Everybody loses it. The device goes on writing, the others have to learn
  /// of it.
  Future<Change> deleteForAll(String id) async => store.writeRows([
    for (final (table, item) in await store.spaces.elements(id))
      if (table != 'people') (table, {'id': item, 'deleted': 1}),
  ]);

  /// Gives [accounts] and [rewards] of a shared profile to everybody. What the
  /// user has on the accounts comes along as one sum if [keep], otherwise the
  /// user begins at zero like all others.
  ///
  /// The currencies that a reward costs always go with it.
  Future<Change> open(
    String space, {
    Set<String> accounts = const {},
    Set<String> rewards = const {},
    required bool keep,
  }) async {
    final db = store.db, now = DateTime.now().millisecondsSinceEpoch;
    final costs =
        await (db.select(db.prices)..where(
              (p) =>
                  p.rewardId.isIn(rewards) &
                  p.deleted.not() &
                  p.amount.isBiggerThanValue(0),
            ))
            .get();
    final all = {
      for (final id in {...accounts, for (final p in costs) p.account})
        if (tree.accounts[id]?.space != space) id,
    };
    return store.write([
      for (final id in all) ...[
        AccountsCompanion(
          id: Value(id),
          space: Value(space),
          profiles: Value(
            {...tree.accounts[id]!.profiles.split(' '), space}.join(' '),
          ),
        ),
        if (!keep)
          if (await _balance(id) case final sum when sum != 0)
            BookingsCompanion(
              id: Value('open:$id:$now'),
              source: Value('open:$id:$now'),
              account: Value(id),
              amount: Value(-sum),
              at: Value(now),
              note: const Value('Beim Teilen bei null begonnen'),
            ),
        SettingsCompanion(id: Value('shared:$id'), value: Value('$now')),
      ],
      for (final id in rewards)
        RewardsCompanion(id: Value(id), space: Value(space)),
    ]);
  }

  Future<double> _balance(String account) => store.db
      .customSelect(
        'SELECT TOTAL(amount) amount FROM bookings '
        'WHERE account = ? AND deleted = 0',
        variables: [Variable(account)],
      )
      .getSingle()
      .then((r) => r.read('amount'));

  /// Makes a shared account or reward private again, the others lose it.
  Future<Change> close(String table, String id) => store.writeRows([
    (table, {'id': id, 'space': null}),
  ]);

  /// Takes back what the others know about tracked time.
  Future<void> hideTime(Space space) async {
    final told =
        await (store.db.select(store.db.involvements)..where(
              (i) =>
                  i.personId.equals(space.me?.id ?? '') & i.seconds.isNotNull(),
            ))
            .get();
    await store.write([
      for (final i in told)
        InvolvementsCompanion(id: Value(i.id), seconds: const Value(null)),
    ]);
  }

  Future<String?> _setting(String key) async => (await (store.db.select(
    store.db.settings,
  )..where((s) => s.id.equals(key))).getSingleOrNull())?.value;

  Future<Change> rename(Person x, String name) =>
      store.write([PeopleCompanion(id: Value(x.id), name: Value(name.trim()))]);
}

/// One run over the folders of all spaces. Returns the number of new files and
/// what went wrong by space.
Future<(int, Map<String, String>)> syncSpaces(Store store) async {
  var count = 0;
  final errors = <String, String>{};
  for (final MapEntry(key: id, value: path)
      in (await store.spaces.joined()).entries) {
    // Left on another own device.
    if (await store.spaces.isLeft(id)) {
      await store.setLocal(spaceDir(id), null);
      await store.spaces.clear(id);
      continue;
    }
    try {
      count += await SpaceSync(store, id, path).run();
    } on FileSystemException {
      errors[id] = 'Kein Zugriff auf den geteilten Ordner';
    } on NewerVersionException {
      errors[id] = 'Jemand nutzt eine neuere App-Version';
    } on FutureClockException catch (e) {
      errors[id] = '$e';
    }
  }
  return (count, errors);
}
