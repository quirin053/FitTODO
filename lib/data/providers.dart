import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import 'db.dart';
import 'roles.dart';
import 'store.dart';
import 'tree.dart';

final storeProvider = Provider<Store>((_) => throw UnimplementedError());

final settingsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return db
      .select(db.settings)
      .watch()
      .map((rows) => {for (final s in rows) s.id: s.value});
});

/// Hour at which a new day starts.
final dayStartProvider = Provider(
  (ref) =>
      int.tryParse(ref.watch(settingsProvider).value?['dayStart'] ?? '') ?? 0,
);

/// Time of day at which reminders for a whole day ring.
final reminderTimeProvider = Provider(
  (ref) => ref.watch(settingsProvider).value?['reminderTime'] ?? '09:00',
);

/// Minutes a reminder can be put off by, one button each.
final snoozeProvider = Provider(
  (ref) => [
    for (final m
        in (ref.watch(settingsProvider).value?['snooze'] ?? '10 60').split(' '))
      ?int.tryParse(m),
  ],
);

/// Whether a field for new tasks stays in the notifications of this device.
final quickInputProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.equals('quickInput')))
      .watchSingleOrNull()
      .map((l) => l != null);
});

/// Whether "Heute" shows level and balances.
final showCharacterProvider = Provider(
  (ref) => ref.watch(settingsProvider).value?['character'] != '0',
);

/// Experience of new tasks in a profile. The setting is from before there were
/// standard tasks and counts until there is one.
final defaultXpProvider = Provider.family<double, String>(
  (ref, profile) =>
      ref.watch(treeProvider).standardIn(profile)?.fullXp ??
      double.tryParse(ref.watch(settingsProvider).value?['defaultXp'] ?? '') ??
      10,
);

/// Names are given in the settings, until then the id has to do.
final deviceNameProvider = Provider.family<String, String>((ref, id) {
  final name = ref.watch(settingsProvider).value?['device:$id'];
  if (name != null) return name;
  // One of somebody else, known from a space.
  final owner = ref.watch(_ownersProvider).value?[id];
  final person = ref.watch(peopleProvider).value?[owner]?.name;
  return person == null
      ? 'Gerät ${id.substring(0, 4)}'
      : '$person (${id.substring(0, 4)})';
});

/// Whose device it is, by its id.
final _ownersProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.like('personOf:%')))
      .watch()
      .map((rows) => {for (final r in rows) r.key.substring(9): r.value});
});

/// Everybody who takes part in a space, by id.
final peopleProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.people)
        ..where((p) => p.deleted.not())
        ..orderBy([(p) => OrderingTerm(expression: p.name.lower())]))
      .watch()
      .map((rows) => {for (final p in rows) p.id: p});
});

/// Days until closed tasks disappear from lists that show them.
final archiveDaysProvider = Provider(
  (ref) =>
      int.tryParse(ref.watch(settingsProvider).value?['archiveDays'] ?? '') ??
      7,
);

final viewOptionsProvider = Provider.family<String?, String>(
  (ref, id) => ref.watch(settingsProvider).value?['view:$id'],
);

/// Pages that switch between loose and compact rows, each for itself.
enum AppArea {
  lists(compact: true),
  activities(),
  rewards();

  const AppArea({this.compact = false});

  /// Until the user chooses.
  final bool compact;
}

final compactProvider = Provider.family<bool, AppArea>(
  (ref, area) =>
      switch (ref.watch(settingsProvider).value?['compact:${area.name}']) {
        null => area.compact,
        final v => v == '1',
      },
);

final viewsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.views)
        ..where((v) => v.deleted.not())
        ..orderBy([(v) => OrderingTerm(expression: v.sort)]))
      .watch();
});

final foldersProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.folders)
        ..where((f) => f.deleted.not())
        ..orderBy([(f) => OrderingTerm(expression: f.sort)]))
      .watch();
});

/// Whether a quickly added task with a time of day gets a reminder.
final autoRemindProvider = Provider(
  (ref) => ref.watch(settingsProvider).value?['autoRemind'] != '0',
);

