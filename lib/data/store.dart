import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../core/clock.dart';
import 'db.dart';

typedef Json = Map<String, Object?>;

/// Values for one row, and how to stamp each column given its present stamp.
typedef _Row = ({
  String table,
  String id,
  Json values,
  String Function(String field, String current) stampFor,
});

/// The only way to change shared data. Every column carries a clock stamp and
/// the newest stamp wins, so devices agree no matter in which order they read
/// each other's changes.
class Store {
  Store._(this.db, this.clock);

  final Db db;
  final Clock clock;

  static Future<Store> open(Db db, {DateTime Function()? now}) async {
    final local = {
      for (final r in await db.select(db.locals).get()) r.key: r.value,
    };
    final device = local['device'] ?? _randomId();
    final store = Store._(
      db,
      Clock(device, last: local['clock'] ?? '', now: now),
    );
    await store.setLocal('device', device);
    return store;
  }

  Future<String?> local(String key) async => (await (db.select(
    db.locals,
  )..where((l) => l.key.equals(key))).getSingleOrNull())?.value;

  /// The same value again is no change. Whoever writes in response to one would
  /// otherwise never come to rest.
  Future<void> setLocal(String key, String? value) => db.transaction(() async {
    if (await local(key) == value) return;
    if (value == null) {
      await (db.delete(db.locals)..where((l) => l.key.equals(key))).go();
    } else {
      await db
          .into(db.locals)
          .insertOnConflictUpdate(
            LocalsCompanion.insert(key: key, value: value),
          );
    }
  });

  Future<void> log(String message) async {
    final seq = await db
        .into(db.logs)
        .insert(
          LogsCompanion.insert(
            at: DateTime.now().millisecondsSinceEpoch,
            message: message,
          ),
        );
    await (db.delete(
      db.logs,
    )..where((l) => l.seq.isSmallerThanValue(seq - 200))).go();
  }

  /// Writes the given companions in one transaction. Only present columns
  /// change.
  ///
  /// [auto] marks changes the app makes by itself, such as creating a
  /// recurring task. They get the smallest possible stamp, so that anything a
  /// person entered on another device wins. New rows are dated [at].
  Future<Change> write(
    List<Insertable> rows, {
    bool auto = false,
    int at = 0,
  }) => _write(
    [for (final row in rows) _raw(row)],
    stamp: auto
        ? (old) => old.isEmpty ? clock.stamp(at) : clock.after(old)
        : null,
  );

  /// The same for raw columns by table.
  Future<Change> writeRows(List<(String, Json)> rows) => _write(rows);

  Future<Change> _write(
    List<(String, Json)> rows, {
    String Function(String old)? stamp,
  }) => db.transaction(() async {
    final before = await _merge([
      for (final (table, row) in rows)
        () {
          final next = stamp == null ? clock.next() : '';
          return (
            table: table,
            id: row['id']! as String,
            values: {...row}..remove('id'),
            stampFor: (_, current) => stamp?.call(current) ?? next,
          );
        }(),
    ], local: true);
    await setLocal('clock', clock.last);
    return Change._(this, before.reversed.toList());
  });

  /// Merges lines written by another device.
  Future<void> apply(Iterable<Json> lines) => db.transaction(() async {
    await _merge([
      for (final line in lines)
        () {
          final stamps = (line['m'] as Map).cast<String, String>();
          stamps.values.forEach(clock.observe);
          return (
            table: line['t'] as String,
            id: line['id'] as String,
            values: (line['f'] as Map).cast<String, Object?>(),
            stampFor: (field, _) => _stampOf(stamps, field),
          );
        }(),
    ]);
    await setLocal('clock', clock.last);
  });

