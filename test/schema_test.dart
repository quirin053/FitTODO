import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// One file per schema version, as the app creates it on a new device.
final _folder = Directory('test/schemas');

Db _open(Database raw) =>
    Db(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));

String _dump(Database raw) {
  final parts = raw.select(
    'SELECT sql FROM sqlite_master WHERE sql IS NOT NULL '
    "AND name NOT LIKE 'sqlite_%' "
    'ORDER BY type DESC, name',
  );
  return '${parts.map((r) => r['sql']).join(';\n')};\n'
      'PRAGMA user_version = ${raw.userVersion};\n';
}

/// Tables with their columns in any order, an update adds them at the end.
Map<String, Set<String>> _shape(Database raw) => {
  for (final t in raw.select(
    "SELECT name FROM sqlite_master WHERE type IN ('table', 'index') "
    "AND name NOT LIKE 'sqlite_%'",
  ))
    t['name'] as String: {
      for (final c in raw.select('PRAGMA table_info("${t['name']}")'))
        '${c['name']} ${c['type']} ${c['notnull']} ${c['dflt_value']} '
            '${c['pk']}',
    },
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('every change of the schema gets a new version', () async {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    final db = _open(raw);
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
    final file = File('${_folder.path}/v${db.schemaVersion}.sql');
    if (!file.existsSync()) {
      file.writeAsStringSync(_dump(raw));
      fail('${file.path} ist neu angelegt. Einchecken und erneut testen.');
    }
    expect(
      _dump(raw),
      file.readAsStringSync(),
      reason: 'Tabellen geändert: schemaVersion in db.dart erhöhen.',
    );
  });

  for (final file in _folder.listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    test('an update from $name keeps all data', () async {
      final raw = sqlite3.openInMemory(), fresh = sqlite3.openInMemory();
      addTearDown(raw.close);
      addTearDown(fresh.close);
      raw.execute(file.readAsStringSync());

      // One row per table, with a value in every column.
      final before = <String, Map<String, Object?>>{};
      final tables = raw.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%'",
      );
      for (final table in tables.map((r) => r['name'] as String)) {
        final columns = raw.select('PRAGMA table_info("$table")');
        raw.execute(
          'INSERT INTO "$table" VALUES (${columns.map((_) => '?').join(', ')})',
          [
            for (final c in columns)
              switch (c['type']) {
                'INTEGER' => 1,
                'REAL' => 1.5,
                // Must stay readable, unlike a made-up value.
                _ when c['name'] == 'meta' => '{"*":"x"}',
                _ => 'alt',
              },
          ],
        );
        before[table] = {...raw.select('SELECT * FROM "$table"').single};
      }

      final db = _open(raw), other = _open(fresh);
      addTearDown(db.close);
      addTearDown(other.close);
      await Store.open(db);
      await other.customSelect('SELECT 1').get();

      expect(raw.userVersion, db.schemaVersion);
      expect(_shape(raw), _shape(fresh));
      for (final MapEntry(key: table, value: row) in before.entries) {
        final key = row.keys.first;
        final now = raw.select('SELECT * FROM "$table" WHERE "$key" = ?', [
          row[key],
        ]).single;
        expect({for (final c in row.keys) c: now[c]}, row, reason: table);
      }
    });
  }
}
