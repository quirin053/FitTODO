import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/clock.dart';
import 'db.dart';
import 'store.dart';

// A space is a folder of lists or a whole profile that several people share.
// It has the id of that folder or profile and its own Syncthing folder. What
// is not named here never gets into that, and is never taken from it.

/// What the others see of an element.
const _elements = <String, Set<String>>{
  'profiles': {'name', 'icon', 'color', 'defaults_id', 'pays'},
  'folders': {'kind', 'name', 'icon', 'color', 'sort', 'pays'},
  'task_lists': {
    'name', 'icon', 'color', 'parent_id', 'sort', 'defaults_id', 'folder_id', //
  },
  'views': {'name', 'icon', 'color', 'filter', 'sort'},
  'tags': {'name', 'color'},
  'accounts': {
    'kind', 'name', 'icon', 'color', 'sort', 'credit', 'pooled', 'stand_in', //
    'folder_id',
  },
  'rewards': {
    'name', 'icon', 'color', 'sort', 'factor', 'surcharge', 'cool_days', //
    'stock', 'seconds', 'folder_id',
  },
  'people': {'name', 'color', 'left_at'},
  'tasks': {
    'title', 'notes', 'parent_id', 'sort', 'priority', 'status', 'closed_at', //
    'start', 'planned_start', 'planned_end', 'due', 'auto_complete',
    'estimate', 'xp', 'xp_part', 'pays', 'listed', 'is_template', 'rrule',
    'repeat_from', 'after_done', 'backlog', 'paused_until', 'label',
    'template_id', 'occurrence',
  },
};

/// Rows between two elements. They belong to a space if both of them do.
typedef _Part = ({Set<String> columns, List<(String, String)> ends});

const _parts = <String, _Part>{
  'list_entries': (
    columns: {'task_id', 'list_id', 'sort'},
    ends: [('task_id', 'tasks'), ('list_id', 'task_lists')],
  ),
  'task_parents': (
    columns: {'task_id', 'parent_id'},
    ends: [('task_id', 'tasks'), ('parent_id', 'tasks')],
  ),
  'taggings': (
    columns: {'owner', 'tag_id'},
    ends: [('owner', 'tasks'), ('tag_id', 'tags')],
  ),
  'yields': (
    columns: {'owner', 'account', 'amount'},
    ends: [('owner', 'tasks'), ('account', 'accounts')],
  ),
  'prices': (
    columns: {
      'reward_id', 'account', 'amount', 'factor', 'surcharge', 'cool_days', //
    },
    ends: [('reward_id', 'rewards'), ('account', 'accounts')],
  ),
  'involvements': (
    columns: {'task_id', 'person_id', 'assigned', 'done_at', 'seconds'},
    ends: [('task_id', 'tasks'), ('person_id', 'people')],
  ),
  // The experience of a whole profile has no account of its own.
  'shared_bookings': (
    columns: {'person_id', 'account', 'amount', 'at', 'note'},
    ends: [('person_id', 'people')],
  ),
  'shared_purchases': (
    columns: {'person_id', 'reward_id', 'at', 'used_at'},
    ends: [('person_id', 'people'), ('reward_id', 'rewards')],
  ),
};

/// A column of a row that a merge has changed, and its space before that.
typedef Changed = ({String table, String id, Set<String> fields, String? from});

/// Somebody's clock is so far ahead that taking its changes would take along
/// the own one.
class FutureClockException implements Exception {
  FutureClockException(this.device);
  final String device;

  @override
  String toString() => 'Die Uhr eines anderen Geräts geht vor';
}

/// Null for what is private, also if it once was not.
String? spaceIn(String? column) =>
    column?.startsWith('-') ?? true ? null : column;

/// Marks what was in [space] until that was left. Only there it can go back to
/// by itself.
String leftFrom(String space) => '-$space';

/// Local key of the folder in which this device exchanges a space.
String spaceDir(String space) => 'space:$space';