  /// Stores every column whose stamp is newer than the present one. Returns
  /// the previous values of the changed columns of [local] rows.
  ///
  /// Reads and writes many rows at once, a way to the database and back for
  /// each of them would take minutes on a new device.
  Future<List<(String, Json)>> _merge(
    List<_Row> rows, {
    bool local = false,
  }) async {
    final before = <(String, Json)>[];
    for (var from = 0; from < rows.length;) {
      final seen = <(String, String)>{};
      final part = [
        for (final r in rows.skip(from).take(1000).takeWhile((r) {
          // Whoever changes a row that is still to be created needs to know
          // its defaults.
          final fresh = seen.add((r.table, r.id));
          return fresh || !local;
        }))
          r,
      ];
      from += part.length;
      await _mergePart(part, before, local: local);
    }
    return before;
  }

  Future<void> _mergePart(
    List<_Row> rows,
    List<(String, Json)> before, {
    required bool local,
  }) async {
    final ids = <String, Set<String>>{};
    for (final r in rows) {
      final info = db.synced[r.table];
      if (info == null ||
          !r.values.keys.every(info.columnsByName.containsKey)) {
        throw NewerVersionException();
      }
      (ids[r.table] ??= {}).add(r.id);
    }
    final present = {
      for (final MapEntry(key: table, value: ids) in ids.entries)
        for (final r
            in await db
                .customSelect(
                  'SELECT * FROM $table '
                  'WHERE id IN (SELECT value FROM json_each(?))',
                  variables: [
                    Variable(jsonEncode([...ids])),
                  ],
                )
                .get())
          (table, r.data['id']! as String): {...r.data},
    };
    final statements = <(String, List<Object?>)>[], touched = <String>{};
    for (final r in rows) {
      final old = present[(r.table, r.id)];
      final meta = old == null
          ? <String, String>{}
          : (jsonDecode(old['meta']! as String) as Map).cast<String, String>();

      final changed = <String, Object?>{}, stamps = <String, String>{};
      for (final MapEntry(key: field, :value) in r.values.entries) {
        if (local && old != null && old[field] == value) continue;
        final current = _stampOf(meta, field);
        final stamp = r.stampFor(field, current);
        final wins = stamp.compareTo(current) > 0;
        if (old != null &&
            old[field] != value &&
            _replaced(
              r.table,
              field,
              wins ? (current, stamp) : (stamp, current),
            )) {
          statements.add((
            'INSERT OR IGNORE INTO versions (kind, item, field, stamp, value) '
                'VALUES (?, ?, ?, ?, ?)',
            [
              r.table,
              r.id,
              field,
              wins ? current : stamp,
              jsonEncode(wins ? old[field] : value),
            ],
          ));
        }
        if (!wins) continue;
        changed[field] = value;
        stamps[field] = stamp;
      }
      if (changed.isEmpty && !(local && old == null)) continue;

      final columns = db.synced[r.table]!.columnsByName.keys.where(
        (c) => c != 'id' && c != 'meta',
      );
      final newMeta = _pack({
        for (final c in columns)
          if ((stamps[c] ?? _stampOf(meta, c)) case final s when s.isNotEmpty)
            c: s,
      }, columns.length);
      final set = {...changed, 'meta': jsonEncode(newMeta)};
      statements.add(
        old == null
            ? (
                'INSERT INTO ${r.table} (id, ${set.keys.join(', ')}) '
                    'VALUES (?${', ?' * set.length})',
                [r.id, ...set.values],
              )
            : (
                'UPDATE ${r.table} SET '
                    '${set.keys.map((c) => '$c = ?').join(', ')} WHERE id = ?',
                [...set.values, r.id],
              ),
      );
      touched.add(r.table);
      present[(r.table, r.id)] = {...?old, ...set};
      if (!local) continue;
      statements.add((
        'INSERT INTO outbox (line) VALUES (?)',
        [
          jsonEncode({
            't': r.table,
            'id': r.id,
            'f': changed,
            'm': _pack(stamps, stamps.length),
          }),
        ],
      ));
      before.add((
        r.table,
        {
          'id': r.id,
          if (old == null)
            'deleted': 1
          else
            for (final c in changed.keys) c: old[c],
        },
      ));
    }
    await db.batch((b) {
      for (final (sql, values) in statements) {
        b.customStatement(sql, values);
      }
    });
    db.notifyUpdates({
      for (final t in touched) TableUpdate(t),
      if (local && touched.isNotEmpty) const TableUpdate('outbox'),
    });
  }

