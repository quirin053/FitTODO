import 'dart:convert';

import 'package:drift/drift.dart';

import 'db.dart';
import 'store.dart';
import 'trash.dart';

typedef Piece = ({Kind kind, String id, String name});

/// What becomes of the chosen element and everything in it.
typedef Plan = ({
  List<(String, Json)> rows,
  Map<Kind, int> missing,
  int changed,
});

/// Rows that only exist for another one, by the column that names it. They
/// follow it, and what was attached to it since the backup goes.
const _parts = {
  'tasks': [
    ('targets', 'task_id'), ('reminders', 'task_id'), ('yields', 'owner'), //
    ('taggings', 'owner'), ('bookings', 'source'),
    ('place_triggers', 'template_id'), ('list_entries', 'task_id'),
    ('task_parents', 'task_id'),
  ],
  'activities': [
    ('activity_metrics', 'activity_id'), ('yields', 'owner'), //
    ('taggings', 'owner'), ('prompts', 'activity_id'),
  ],
  'entries': [
    ('entry_values', 'entry_id'), ('taggings', 'owner'), //
    ('bookings', 'source'),
  ],
  'goals': [('yields', 'owner')],
  'routines': [('routine_steps', 'routine_id')],
  'rewards': [('prices', 'reward_id')],
  'purchases': [('bookings', 'source')],
  'tags': [('yields', 'owner')],
};

/// What stands for itself but is inside of something, directly or through a
/// table in between.
const _inside = {
  'task_lists': [('task_lists', 'parent_id')],
  'tasks': [('tasks', 'parent_id'), ('entries', 'task_id')],
  'activities': [('entries', 'activity_id'), ('goals', 'activity_id')],
  'rewards': [('purchases', 'reward_id')],
};
const _through = {
  'task_lists': [('list_entries', 'list_id', 'tasks', 'task_id')],
  'tasks': [('task_parents', 'parent_id', 'tasks', 'task_id')],
};

/// What a row cannot do without. That is only added if it is gone.
const _needs = {
  'activity_id': 'activities', 'metric_id': 'metrics', 'tag_id': 'tags', //
  'account': 'accounts', 'folder_id': 'folders', 'place_id': 'places',
  'defaults_id': 'tasks', 'reward_id': 'rewards', 'skill_id': 'accounts',
};

/// The state in a backup, to take single elements out of it.
class Backup {
  /// [lines] as `FolderSync.decode` returns them.
  Backup(List<Json> lines) {
    for (final l in lines) {
      final row = (l['f']! as Map).cast<String, Object?>();
      if (row['deleted'] == 1) continue;
      // Where it is put decides whether it is shared, see `Spaces`.
      (_rows[l['t']! as String] ??= {})[l['id']! as String] = {...row}
        ..remove('space');
    }
  }

  final _rows = <String, Map<String, Json>>{};

  /// Ids by table, column and value of that column.
  final _index = <(String, String), Map<Object?, List<String>>>{};

  Json? _row(String table, String? id) => _rows[table]?[id];

  Iterable<String> _where(String table, String column, String value) {
    final index = _index[(table, column)] ??= () {
      final result = <Object?, List<String>>{};
      _rows[table]?.forEach((id, row) => (result[row[column]] ??= []).add(id));
      return result;
    }();
    return index[value] ?? const [];
  }