/// What belongs to which space, and what of it goes out and comes in.
class Spaces {
  const Spaces(this.db);
  final Db db;

  Future<List<QueryRow>> _query(String sql, [List<Object?> values = const []]) {
    return db
        .customSelect(sql, variables: [for (final v in values) Variable(v)])
        .get();
  }

  /// Spaces whose folder this device knows, with its path.
  Future<Map<String, String>> joined() async => {
    for (final r in await _query(
      "SELECT key, value FROM locals WHERE key LIKE 'space:%'",
    ))
      r.read<String>('key').substring(6): r.read('value'),
  };

  Future<Set<String>> _roots(String table) async => {
    for (final r in await _query('SELECT id FROM $table WHERE space = id'))
      r.read('id'),
  };

  Future<Set<String>> roots() async => {
    ...await _roots('folders'),
    ...await _roots('profiles'),
  };

  Future<bool> isLeft(String space) async => [
    for (final table in const ['folders', 'profiles'])
      ...await _query('SELECT 1 FROM $table WHERE id = ? AND space = ?', [
        space,
        leftFrom(space),
      ]),
  ].isNotEmpty;

  /// Table and id of everything that is shared in these [spaces].
  Future<Set<(String, String)>> members(Set<String> spaces) async => {
    if (spaces.isNotEmpty)
      for (final table in [..._elements.keys, ..._parts.keys])
        for (final r in await _query(
          'SELECT x.id FROM $table x WHERE ${_spaceOf(table)} IN '
          '(${List.filled(spaces.length, '?').join(', ')})',
          [...spaces],
        ))
          (table, r.read('id')),
  };

  /// Every element of [space], or of what was left of it.
  Future<List<(String, String)>> elements(
    String space, {
    bool? deleted,
  }) async => [
    for (final table in _elements.keys)
      for (final r in await _query(
        'SELECT id FROM $table WHERE space = ?1 AND (?2 IS NULL OR deleted = ?2)',
        [space, if (deleted == null) null else deleted ? 1 : 0],
      ))
        (table, r.read('id')),
  ];

  // Which space

