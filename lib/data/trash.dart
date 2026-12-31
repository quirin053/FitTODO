import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/units.dart';
import 'db.dart';
import 'providers.dart';
import 'store.dart';

/// What can be found again after it was deleted, by the table it is in.
enum Kind {
  tasks('tasks', 'Tasks'),
  templates('tasks', 'Vorlagen'),
  lists('task_lists', 'Listen'),
  views('views', 'Ansichten'),
  activities('activities', 'Activities'),
  routines('routines', 'Routinen'),
  entries('entries', 'Einträge'),
  goals('goals', 'Goals'),
  rewards('rewards', 'Rewards'),
  accounts('accounts', 'Skills und Währungen'),
  levelGains('level_gains', 'Level-Up-Belohnungen'),
  tags('tags', 'Tags'),
  folders('folders', 'Ordner'),
  places('places', 'Orte'),
  breaks('breaks', 'Auszeiten'),
  profiles('profiles', 'Profile');

  const Kind(this.table, this.label);
  final String table, label;
}

/// Something deleted. What went with it is not listed by itself.
typedef Deleted = ({Kind kind, Json row, String name, int at, String device});

/// "Kochen: 5 Münzen" for a row of `level_gains`. [nameOf] gets a table and an
/// id.
String levelGainName(Json row, String? Function(String, Object?) nameOf) {
  final whose = row['kind'] == LevelKind.skills.name
      ? 'Jeder Skill'
      : 'Gesamtlevel';
  final amount = formatNumber((row['amount'] as num? ?? 1).toDouble());
  final what = row['account'] == null
      ? nameOf('rewards', row['reward_id'])
      : nameOf('accounts', row['account']);
  return '${nameOf('accounts', row['skill_id']) ?? whose}: '
      '$amount ${what ?? ''}';
}

/// When the row was deleted, and by which device. Deleting only sets a mark,
/// so the stamp of that column knows.
const _stamp = r'''COALESCE(meta ->> '$.deleted', meta ->> '$."*"')''';

String _stampOf(String alias) => _stamp.replaceAll('meta', '$alias.meta');

/// Parts of [task] that were deleted together with it or afterwards. Those that
/// were already gone before stay away.
const _below =
    '''
WITH RECURSIVE gone(id, stamp) AS (
  SELECT id, $_stamp FROM tasks WHERE id = ?1
  UNION
  SELECT t.id, COALESCE(t.meta ->> '\$.deleted', t.meta ->> '\$."*"')
  FROM gone g JOIN tasks t ON t.deleted = 1 AND (t.parent_id = g.id OR t.id IN
    (SELECT task_id FROM task_parents WHERE parent_id = g.id AND deleted = 0))
  WHERE COALESCE(t.meta ->> '\$.deleted', t.meta ->> '\$."*"') >= g.stamp
)
SELECT id FROM gone''';

Future<List<Deleted>> trashOf(Db db) async {
  final result = <Deleted>[];
  final activities = {
    for (final a in await db.select(db.activities).get()) a.id: a.name,
  };
  final names = {
    for (final a in await db.select(db.accounts).get()) a.id: a.name,
    for (final r in await db.select(db.rewards).get()) r.id: r.name,
  };
  for (final kind in Kind.values) {
    if (kind == Kind.templates) continue; // come with the tasks
    final rows = await db
        .customSelect(
          'SELECT x.*, ${_stampOf('x')} AS gone FROM ${kind.table} x '
          'WHERE x.deleted = 1 ${switch (kind) {
            Kind.tasks =>
            // Skipped occurrences never existed.
            'AND NOT (x.template_id IS NOT NULL AND x.since = 0) '
                // Neither did a draft that nobody filled in.
                "AND NOT (x.title = '' AND x.label = '' AND x.notes = '' "
                'AND NOT EXISTS (SELECT 1 FROM tasks c '
                'WHERE c.parent_id = x.id)) '
                'AND NOT EXISTS (SELECT 1 FROM tasks p WHERE p.id = x.parent_id '
                'AND p.deleted = 1 AND ${_stampOf('p')} <= ${_stampOf('x')})',
            // They live on in another entry.
            Kind.entries => 'AND x.merged_into IS NULL',
            _ => '',
          }} '
          // Not what the app did by itself.
          "AND gone >= '000000001' ORDER BY gone DESC",
        )
        .get();
    for (final r in rows) {
      final row = {...r.data}..remove('gone');
      final stamp = r.read<String>('gone');
      final own = switch (row['label']) {
        _ when kind == Kind.levelGains => levelGainName(
          row,
          (_, id) => names[id],
        ),
        final String label when label.isNotEmpty => label,
        _ => '${row['name'] ?? row['title'] ?? ''}',
      };
      result.add((
        kind: row['is_template'] == 1 ? Kind.templates : kind,
        row: row,
        name: own.isNotEmpty || kind != Kind.entries && kind != Kind.goals
            ? own
            : activities[row['activity_id']] ?? '',
        at: Clock.timeOf(stamp),
        device: stamp.substring(12),
      ));
    }
  }
  return result..sort((a, b) => b.at.compareTo(a.at));
}

final trashProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(storeProvider).db;
  return db
      .customSelect(
        "SELECT 'trash'",
        readsFrom: {for (final k in Kind.values) db.synced[k.table]!},
      )
      .watch()
      .asyncMap((_) => trashOf(db));
});

/// Brings [d] back with everything that was deleted together with it.
Future<Change> recover(Store store, Deleted d) async {
  final db = store.db, id = d.row['id']! as String;
  Future<List<String>> ids(String sql, [List<String> more = const []]) async =>
      [
        for (final r
            in await db
                .customSelect(
                  sql,
                  variables: [Variable(id), for (final m in more) Variable(m)],
                )
                .get())
          r.read('id'),
      ];
  final stamp = Store.stampIn(d.row['meta']! as String, 'deleted');
  // These were written in the same step: bookings just before, others after.
  const together =
      "deleted = 1 AND substr($_stamp, 13) = substr(?2, 13) "
      'AND $_stamp BETWEEN ?3 AND ?4';
  final near = [
    stamp,
    d.kind == Kind.entries ? store.clock.stamp(d.at - 2000) : stamp,
    store.clock.stamp(d.at + 60000),
  ];
  final parts = switch (d.kind) {
    Kind.tasks || Kind.templates => {'tasks': await ids(_below)},
    Kind.lists => {
      'list_entries': await ids(
        'SELECT id FROM list_entries WHERE list_id = ?1 AND $together',
        near,
      ),
    },
    Kind.routines => {
      'routine_steps': await ids(
        'SELECT id FROM routine_steps WHERE routine_id = ?1 AND $together',
        near,
      ),
    },
    Kind.entries => {
      'bookings': await ids(
        'SELECT id FROM bookings WHERE source = ?1 AND $together',
        near,
      ),
    },
    _ => const <String, List<String>>{},
  };
  // Its defaults went along. Nothing refers to those of a list any more.
  final defaults = switch (d.kind) {
    Kind.lists => await ids(
      "SELECT id FROM tasks WHERE is_template = 1 AND ?1 != '' "
      'AND parent_id IS NULL AND label = ?5 AND $together LIMIT 1',
      [...near, 'Vorgaben: ${d.name}'],
    ),
    Kind.profiles => [?d.row['defaults_id'] as String?],
    _ => const <String>[],
  };
  return store.writeRows([
    (
      d.kind.table,
      {
        'id': id,
        'deleted': 0,
        if (defaults.isNotEmpty) 'defaults_id': defaults.single,
      },
    ),
    for (final MapEntry(key: table, value: ids) in parts.entries)
      for (final part in ids)
        if (part != id) (table, {'id': part, 'deleted': 0}),
    for (final template in defaults)
      for (final part in [
        for (final r
            in await db
                .customSelect(_below, variables: [Variable(template)])
                .get())
          r.read<String>('id'),
      ])
        ('tasks', {'id': part, 'deleted': 0}),
  ]);
}