  /// Tables whose old values stay in [Versions].
  static const versioned = {
    'tasks', 'task_parents', 'list_entries', 'targets', 'reminders', //
    'taggings',
  };

  /// Whether the value with the first of two stamps should be kept. Not if it
  /// was a step on the way to the next one, such as half of a word.
  static bool _replaced(String table, String field, (String, String) stamps) {
    final (old, next) = stamps;
    return old.isNotEmpty &&
        old != next &&
        versioned.contains(table) &&
        field != 'sort' &&
        (old.substring(12) != next.substring(12) ||
            Clock.timeOf(next) - Clock.timeOf(old) > 60000);
  }

  /// The complete state in the same format as single changes, as text and a
  /// page at a time. All at once would not fit into the memory of a phone.
  Stream<List<String>> pages() async* {
    for (final table in db.synced.keys) {
      for (var last = 0, more = true; more;) {
        final rows = await db
            .customSelect(
              'SELECT rowid AS nr, * FROM $table '
              "WHERE rowid > ? AND meta != '{}' ORDER BY rowid LIMIT 1000",
              variables: [Variable(last)],
            )
            .get();
        more = rows.length == 1000;
        if (rows.isEmpty) continue;
        last = rows.last.read('nr');
        yield [
          for (final r in rows)
            '{"t":"$table","id":${jsonEncode(r.data['id'])},'
                '"f":${jsonEncode({...r.data}..removeWhere((c, _) => const {'nr', 'id', 'meta'}.contains(c)))},'
                '"m":${r.data['meta']}}',
        ];
      }
    }
  }

  /// [pages] as a whole, for comparing.
  @visibleForTesting
  Future<List<Json>> snapshot() async => [
    await for (final page in pages())
      for (final line in page) jsonDecode(line) as Json,
  ];

  /// Makes the state equal to [lines] by writing new changes, so that all
  /// other devices follow.
  Future<Change> restore(List<Json> lines) async {
    final kept = {for (final l in lines) (l['t'], l['id'])};
    if (!lines.every((l) => db.synced.containsKey(l['t']))) {
      throw NewerVersionException();
    }
    // What every device starts with is not part of a backup.
    final seeds = {
      for (final row in db.seeds.values.expand((rows) => rows))
        if (_raw(row) case (final table, final values))
          (table, values['id']): {...values, 'deleted': 0},
    };
    return _write([
      for (final l in lines)
        (l['t'] as String, {'id': l['id'], ...(l['f'] as Map).cast()}),
      for (final table in db.synced.keys)
        for (final r
            in await db
                .customSelect("SELECT id FROM $table WHERE meta != '{}'")
                .get())
          if (r.read<String>('id') case final id
              when !kept.contains((table, id)))
            (table, seeds[(table, id)] ?? {'id': id, 'deleted': 1}),
    ]);
  }

  /// Several changes as one per row, with the newest value of every column.
  static List<String> combine(Iterable<Json> lines) {
    final rows = <(Object?, Object?), (Json, Map<String, String>)>{};
    for (final l in lines) {
      final (values, stamps) = rows[(l['t'], l['id'])] ??= ({}, {});
      final own = (l['m'] as Map).cast<String, String>();
      for (final MapEntry(:key, :value) in (l['f'] as Map).entries) {
        final stamp = _stampOf(own, key as String);
        if (values.containsKey(key) && stamp.compareTo(stamps[key]!) <= 0) {
          continue;
        }
        values[key] = value;
        stamps[key] = stamp;
      }
    }
    return [
      for (final MapEntry(key: (table, id), value: (values, stamps))
          in rows.entries)
        jsonEncode({
          't': table,
          'id': id,
          'f': values,
          'm': _pack(stamps, stamps.length),
        }),
    ];
  }

  (String, Json) _raw(Insertable row) => (
    _tableOf(row),
    row
        .toColumns(false)
        .map(
          (k, v) => MapEntry(
            k,
            db.typeMapping.mapToSqlVariable((v as Variable).value),
          ),
        ),
  );