  /// Rows that have to change their space after [changed] was written here:
  /// everything in a shared folder or profile, with what is below it.
  ///
  /// What was deleted stays where it was, so that the others learn of it.
  Future<List<(String, Json)>> misplaced(Iterable<Changed> changed) async {
    final folders = await _roots('folders'),
        profiles = await _roots('profiles');
    final touched = <String, Set<String>>{};
    for (final c in changed) {
      (touched[c.table] ??= {}).add(c.id);
    }
    if (folders.isEmpty &&
        profiles.isEmpty &&
        !changed.any((c) => spaceIn(c.from) != null)) {
      return const [];
    }
    final result = <(String, Json)>[];
    void put(String table, String id, String? now, String? wanted) {
      if (spaceIn(now) != wanted) {
        result.add((table, {'id': id, 'space': wanted}));
      }
    }

    // All of a profile that has just been shared, or no longer is.
    final whole = [
      for (final c in changed)
        if (c.table == 'profiles' && c.fields.contains('space')) c.id,
    ];
    for (final table in const ['folders', 'views']) {
      final column = table == 'views' ? 'profile' : 'profiles';
      for (final r in await _query(
        'SELECT id, space, $column home FROM $table WHERE deleted = 0 '
        'AND (id IN (SELECT value FROM json_each(?1)) '
        'OR $column IN (SELECT value FROM json_each(?2)))',
        [_json(touched[table]), _json(whole)],
      )) {
        final id = r.read<String>('id'), home = r.read<String>('home');
        if (folders.contains(id)) continue;
        put(table, id, r.read('space'), profiles.contains(home) ? home : null);
      }
    }

    final lists = {
      for (final r in await _query(
        'SELECT id, parent_id, folder_id, profile, defaults_id, space, deleted '
        'FROM task_lists',
      ))
        r.read<String>('id'): r.data,
    };
    String? listSpace(String id) {
      final seen = <String>{};
      var l = lists[id]!;
      while (seen.add(l['id']! as String)) {
        final above = lists[l['parent_id']];
        if (above == null || above['deleted'] == 1) break;
        l = above;
      }
      final profile = l['profile'], folder = l['folder_id'];
      return profiles.contains(profile)
          ? profile! as String
          : folders.contains(folder)
          ? folder! as String
          : null;
    }

    final spaces = <String, String?>{}, moved = <String>{};
    for (final MapEntry(key: id, value: l) in lists.entries) {
      final now = l['space'] as String?;
      spaces[id] = l['deleted'] == 1 ? null : listSpace(id);
      if (l['deleted'] == 1) continue;
      if (spaceIn(now) != spaces[id]) {
        put('task_lists', id, now, spaces[id]);
        moved.add(id);
      }
    }
    final templates = {
      for (final l in lists.values)
        if (l['deleted'] == 0) l['defaults_id']: spaces[l['id']],
    };

    final tasks = await _query(
      '''
WITH RECURSIVE some(id) AS (
  SELECT value FROM json_each(?1)
  UNION SELECT task_id FROM list_entries
    WHERE id IN (SELECT value FROM json_each(?2))
    OR deleted = 0 AND list_id IN (SELECT value FROM json_each(?3))
  UNION SELECT id FROM tasks WHERE profile IN (SELECT value FROM json_each(?4))
  UNION SELECT t.id FROM tasks t JOIN some ON t.parent_id = some.id
)
SELECT t.id, t.parent_id, t.profile, t.space,
  (SELECT p.space FROM tasks p WHERE p.id = t.parent_id AND p.deleted = 0) above,
  EXISTS (SELECT 1 FROM tasks p WHERE p.id = t.parent_id AND p.deleted = 0) part,
  (SELECT json_group_array(e.list_id) FROM list_entries e
    WHERE e.task_id = t.id AND e.deleted = 0) lists
FROM some JOIN tasks t ON t.id = some.id WHERE t.deleted = 0''',
      [
        _json([
          ...?touched['tasks'],
          for (final id in {...moved, ...?touched['task_lists']})
            ?lists[id]?['defaults_id'],
        ]),
        _json(touched['list_entries']),
        _json(moved),
        _json(whole),
      ],
    );
    final byId = {for (final t in tasks) t.read<String>('id'): t};
    final wanted = <String, String?>{};
    String? taskSpace(QueryRow t, Set<String> seen) {
      final id = t.read<String>('id'), now = spaceIn(t.read('space'));
      if (wanted.containsKey(id)) return wanted[id];
      final String? space;
      if (t.read<int>('part') == 1 && seen.add(id)) {
        final parent = byId[t.read<String>('parent_id')];
        space = parent == null
            ? spaceIn(t.read('above'))
            : taskSpace(parent, seen);
      } else if (profiles.contains(t.read<String>('profile'))) {
        space = t.read('profile');
      } else {
        final own = {
          for (final l in jsonDecode(t.read('lists')) as List) ?spaces[l],
          ?templates[id],
        };
        space = own.contains(now) ? now : own.firstOrNull;
      }
      return wanted[id] = space;
    }

    for (final t in tasks) {
      put('tasks', t.read('id'), t.read('space'), taskSpace(t, {}));
    }
    return result;
  }

  static String standInId(String space, String kind, String name) =>
      const Uuid().v5(
        Namespace.url.value,
        '$space/$kind/${name.toLowerCase()}',
      );