final todayProvider = Provider<String>((ref) {
  final hour = ref.watch(dayStartProvider);
  String current() => todayAt(DateTime.now(), hour);
  final today = current();
  final timer = Timer.periodic(const Duration(seconds: 30), (_) {
    if (current() != today) ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);
  return today;
});

/// How far back closed tasks are loaded, in days.
final historyProvider = NotifierProvider(History.new);

class History extends Notifier<int> {
  @override
  int build() => 14;
  void more() => state *= 5;

  /// Loads tasks that were closed [at] or later.
  void reach(int at) {
    final days = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(at))
        .inDays;
    state = max(state, days + 1);
  }
}

/// All open tasks and what was closed lately.
final rowsProvider = StreamProvider(
  (ref) => _watchTree(
    ref.watch(storeProvider).db,
    DateTime.now()
        .subtract(Duration(days: ref.watch(historyProvider)))
        .millisecondsSinceEpoch,
  ),
);

/// Every task, for searching what is no longer loaded.
final wholeTreeProvider = StreamProvider.autoDispose((ref) {
  final today = ref.watch(todayProvider), roles = ref.watch(rolesProvider);
  return watchWholeTree(ref.watch(storeProvider).db)
      .map((tree) => tree.on(today).as(roles));
});

Stream<Tree> watchWholeTree(Db db) => _watchTree(db, null);

/// Reads everything a [Tree] needs at once. Rows from different moments would
/// make a template look as if it had lost its targets.
///
/// Holds everything open, closed parts of open tasks, and what was closed after
/// [since]. What belongs to other tasks stays out, it grows for years and would
/// slow down every change.
Stream<Tree> _watchTree(Db db, int? since) {
  Future<List<D>> rows<D>(
    TableInfo<Table, D> table,
    String where,
    Variable variable,
  ) async => [
    for (final r
        in await db
            .customSelect(
              'SELECT * FROM ${table.actualTableName} '
              'WHERE deleted = 0 AND ($where)',
              variables: [variable],
            )
            .get())
      await table.map(r.data),
  ];
  Future<Tree> load() => db.transaction(() async {
    final tasks = await rows(
      db.tasks,
      "?1 IS NULL OR status = 'open' OR closed_at > ?1 OR parent_id IN "
      "(SELECT id FROM tasks WHERE deleted = 0 AND status = 'open') "
      'OR id IN (SELECT p.task_id FROM task_parents p '
      'JOIN tasks o ON o.id = p.parent_id '
      "WHERE p.deleted = 0 AND o.deleted = 0 AND o.status = 'open')",
      Variable<int>(since),
    );
    final loaded = Variable(jsonEncode([for (final t in tasks) t.id]));
    Future<List<D>> parts<D>(TableInfo<Table, D> table) =>
        rows(table, 'task_id IN ($_loaded)', loaded);
    // Activities, goals and tags own something as well.
    Future<List<D>> owned<D>(TableInfo<Table, D> table) => rows(
      table,
      'owner IN ($_loaded) '
      'OR NOT EXISTS (SELECT 1 FROM tasks WHERE id = owner) '
      // Those of the entries come with them.
      'AND NOT EXISTS (SELECT 1 FROM entries WHERE id = owner)',
      loaded,
    );
    Future<Map<String, double>> amounts(String sql) async => {
      for (final r in await db.customSelect(sql, variables: [loaded]).get())
        r.read<String>('id'): r.read<double>('amount'),
    };
    return Tree(
      tasks: tasks,
      parents: await parts(db.taskParents),
      entries: await parts(db.listEntries),
      targets: await parts(db.targets),
      reminders: await parts(db.reminders),
      yields: await owned(db.yields),
      accounts:
          await (db.select(db.accounts)
                ..where((a) => a.deleted.not())
                ..orderBy([(a) => OrderingTerm(expression: a.sort)]))
              .get(),
      lists:
          await (db.select(db.taskLists)
                ..where((l) => l.deleted.not())
                ..orderBy([(l) => OrderingTerm(expression: l.sort)]))
              .get(),
      tags: await (db.select(db.tags)..where((t) => t.deleted.not()))
          .get()
          .then((all) => all.sortedBy((t) => t.name.toLowerCase())),
      taggings: await owned(db.taggings),
      profiles:
          await (db.select(db.profiles)
                ..where((p) => p.deleted.not())
                ..orderBy([(p) => OrderingTerm(expression: p.sort)]))
              .get(),
      breaks:
          await (db.select(db.breaks)
                ..where((b) => b.deleted.not())
                ..orderBy([(b) => OrderingTerm.desc(b.firstDay)]))
              .get(),
      tracked: await amounts(_trackedSql),
      spent: await amounts(_spentSql),
      people:
          await (db.select(db.people)
                ..where((p) => p.deleted.not())
                ..orderBy([(p) => OrderingTerm(expression: p.name.lower())]))
              .get(),
      involvements: await parts(db.involvements),
      pays: {
        for (final f in await (db.select(
          db.folders,
        )..where((f) => f.space.equalsExp(f.id))).get())
          f.id: f.pays,
        for (final p in await (db.select(
          db.profiles,
        )..where((p) => p.space.equalsExp(p.id))).get())
          p.id: p.pays,
      },
    );
  });
  return db
      .customSelect(
        "SELECT 'tree'",
        readsFrom: {
          db.tasks, db.taskParents, db.listEntries, db.targets, db.reminders, //
          db.metrics, db.entries, db.entryValues, db.yields, db.accounts,
          db.taskLists, db.profiles, db.tags, db.taggings,
          db.breaks, db.people, db.involvements, db.folders,
        },
      )
      .watch()
      .asyncMap((_) => load());
}

