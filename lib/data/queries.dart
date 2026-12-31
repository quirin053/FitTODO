import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db.dart';
import 'providers.dart';
import 'reader.dart';

/// More rows than this are left out.
const rowLimit = 1000;

/// What a query returned.
class Rows {
  Rows(this.columns, List<List<Object?>> rows)
    : more = rows.length > rowLimit,
      rows = rows.length > rowLimit ? rows.sublist(0, rowLimit) : rows;

  final List<String> columns;
  final List<List<Object?>> rows;

  /// Whether there would have been more.
  final bool more;

  /// Position of the column that a chart shows: the first one after the names
  /// that holds only numbers. Null if there is none.
  int? get charted {
    for (var c = 1; c < columns.length; c++) {
      final values = rows.map((r) => r[c]).nonNulls;
      if (values.isNotEmpty && values.every((v) => v is num)) return c;
    }
    return null;
  }

  /// For a spreadsheet, numbers with a comma.
  String get text => [
    for (final r in [columns, ...rows])
      [
        for (final v in r)
          (v is double ? '$v'.replaceFirst('.', ',') : '${v ?? ''}').replaceAll(
            RegExp(r'[\t\r\n]+'),
            ' ',
          ),
      ].join('\t'),
  ].join('\n');
}

class QueryError implements Exception {
  QueryError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A query under way.
typedef Reading = ({Future<Rows> result, void Function() stop});

final _comments = RegExp(r'^(\s|--[^\n]*(\n|$)|/\*[\s\S]*?\*/)+');
final _reading = RegExp(
  r'^(select|with|values|explain)\b',
  caseSensitive: false,
);

/// Runs [sql]. Only the first word is checked here, SQLite itself refuses
/// everything else that would write.
Reading query(Db db, String sql) =>
    sql.replaceFirst(_comments, '').startsWith(_reading)
    ? read(db, sql)
    : (
        result: Future.error(
          QueryError(
            'Nur lesende Abfragen: Sie beginnen mit SELECT, WITH, VALUES oder '
            'EXPLAIN.',
          ),
        ),
        stop: () {},
      );

/// The same on the only connection there is. Everything else waits until it is
/// done.
Future<Rows> readInside(Db db, String sql) => db.exclusively(() async {
  await db.customStatement('PRAGMA query_only = ON');
  try {
    final rows = await db.customSelect(sql).get();
    return Rows(rows.isEmpty ? const [] : [...rows.first.data.keys], [
      for (final r in rows.take(rowLimit + 1)) [...r.data.values],
    ]);
  } on Object catch (e) {
    throw QueryError('$e');
  } finally {
    await db.customStatement('PRAGMA query_only = OFF');
  }
});

enum QueryView {
  table('Tabelle'),
  columns('Säulen'),
  line('Linie');

  const QueryView(this.label);
  final String label;
}

/// A query somebody saved.
class SavedQuery {
  const SavedQuery(this.id, this.name, this.sql, [this.view = QueryView.table]);

  final String id, name, sql;
  final QueryView view;

  static const _prefix = 'query:';

  static SavedQuery? _of(Setting s) {
    try {
      final m = jsonDecode(s.value) as Map;
      return SavedQuery(
        s.id.substring(_prefix.length),
        m['name'] as String,
        m['sql'] as String,
        QueryView.values.asNameMap()[m['view']] ?? QueryView.table,
      );
    } on Object {
      return null; // from a version that writes them differently
    }
  }

  SettingsCompanion get row => SettingsCompanion(
    id: Value('$_prefix$id'),
    value: Value(jsonEncode({'name': name, 'sql': sql, 'view': view.name})),
    deleted: const Value(false),
  );

  SettingsCompanion get gone =>
      SettingsCompanion(id: Value('$_prefix$id'), deleted: const Value(true));
}

/// They are settings, so they need no table that older versions do not know.
final queriesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.settings)
        ..where((s) => s.id.like('${SavedQuery._prefix}%') & s.deleted.not()))
      .watch()
      .map(
        (all) => all.map(SavedQuery._of).nonNulls.toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
      );
});

/// Tables with their columns, for looking up.
Map<String, List<String>> tablesOf(Db db) => {
  for (final t in [
    ...db.allTables,
  ]..sort((a, b) => a.actualTableName.compareTo(b.actualTableName)))
    t.actualTableName: [for (final c in t.$columns) c.name],
};

/// To start from. Values are stored in s, m, g, ml, kJ or as plain numbers.
const exampleQueries = [
  SavedQuery('', 'Minuten je Activity in 30 Tagen', '''
SELECT a.name, SUM(v.value) / 60 AS minuten
FROM entries e
JOIN activities a ON a.id = e.activity_id
JOIN entry_values v ON v.entry_id = e.id AND v.deleted = 0
JOIN metrics m ON m.id = v.metric_id AND m.dimension = 'time'
WHERE e.deleted = 0 AND e.day > date('now', 'localtime', '-30 days')
GROUP BY a.id
ORDER BY minuten DESC''', QueryView.columns),
  SavedQuery('', 'Erledigte Tasks je Monat', '''
SELECT strftime('%Y-%m', closed_at / 1000, 'unixepoch', 'localtime') AS monat,
  COUNT(*) AS erledigt
FROM tasks
WHERE deleted = 0 AND is_template = 0 AND status = 'done'
GROUP BY monat
ORDER BY monat''', QueryView.columns),
  SavedQuery('', 'Wochentag mit den meisten Einträgen', '''
SELECT substr('SoMoDiMiDoFrSa', strftime('%w', day) * 2 + 1, 2) AS tag,
  COUNT(*) AS anzahl
FROM entries
WHERE deleted = 0 AND day != ''
GROUP BY strftime('%w', day)
ORDER BY (strftime('%w', day) + 6) % 7''', QueryView.columns),
  SavedQuery('', 'XP je Woche', '''
SELECT strftime('%Y-%W', at / 1000, 'unixepoch', 'localtime') AS woche,
  SUM(amount) AS xp
FROM bookings
WHERE deleted = 0 AND account LIKE 'xp%'
GROUP BY woche
ORDER BY woche''', QueryView.line),
  SavedQuery('', 'Geteilte Tasks je Person und Monat', '''
SELECT strftime('%Y-%m', i.done_at / 1000, 'unixepoch', 'localtime') AS monat,
  p.name, COUNT(*) AS erledigt
FROM involvements i
JOIN people p ON p.id = i.person_id AND p.deleted = 0
JOIN tasks t ON t.id = i.task_id AND t.deleted = 0
WHERE i.deleted = 0 AND i.done_at IS NOT NULL
GROUP BY monat, p.id
ORDER BY monat DESC, erledigt DESC'''),
  SavedQuery('', 'Offene Tasks mit altem Plan', '''
SELECT title, planned_start, due
FROM tasks
WHERE deleted = 0 AND is_template = 0 AND status = 'open'
  AND planned_start < date('now', 'localtime')
ORDER BY planned_start
LIMIT 50'''),
];