  /// What tasks in a shared folder bring has to mean something to everybody,
  /// but the own currencies and skills are nobody's business. So they give
  /// their name to one of the folder.
  ///
  /// Returns what has to be written after [changed].
  Future<List<(String, Json)>> standIns(Iterable<Changed> changed) async {
    final tasks = [
      for (final c in changed)
        if (c.table == 'tasks' && c.fields.contains('space')) c.id,
    ];
    final yields = [
      for (final c in changed)
        if (c.table == 'yields') c.id,
    ];
    if (tasks.isEmpty && yields.isEmpty) return const [];
    final result = <(String, Json)>[], made = <String>{};
    for (final r in await _query(
      '''
SELECT y.id, y.owner, y.amount, a.kind, a.name, a.icon, a.color, f.profiles,
  t.space FROM yields y
JOIN tasks t ON t.id = y.owner
JOIN folders f ON f.id = t.space AND f.space = f.id
JOIN accounts a ON a.id = y.account
WHERE y.deleted = 0 AND a.space IS NOT t.space
  AND (y.id IN (SELECT value FROM json_each(?1))
    OR t.id IN (SELECT value FROM json_each(?2)))''',
      [_json(yields), _json(tasks)],
    )) {
      final space = r.read<String>('space'), owner = r.read<String>('owner');
      final id = standInId(space, r.read('kind'), r.read('name'));
      if (made.add(id)) {
        final there = await _query(
          'SELECT deleted FROM accounts WHERE id = ?',
          [id],
        );
        if (there.isEmpty) {
          result.add((
            'accounts',
            {
              'id': id,
              'stand_in': 1,
              'space': space,
              for (final c in const [
                'kind', 'name', 'icon', 'color', 'profiles', //
              ])
                c: r.data[c],
            },
          ));
        } else if (there.single.read<int>('deleted') == 1) {
          result.add(('accounts', {'id': id, 'deleted': 0}));
        }
      }
      result
        ..add(('yields', {'id': r.read<String>('id'), 'deleted': 1}))
        ..add((
          'yields',
          {
            'id': '$owner:$id:',
            'owner': owner,
            'account': id,
            'amount': r.data['amount'],
            'deleted': 0,
          },
        ));
    }
    return result;
  }

  // Outwards

  /// Remembers for the folders of their spaces what has [changed], no matter
  /// where. Whatever left its space is deleted for the others, unless it left
  /// together with the whole space.
  Future<void> note(Iterable<Changed> changed) async {
    final joined = await this.joined();
    if (joined.isEmpty) return;
    db.notifyUpdates({const TableUpdate('space_outbox')});
    final known = _json(joined.keys);
    final fresh = <String, Set<String>>{}, other = <String, Set<String>>{};
    for (final c in changed) {
      final columns = _elements[c.table] ?? _parts[c.table]?.columns;
      if (columns == null) continue;
      if (c.fields.contains('space')) {
        (fresh[c.table] ??= {}).add(c.id);
        if (joined.containsKey(c.from)) await _tell(c);
      }
      if (c.fields.contains('deleted') || c.fields.any(columns.contains)) {
        (other[c.table] ??= {}).add(c.id);
      }
    }
    Future<void> add(String table, String where, Iterable<String> ids) =>
        db.customStatement(
          'INSERT OR REPLACE INTO space_outbox (space, kind, item) '
          "SELECT ${_spaceOf(table)} own, '$table', x.id FROM $table x "
          'WHERE $where IN (SELECT value FROM json_each(?1)) '
          'AND own IN (SELECT value FROM json_each(?2))',
          [_json(ids), known],
        );
    for (final MapEntry(key: table, value: ids) in other.entries) {
      await add(table, 'x.id', ids);
    }
    for (final MapEntry(key: table, value: ids) in fresh.entries) {
      await add(table, 'x.id', ids);
      for (final MapEntry(key: part, value: p) in _parts.entries) {
        for (final (column, end) in p.ends) {
          if (end == table) await add(part, 'x.$column', ids);
        }
      }
    }
  }

