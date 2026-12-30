import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../core/clock.dart';
import 'db.dart';

typedef Json = Map<String, Object?>;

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

  Future<void> setLocal(String key, String? value) => value == null
      ? (db.delete(db.locals)..where((l) => l.key.equals(key))).go()
      : db
            .into(db.locals)
            .insertOnConflictUpdate(
              LocalsCompanion.insert(key: key, value: value),
            );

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
    final before = <(String, Json)>[];
    for (final (table, row) in rows) {
      final id = row['id'] as String;
      final next = stamp == null ? clock.next() : '';
      final old = await _merge(
        table,
        id,
        {...row}..remove('id'),
        (_, current) => stamp?.call(current) ?? next,
        local: true,
      );
      if (old != null) before.add((table, {'id': id, ...old}));
    }
    await setLocal('clock', clock.last);
    return Change._(this, before.reversed.toList());
  });

  /// Merges lines written by another device.
  Future<void> apply(Iterable<Json> lines) => db.transaction(() async {
    for (final line in lines) {
      final stamps = (line['m'] as Map).cast<String, String>();
      stamps.values.forEach(clock.observe);
      await _merge(
        line['t'] as String,
        line['id'] as String,
        (line['f'] as Map).cast(),
        (field, _) => _stampOf(stamps, field),
      );
    }
    await setLocal('clock', clock.last);
  });

  /// Stores every column whose stamp is newer than the present one. Returns
  /// the previous values of the changed columns, null if nothing changed.
  Future<Json?> _merge(
    String table,
    String id,
    Json values,
    String Function(String field, String current) stampFor, {
    bool local = false,
  }) async {
    final info = db.synced[table];
    if (info == null || !values.keys.every(info.columnsByName.containsKey)) {
      throw NewerVersionException();
    }
    final old =
        (await db
                .customSelect(
                  'SELECT * FROM $table WHERE id = ?',
                  variables: [Variable(id)],
                )
                .getSingleOrNull())
            ?.data;
    final meta = old == null
        ? <String, String>{}
        : (jsonDecode(old['meta'] as String) as Map).cast<String, String>();

    final changed = <String, Object?>{}, stamps = <String, String>{};
    for (final MapEntry(key: field, :value) in values.entries) {
      if (local && old != null && old[field] == value) continue;
      final current = _stampOf(meta, field);
      final stamp = stampFor(field, current);
      if (stamp.compareTo(current) <= 0) continue;
      changed[field] = value;
      stamps[field] = stamp;
    }
    if (changed.isEmpty && !(local && old == null)) return null;

    final columns = info.columnsByName.keys.where(
      (c) => c != 'id' && c != 'meta',
    );
    final newMeta = _pack({
      for (final c in columns)
        if ((stamps[c] ?? _stampOf(meta, c)) case final s when s.isNotEmpty)
          c: s,
    }, columns.length);
    final set = {...changed, 'meta': jsonEncode(newMeta)};
    await db.customStatement(
      old == null
          ? 'INSERT INTO $table (id, ${set.keys.join(', ')}) '
                'VALUES (?${', ?' * set.length})'
          : 'UPDATE $table SET ${set.keys.map((c) => '$c = ?').join(', ')} '
                'WHERE id = ?',
      old == null ? [id, ...set.values] : [...set.values, id],
    );
    db.notifyUpdates({TableUpdate(table)});
    if (local) {
      await db
          .into(db.outbox)
          .insert(
            OutboxCompanion.insert(
              line: jsonEncode({
                't': table,
                'id': id,
                'f': changed,
                'm': _pack(stamps, stamps.length),
              }),
            ),
          );
    }
    return old == null
        ? {'deleted': 1}
        : {for (final c in changed.keys) c: old[c]};
  }

  /// The complete state in the same format as single changes.
  Future<List<Json>> snapshot() async => [
    for (final table in db.synced.keys)
      for (final row in await db.customSelect('SELECT * FROM $table').get())
        if (row.data['meta'] != '{}')
          {
            't': table,
            'id': row.data['id'],
            'f': {...row.data}
              ..remove('id')
              ..remove('meta'),
            'm': jsonDecode(row.data['meta'] as String),
          },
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
      for (final l in await snapshot())
        if (!kept.contains((l['t'], l['id'])))
          (
            l['t'] as String,
            seeds[(l['t'], l['id'])] ?? {'id': l['id'], 'deleted': 1},
          ),
    ]);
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