/// Ids of the loaded tasks.
const _loaded = 'SELECT value FROM json_each(?1)';

/// Tracked amount per target. Entries count if they were tracked from the
/// task, or from anywhere since it began if the task allows that. Two separate
/// joins let each part use its index.
const _trackedSql =
    '''
WITH hits AS (
  SELECT x.id, x.metric_id, e.id entry FROM targets x
  JOIN entries e ON e.task_id = x.task_id AND e.activity_id = x.activity_id
  WHERE x.deleted = 0 AND e.deleted = 0 AND x.task_id IN ($_loaded)
  UNION ALL
  SELECT x.id, x.metric_id, e.id FROM tasks t
  JOIN targets x ON x.task_id = t.id AND x.deleted = 0
  JOIN entries e ON e.activity_id = x.activity_id AND e.started_at >= t.since
  WHERE t.count_external = 1 AND t.deleted = 0 AND e.deleted = 0
    AND e.task_id IS NOT t.id
    AND (t.closed_at IS NULL OR e.started_at <= t.closed_at)
    AND t.id IN ($_loaded)
)
SELECT h.id, CASE m.aggregation
  WHEN 'max' THEN MAX(v.value)
  WHEN 'min' THEN MIN(v.value)
  WHEN 'avg' THEN AVG(v.value)
  WHEN 'last' THEN (
    SELECT y.value FROM hits i JOIN entries e ON e.id = i.entry
    JOIN entry_values y ON y.entry_id = i.entry AND y.metric_id = i.metric_id AND y.deleted = 0
    WHERE i.id = h.id ORDER BY e.started_at DESC, y.set_index DESC LIMIT 1)
  ELSE SUM(v.value) END amount
FROM hits h
JOIN metrics m ON m.id = h.metric_id
JOIN entry_values v ON v.entry_id = h.entry AND v.metric_id = h.metric_id AND v.deleted = 0
GROUP BY h.id''';

/// Seconds tracked from each task, no matter with which activity.
const _spentSql =
    '''
SELECT e.task_id id, SUM(v.value) amount
FROM entries e
JOIN entry_values v ON v.entry_id = e.id AND v.deleted = 0
JOIN metrics m ON m.id = v.metric_id AND m.dimension = 'time'
WHERE e.task_id IN ($_loaded) AND e.deleted = 0
GROUP BY e.task_id''';

final treeProvider = Provider(
  (ref) => (ref.watch(rowsProvider).value ?? Tree())
      .on(ref.watch(todayProvider))
      .as(ref.watch(rolesProvider)),
);

/// The profile this device shows. The others keep their own.
final chosenProfileProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.equals('profile')))
      .watchSingleOrNull()
      .map((l) => l?.value ?? mainProfile);
});

final profileProvider = Provider(
  (ref) => ref
      .watch(treeProvider)
      .home(ref.watch(chosenProfileProvider).value ?? mainProfile),
);

/// What belongs to the present profile, for everything that lists or offers
/// something. Whatever works in the background needs [treeProvider].
final hereProvider = Provider(
  (ref) => ref.watch(treeProvider).within(ref.watch(profileProvider)),
);