  Future<void> _tell(Changed c) async {
    final row = await _query(
      'SELECT space, meta FROM ${c.table} WHERE id = ?',
      [c.id],
    ).then((rows) => rows.single);
    if (row.read<String?>('space')?.startsWith('-') ?? false) {
      return db.customStatement(
        'DELETE FROM space_outbox WHERE space = ? AND kind = ? AND item = ?',
        [c.from, c.table, c.id],
      );
    }
    await db.customStatement(
      'INSERT OR REPLACE INTO space_outbox (space, kind, item, line) '
      'VALUES (?, ?, ?, ?)',
      [
        c.from,
        c.table,
        c.id,
        jsonEncode({
          't': c.table,
          'id': c.id,
          'f': {'deleted': 1},
          'm': {'deleted': Store.stampIn(row.read('meta'), 'space')},
        }),
      ],
    );
  }

  /// SQL for the space of a row [x], null if its ends are not in the same one.
  static String _spaceOf(String table) => switch (_parts[table]?.ends) {
    null => 'x.space',
    final ends =>
      '(SELECT CASE WHEN COUNT(*) = ${ends.length} AND MIN(s) = MAX(s) '
          "AND MIN(s) NOT LIKE '-%' THEN MIN(s) END FROM (${_ends(ends)}))",
  };

  static String _ends(List<(String, String)> ends) => [
    for (final (column, table) in ends)
      'SELECT space s FROM $table WHERE id = x.$column AND space IS NOT NULL',
  ].join(' UNION ALL ');

  /// One line as it goes to the others, null if nobody ever set anything.
  static String? _line(String space, String table, Json row) {
    final columns = _elements[table] ?? _parts[table]!.columns;
    final meta = row['meta']! as String;
    final values = <String, Object?>{}, stamps = <String, String>{};
    for (final c in [...columns, 'deleted']) {
      // Everybody has their own order of folders.
      if (c == 'sort' && row['id'] == space) continue;
      final stamp = Store.stampIn(meta, c);
      if (stamp.isEmpty) continue;
      values[c] = row[c];
      stamps[c] = stamp;
    }
    if (values.isEmpty) return null;
    return jsonEncode({'t': table, 'id': row['id'], 'f': values, 'm': stamps});
  }

  /// Everything in [space], a page at a time.
  Stream<List<String>> pages(String space) async* {
    for (final table in [..._elements.keys, ..._parts.keys]) {
      for (var last = 0, more = true; more;) {
        final rows = await _query(
          'SELECT x.rowid AS nr, x.* FROM $table x '
          'WHERE x.rowid > ?1 AND ${_spaceOf(table)} = ?2 '
          'ORDER BY x.rowid LIMIT 1000',
          [last, space],
        );
        more = rows.length == 1000;
        if (rows.isEmpty) continue;
        last = rows.last.read('nr');
        final lines = [for (final r in rows) ?_line(space, table, r.data)];
        if (lines.isNotEmpty) yield lines;
      }
    }
  }

  /// What waits for the folder of [space], up to which number in the outbox.
  Future<(List<String>, int)> pending(String space) async {
    final waiting = await (db.select(
      db.spaceOutbox,
    )..where((o) => o.space.equals(space))).get();
    final ids = <String, List<String>>{};
    for (final o in waiting) {
      if (o.line == null) (ids[o.kind] ??= []).add(o.item);
    }
    final lines = [
      for (final o in waiting) ?o.line,
      for (final table in [..._elements.keys, ..._parts.keys])
        if (ids[table] case final some?)
          for (final r in await _query(
            'SELECT x.* FROM $table x WHERE x.id IN '
            '(SELECT value FROM json_each(?1)) AND ${_spaceOf(table)} = ?2',
            [_json(some), space],
          ))
            ?_line(space, table, r.data),
    ];
    return (lines, waiting.fold(0, (last, o) => max(last, o.seq)));
  }

  Future<void> clear(String space, [int? upTo]) =>
      (db.delete(db.spaceOutbox)..where(
            (o) => upTo == null
                ? o.space.equals(space)
                : o.space.equals(space) & o.seq.isSmallerOrEqualValue(upTo),
          ))
          .go();