  String _tableOf(Insertable row) => (switch (row) {
    TasksCompanion() => db.tasks,
    TaskListsCompanion() => db.taskLists,
    TaskParentsCompanion() => db.taskParents,
    CodesCompanion() => db.codes,
    ProfilesCompanion() => db.profiles,
    ListEntriesCompanion() => db.listEntries,
    ActivitiesCompanion() => db.activities,
    MetricsCompanion() => db.metrics,
    ActivityMetricsCompanion() => db.activityMetrics,
    TargetsCompanion() => db.targets,
    GoalsCompanion() => db.goals,
    BreaksCompanion() => db.breaks,
    PromptsCompanion() => db.prompts,
    EntriesCompanion() => db.entries,
    EntryValuesCompanion() => db.entryValues,
    SessionsCompanion() => db.sessions,
    RoutinesCompanion() => db.routines,
    RoutineStepsCompanion() => db.routineSteps,
    SettingsCompanion() => db.settings,
    RemindersCompanion() => db.reminders,
    ViewsCompanion() => db.views,
    TriggersCompanion() => db.triggers,
    PlacesCompanion() => db.places,
    PlaceTriggersCompanion() => db.placeTriggers,
    LinksCompanion() => db.links,
    FoldersCompanion() => db.folders,
    TagsCompanion() => db.tags,
    TaggingsCompanion() => db.taggings,
    AccountsCompanion() => db.accounts,
    YieldsCompanion() => db.yields,
    BookingsCompanion() => db.bookings,
    RewardsCompanion() => db.rewards,
    PricesCompanion() => db.prices,
    PurchasesCompanion() => db.purchases,
    LevelGainsCompanion() => db.levelGains,
    _ => throw ArgumentError(row),
  } as TableInfo).actualTableName;

  /// Whether nobody ever entered this column by hand. Holds for rows that were
  /// written with `auto` and without a date.
  static bool isAuto(String meta, String field) {
    final stamp = stampIn(meta, field);
    return stamp.isEmpty || stamp.startsWith('0' * 9);
  }

  /// Stamp of one column of a row with this [meta].
  static String stampIn(String meta, String field) =>
      _stampOf((jsonDecode(meta) as Map).cast(), field);

  static String _stampOf(Map<String, String> stamps, String field) =>
      stamps[field] ?? stamps['*'] ?? '';

  /// Collapses the most frequent stamp into "*" when all columns have one.
  static Map<String, String> _pack(Map<String, String> stamps, int columns) {
    if (stamps.length < columns || stamps.isEmpty) return stamps;
    final counts = <String, int>{};
    for (final s in stamps.values) {
      counts[s] = (counts[s] ?? 0) + 1;
    }
    final common = counts.keys.reduce(
      (a, b) => counts[a]! >= counts[b]! ? a : b,
    );
    return {
      '*': common,
      for (final MapEntry(:key, :value) in stamps.entries)
        if (value != common) key: value,
    };
  }

  static String _randomId() {
    final random = Random.secure();
    return [for (var i = 0; i < 8; i++) random.nextInt(36).toRadixString(36)]
        .join();
  }
}

/// A finished write that can be taken back.
class Change {
  Change._(this._store, this._before);
  final Store _store;
  final List<(String, Json)> _before;

  /// What the change brought, such as "+10 XP".
  String gain = '';

  bool get isEmpty => _before.isEmpty;

  /// Table and id of every row it changed.
  Iterable<(String, String)> get touched => [
    for (final (table, row) in _before) (table, row['id']! as String),
  ];
  Future<Change> undo() => _store._write(_before);

  /// Both changes as one step.
  Change then(Change next) =>
      Change._(_store, [...next._before, ..._before])..gain = gain;
}

/// Another device uses columns this version does not know yet.
class NewerVersionException implements Exception {
  @override
  String toString() => 'Ein anderes Gerät nutzt eine neuere App-Version.';
}
