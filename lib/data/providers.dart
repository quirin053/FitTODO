import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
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

/// Changes at the configured start of the day.
final todayProvider = Provider<String>((ref) {
  final hour = ref.watch(
    settingsProvider.select((s) => int.tryParse(s.value?['dayStart'] ?? '')),
  );
  String current() => todayAt(DateTime.now(), hour ?? 0);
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
}

/// Everything open, closed parts of open tasks, and what was closed lately.
final _tasksProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  final recent = DateTime.now().subtract(
    Duration(days: ref.watch(historyProvider)),
  );
  return db
      .customSelect(
        "SELECT * FROM tasks WHERE deleted = 0 AND (status = 'open' OR "
        'closed_at > ? OR parent_id IN '
        "(SELECT id FROM tasks WHERE deleted = 0 AND status = 'open'))",
        variables: [Variable(recent.millisecondsSinceEpoch)],
        readsFrom: {db.tasks},
      )
      .watch()
      .map((rows) => [for (final r in rows) db.tasks.map(r.data)]);
});

final listsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.taskLists)
        ..where((l) => l.deleted.not())
        ..orderBy([(l) => OrderingTerm(expression: l.sort)]))
      .watch();
});

final _listEntriesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.listEntries)..where((e) => e.deleted.not())).watch();
});

final _targetsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.targets)..where((t) => t.deleted.not())).watch();
});

/// Tracked amount per target. Entries count if they were tracked from the
/// task, or from anywhere since it began if the task allows that.
final _trackedProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return db
      .customSelect(
        '''
SELECT x.id, CASE m.aggregation WHEN 'max' THEN MAX(v.value) ELSE SUM(v.value) END amount
FROM targets x
JOIN tasks t ON t.id = x.task_id AND t.deleted = 0 AND t.is_template = 0
JOIN metrics m ON m.id = x.metric_id
JOIN entries e ON e.activity_id = x.activity_id AND e.deleted = 0 AND (
  e.task_id = t.id OR t.count_external = 1 AND e.started_at >= t.since
    AND (t.closed_at IS NULL OR e.started_at <= t.closed_at))
JOIN entry_values v ON v.entry_id = e.id AND v.metric_id = x.metric_id AND v.deleted = 0
WHERE x.deleted = 0 GROUP BY x.id''',
        readsFrom: {
          db.targets, db.tasks, db.metrics, db.entries, db.entryValues, //
        },
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows) r.read<String>('id'): r.read<double>('amount'),
        },
      );
});

final treeProvider = Provider(
  (ref) => Tree(
    today: ref.watch(todayProvider),
    tasks: ref.watch(_tasksProvider).value ?? const [],
    entries: ref.watch(_listEntriesProvider).value ?? const [],
    targets: ref.watch(_targetsProvider).value ?? const [],
    tracked: ref.watch(_trackedProvider).value ?? const {},
  ),
);
