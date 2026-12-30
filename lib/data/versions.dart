import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import 'db.dart';
import 'providers.dart';
import 'store.dart';

/// Columns that say nothing by themselves.
const _silent = {
  'id', 'meta', 'sort', 'since', 'closed_at', 'xp_part', 'task_id', 'owner', //
  'profile', 'snoozed', 'is_template', 'repeat_from', 'occurrence',
  'template_id',
};

/// Going back would leave something else behind, such as what was booked for
/// closing the task. There are other ways for these.
const _oneWay = {'status', 'parent_id', 'deleted'};

/// What happened to one row of a task or its parts at one moment.
class Edit {
  Edit._(this.table, this.row, this.stamp, this.at, this.old, this.now);

  final String table, stamp;

  /// The row as it is today.
  final Json row;

  /// UTC milliseconds, null if the app did it by itself at an unknown time.
  final int? at;

  /// By column. What was there before is missing in [old] if this device never
  /// saw it, or if there was nothing.
  final Json old, now;

  String get device => stamp.substring(12);

  /// The row came into being.
  bool get created => now.containsKey('id');

  /// What takes this edit back.
  Json get undoable => {
    // Something attached to the task can go again.
    if (created && table != 'tasks') 'deleted': 1,
    for (final MapEntry(:key, :value) in old.entries)
      if (table != 'tasks' || !_oneWay.contains(key)) key: value,
  };
}

/// Everything known about what happened to [task], the latest first.
Future<List<Edit>> editsOf(Db db, String task) async {
  final result = <Edit>[];
  for (final (table, column) in const [
    ('tasks', 'id'),
    ('task_parents', 'task_id'),
    ('list_entries', 'task_id'),
    ('targets', 'task_id'),
    ('reminders', 'task_id'),
    ('taggings', 'owner'),
  ]) {
    final rows = await db
        .customSelect(
          'SELECT * FROM $table WHERE $column = ?',
          variables: [Variable(task)],
        )
        .get();
    final versions = await db
        .customSelect(
          'SELECT item, field, stamp, value FROM versions '
          'WHERE kind = ?1 AND item IN '
          '(SELECT id FROM $table WHERE $column = ?2) ORDER BY stamp',
          variables: [Variable(table), Variable(task)],
        )
        .get();
    for (final r in rows) {
      result.addAll(
        _editsOf(table, r.data, [
          for (final v in versions)
            if (v.data['item'] == r.data['id'])
              (
                field: v.read('field'),
                stamp: v.read('stamp'),
                value: jsonDecode(v.read('value')),
              ),
        ]),
      );
    }
  }
  return result..sort((a, b) => b.stamp.compareTo(a.stamp));
}

Iterable<Edit> _editsOf(
  String table,
  Json row,
  List<({String field, String stamp, Object? value})> versions,
) {
  final meta = row['meta']! as String;
  // This column never changes, so it knows when the row began.
  final first = Store.stampIn(
    meta,
    table == 'tasks'
        ? 'since'
        : table == 'taggings'
        ? 'owner'
        : 'task_id',
  );
  final edits = <String, (Json, Json)>{};
  if (first.isNotEmpty) edits[first] = ({}, {'id': row['id']});
  for (final field in row.keys) {
    if (_silent.contains(field)) continue;
    final known = [
      for (final v in versions)
        if (v.field == field) (stamp: v.stamp, value: v.value),
      if (Store.stampIn(meta, field) case final stamp when stamp.isNotEmpty)
        (stamp: stamp, value: row[field]),
    ];
    for (final (i, v) in known.indexed) {
      final before = i == 0 ? null : known[i - 1];
      if (before?.value == v.value && before != null) continue;
      final (old, now) = edits[v.stamp] ??= ({}, {});
      if (before != null) old[field] = before.value;
      now[field] = v.value;
    }
  }
  return [
    for (final MapEntry(key: stamp, value: (old, now)) in edits.entries)
      Edit._(
        table,
        row,
        stamp,
        // Automatic changes are stamped just after what they replace.
        now['status'] != null &&
                now['status'] != Status.open.name &&
                now['status'] == row['status'] &&
                row['closed_at'] != null
            ? row['closed_at']! as int
            : stamp.startsWith('0' * 9)
            ? null
            : Clock.timeOf(stamp),
        old,
        now,
      ),
  ];
}

final editsProvider = StreamProvider.autoDispose.family<List<Edit>, String>((
  ref,
  task,
) {
  final db = ref.watch(storeProvider).db;
  return db
      .customSelect(
        "SELECT 'edits'",
        readsFrom: {
          db.tasks, db.taskParents, db.listEntries, db.targets, //
          db.reminders, db.taggings,
        },
      )
      .watch()
      .asyncMap((_) => editsOf(db, task));
});

/// Takes one edit back, also long afterwards.
Future<Change> revert(Store store, Edit e) => store.writeRows([
  (e.table, {'id': e.row['id'], ...e.undoable}),
]);