  /// What can be chosen, in the order of [Kind].
  late final List<Piece> elements = [
    for (final kind in Kind.values)
      // Too many, they come with their activity.
      if (kind != Kind.entries)
        ...[
          for (final MapEntry(key: id, value: row)
              in _rows[kind.table]?.entries ?? const <MapEntry<String, Json>>[])
            if (kind != Kind.tasks && kind != Kind.templates ||
                (row['is_template'] == 1) == (kind == Kind.templates) &&
                    _row('tasks', row['parent_id'] as String?) == null)
              (kind: kind, id: id, name: _nameOf(kind, row)),
        ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
  ];

  String _nameOf(Kind kind, Json row) => switch (row['label']) {
    _ when kind == Kind.levelGains => levelGainName(
      row,
      (table, id) => _row(table, id as String?)?['name'] as String?,
    ),
    final String label when label.isNotEmpty => label,
    _ => switch ('${row['name'] ?? row['title'] ?? ''}') {
      '' when kind == Kind.goals =>
        '${_row('activities', row['activity_id'] as String?)?['name'] ?? ''}',
      final name => name,
    },
  };

  /// [e] with everything inside of it. What is still there stays as it is,
  /// unless [reset] takes it back to the backup as well.
  Future<Plan> plan(Db db, Piece e, {required bool reset}) async {
    final inside = <(String, String)>{}, links = <(String, String)>{};
    final open = [(e.kind.table, e.id)];
    while (open.isNotEmpty) {
      final next = open.removeLast();
      final (table, id) = next;
      if (_row(table, id) == null || !inside.add(next)) continue;
      for (final (part, column)
          in _inside[table] ?? const <(String, String)>[]) {
        open.addAll([for (final x in _where(part, column, id)) (part, x)]);
      }
      for (final (link, from, target, to)
          in _through[table] ?? const <(String, String, String, String)>[]) {
        for (final x in _where(link, from, id)) {
          links.add((link, x));
          open.add((target, _row(link, x)![to]! as String));
        }
      }
      if (_row(table, id)!['defaults_id'] case final String t) {
        open.add(('tasks', t));
      }
    }

    final present = <(String, String), Json>{};
    Future<void> look(Iterable<(String, String)> rows) async {
      final ids = <String, List<String>>{};
      for (final (table, id) in rows) {
        if (!present.containsKey((table, id))) (ids[table] ??= []).add(id);
      }
      for (final MapEntry(key: table, value: ids) in ids.entries) {
        for (final r
            in await db
                .customSelect(
                  'SELECT * FROM $table '
                  'WHERE id IN (SELECT value FROM json_each(?))',
                  variables: [Variable(jsonEncode(ids))],
                )
                .get()) {
          present[(table, r.read('id'))] = r.data;
        }
      }
    }

    bool gone((String, String) row) => switch (present[row]) {
      final now? => now['deleted'] == 1,
      null => true,
    };
    bool differs((String, String) row) {
      final now = present[row]!;
      return _row(
        row.$1,
        row.$2,
      )!.entries.any((f) => f.key != 'sort' && now[f.key] != f.value);
    }

    await look(inside);
    final result = <(String, String)>{}, missing = <Kind, int>{};
    var changed = 0;
    for (final row in inside) {
      final lost = gone(row);
      if (lost) {
        final kind = Kind.values.where((k) => k.table == row.$1).firstOrNull;
        final template = _row(row.$1, row.$2)!['is_template'] == 1;
        if (template) {
          missing[Kind.templates] = (missing[Kind.templates] ?? 0) + 1;
        } else if (kind != null) {
          missing[kind] = (missing[kind] ?? 0) + 1;
        }
      } else if (differs(row)) {
        changed++;
      }
      if (lost || reset) result.add(row);
    }

    // Parts of what is written. What was attached later is taken away.
    final written = [...result], extra = <(String, String)>[];
    for (final (table, id) in written) {
      for (final (part, column)
          in _parts[table] ?? const <(String, String)>[]) {
        final own = {..._where(part, column, id)};
        result.addAll([for (final x in own) (part, x)]);
        // Lists and parents of a task are not a part of what is chosen here.
        if (part == 'list_entries' || part == 'task_parents') continue;
        // A metric that is measured by now has values.
        if (part == 'activity_metrics' || !reset) continue;
        for (final r
            in await db
                .customSelect(
                  'SELECT id FROM $part WHERE $column = ? AND deleted = 0',
                  variables: [Variable(id)],
                )
                .get()) {
          if (!own.contains(r.read<String>('id'))) {
            extra.add((part, r.read('id')));
          }
        }
      }
    }
    // Its place in a list may have changed since.
    await look(links);
    result.addAll(links.where((l) => reset || gone(l)));

    // Whatever these refer to, and what that refers to.
    final needed = <(String, String)>[...result];
    for (var i = 0; i < needed.length; i++) {
      final (table, id) = needed[i];
      final row = _row(table, id)!;
      final refs = [
        for (final MapEntry(key: column, value: target) in _needs.entries)
          if (row[column] case final String to when to.isNotEmpty) (target, to),
        if (table == 'goals')
          for (final a in '${row['activities'] ?? ''}'.split(' '))
            if (a.isNotEmpty) ('activities', a),
      ].where((r) => _row(r.$1, r.$2) != null && !result.contains(r)).toList();
      await look(refs);
      for (final ref in refs.where(gone)) {
        if (!result.add(ref)) continue;
        needed.add(ref);
        for (final (part, column)
            in _parts[ref.$1] ?? const <(String, String)>[]) {
          for (final x in _where(part, column, ref.$2)) {
            if (result.add((part, x))) needed.add((part, x));
          }
        }
      }
    }

    // A place in a list that is gone would only turn up again with that list.
    final lists = {
      for (final (table, id) in result)
        if (_row(table, id)!['list_id'] case final String l) ('task_lists', l),
    };
    await look(lists);
    return (
      rows: [
        for (final row in result)
          if (_row(row.$1, row.$2) case final values?)
            if (values['list_id'] == null ||
                result.contains(('task_lists', values['list_id'])) ||
                !gone(('task_lists', values['list_id']! as String)))
              (row.$1, {...values, 'id': row.$2, 'deleted': 0}),
        for (final (table, id) in extra) (table, {'id': id, 'deleted': 1}),
      ],
      missing: missing,
      changed: changed,
    );
  }
}