  // Inwards

  /// The part of [lines] from the folder of [space] that may be merged, with
  /// what only counts here added to new elements. Nothing outside of the space
  /// can be reached with them.
  Future<List<Json>> admit(
    String space,
    List<Json> lines, {
    required Clock clock,
  }) async {
    final latest = clock.stamp(clock.now + 86400000);
    final known = <String, List<Json>>{};
    for (final l in lines) {
      final table = l['t']! as String, info = db.synced[table];
      final values = (l['f']! as Map).cast<String, Object?>();
      if (info == null || !values.keys.every(info.columnsByName.containsKey)) {
        throw NewerVersionException();
      }
      final stamps = (l['m']! as Map).cast<String, String>();
      for (final s in stamps.values) {
        if (s.compareTo(latest) > 0) {
          throw FutureClockException(s.substring(12));
        }
      }
      final columns = _elements[table] ?? _parts[table]?.columns;
      if (columns == null) continue;
      if (table == 'profiles' && l['id'] != space) continue;
      (known[table] ??= []).add({
        ...l,
        'f': {
          for (final MapEntry(:key, :value) in values.entries)
            if (key == 'deleted' || columns.contains(key)) key: value,
        },
        'm': stamps,
      });
    }

    final home = await _homeOf(space);
    final result = <Json>[];
    // Elements of this file, which are not in the database yet.
    final taken = <String, Set<String>>{};
    for (final table in _elements.keys) {
      final some = known[table];
      if (some == null) continue;
      final present = await _spacesOf(
        table,
        some.map((l) => l['id']! as String),
      );
      for (final l in some) {
        final id = l['id']! as String, now = present[id];
        // The private one with this id has nothing to do with it.
        if (present.containsKey(id) && now != space && now != leftFrom(space)) {
          continue;
        }
        (taken[table] ??= {}).add(id);
        result.add(l);
        if (now == space) continue;
        final info = db.synced[table]!.columnsByName;
        final own = {
          'space': space,
          if (id != space)
            for (final c in const ['profile', 'profiles'])
              if (info.containsKey(c)) c: home,
        };
        result.add({
          't': table,
          'id': id,
          'f': now == null ? own : {'space': space},
          // Anything that a person has chosen here wins.
          'm': {'*': now == null ? clock.stamp(0) : clock.next()},
        });
      }
    }
    for (final MapEntry(key: table, value: part) in _parts.entries) {
      final some = known[table];
      if (some == null) continue;
      final foreign = <String>{};
      for (final (column, end) in part.ends) {
        final named = {
          for (final l in some)
            l['id']! as String: (l['f']! as Map)[column] as String?,
        };
        final present = await _spacesOf(end, named.values.nonNulls);
        for (final MapEntry(key: id, value: other) in named.entries) {
          if (other == null) continue;
          if (present.containsKey(other) &&
              present[other] != space &&
              !(taken[end]?.contains(other) ?? false)) {
            foreign.add(id);
          }
        }
      }
      result.addAll(some.where((l) => !foreign.contains(l['id'])));
    }
    return result;
  }

  Future<Map<String, String?>> _spacesOf(
    String table,
    Iterable<String> ids,
  ) async => {
    for (final r in await _query(
      'SELECT id, space FROM $table '
      'WHERE id IN (SELECT value FROM json_each(?))',
      [_json(ids)],
    ))
      r.read<String>('id'): r.read('space'),
  };

  /// The profile that new elements of [space] belong to here.
  Future<String> _homeOf(String space) async {
    final folder = await _query('SELECT profiles FROM folders WHERE id = ?', [
      space,
    ]).then((rows) => rows.firstOrNull);
    return folder?.read<String>('profiles').split(' ').first ?? space;
  }

  static String _json(Iterable<Object?>? values) =>
      jsonEncode([...?values?.nonNulls]);
}
