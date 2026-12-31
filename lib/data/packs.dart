import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/repeat.dart';
import '../core/routine.dart';
import 'db.dart';
import 'filter.dart';
import 'providers.dart';
import 'store.dart';
import 'tree.dart';

/// What can be chosen in a pack.
enum PackKind {
  activities('Activities'),
  routines('Routinen'),
  templates('Vorlagen'),
  tasks('Tasks'),
  lists('Listen'),
  skills('Skills'),
  currencies('Währungen'),
  rewards('Rewards'),
  views('Ansichten'),
  tags('Tags'),
  folders('Ordner'),
  metrics('Eigene Metriken');

  const PackKind(this.label);
  final String label;
}

typedef PackItem = ({String id, PackKind kind, String name, Json row});

/// Shown to the user as it is.
class PackException implements Exception {
  const PackException(this.message);
  final String message;
}

const _damaged = PackException('Die Datei ist beschädigt oder kein Pack');
const _newer = PackException('Das Pack stammt aus einer neueren App-Version');

/// Parts of an element, by the column that names it. Whatever else they refer
/// to comes along, such as the activity of a target.
const _parts = {
  'activity_metrics': 'activity_id',
  'goals': 'activity_id',
  'prompts': 'activity_id',
  'routine_steps': 'routine_id',
  'targets': 'task_id',
  'reminders': 'task_id',
  'yields': 'owner',
  'taggings': 'owner',
  'prices': 'reward_id',
  // Only if the list or the other parent was chosen as well.
  'list_entries': 'task_id',
  'task_parents': 'task_id',
};

const _elements = [
  'metrics', 'tags', 'folders', 'accounts', 'activities', 'task_lists', //
  'tasks', 'views', 'rewards', 'routines',
];

/// State of this device or profile, never part of a pack.
const _state = {
  'meta', 'deleted', 'profile', 'profiles', 'status', 'closed_at', 'since', //
  'template_id', 'occurrence', 'snoozed', 'paused_until', 'archived', //
  'collapsed', 'in_today', 'reward_from',
};
const _day = 86400;
const _dates = ['start', 'planned_start', 'planned_end', 'due'];

bool _isRef(String column) =>
    column.endsWith('_id') || column == 'owner' || column == 'account';

/// Lists, templates, activities and what belongs to them, to be passed on as a
/// file. Holds plain rows by table. Tracked entries, bookings and places are
/// never part of it.
class Pack {
  Pack(this.rows, {this.id = '', this.name = '', this.about = ''});

  final Map<String, List<Json>> rows;

  /// Keeps the short ids inside of ready-made packs apart.
  final String id;
  final String name, about;

  factory Pack.decode(String text) {
    try {
      final json = jsonDecode(text) as Json;
      if (json['fittodo'] as int > 1) throw _newer;
      return Pack(
        {
          for (final MapEntry(:key, :value) in (json['rows'] as Json).entries)
            key: (value as List).cast<Json>().toList(),
        },
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        about: json['about'] as String? ?? '',
      );
    } on FormatException {
      throw _damaged;
    } on TypeError {
      throw _damaged;
    }
  }

  String encode() => const JsonEncoder.withIndent(' ').convert({
    'fittodo': 1,
    if (id.isNotEmpty) 'id': id,
    'name': name,
    'about': about,
    'rows': rows,
  });

  /// Everything in the profile of [here] that can be passed on.
  static Future<Pack> of(Db db, Tree here) async {
    bool belongs(String table, Json r) => switch (table) {
      'metrics' => !seedMetrics.contains(r['id']),
      'activities' => r['archived'] == 0 && here.shows(r['profiles'] as String),
      'accounts' ||
      'rewards' ||
      'routines' ||
      'folders' => here.shows(r['profiles'] as String),
      'task_lists' ||
      'views' => here.home(r['profile'] as String) == here.profile,
      // Instances come from their template.
      'tasks' => switch (here.byId[r['id']]) {
        final t? =>
          t.status == Status.open &&
              here.contains(t) &&
              (here.pathOf(t).lastOrNull ?? t).templateId == null,
        null => false,
      },
      // Those of several activities belong to no element.
      'goals' => r['activity_id'] != '',
      'reminders' => here.byId[r['task_id']]?.isTemplate ?? false,
      _ => true,
    };
    return Pack({
      for (final table in [..._elements, ..._parts.keys])
        table: [
          for (final r
              in await db
                  .customSelect('SELECT * FROM $table WHERE deleted = 0')
                  .get())
            if (belongs(table, r.data))
              {...r.data}..removeWhere(
                (column, value) =>
                    value == null ||
                    _state.contains(column) ||
                    // Only templates have dates that make sense later on.
                    r.data['is_template'] == 0 && _dates.contains(column),
              ),
        ],
    });
  }

  late final _parents = {
    for (final t in rows['tasks'] ?? const <Json>[])
      if (_tasks.contains(t['parent_id'])) t['id']: t['parent_id'],
    // What a goal brings belongs to its activity.
    for (final g in rows['goals'] ?? const <Json>[]) g['id']: g['activity_id'],
  };
  late final _tasks = {for (final t in rows['tasks'] ?? const []) t['id']};

  /// The topmost parent of a task, the activity of a goal. Anything else stands
  /// for itself.
  Object? _root(Object? id) {
    final seen = <Object?>{};
    while (_parents.containsKey(id) && seen.add(id)) {
      id = _parents[id];
    }
    return id;
  }

  /// By id.
  late final Map<String, PackItem> items = {
    for (final table in _elements)
      for (final row in rows[table] ?? const <Json>[])
        if (!_parents.containsKey(row['id']))
          row['id'] as String: (
            id: row['id'] as String,
            kind: switch (table) {
              'metrics' => PackKind.metrics,
              'tags' => PackKind.tags,
              'folders' => PackKind.folders,
              'accounts' =>
                row['kind'] == AccountKind.skill.name
                    ? PackKind.skills
                    : PackKind.currencies,
              'activities' => PackKind.activities,
              'task_lists' => PackKind.lists,
              'views' => PackKind.views,
              'rewards' => PackKind.rewards,
              'routines' => PackKind.routines,
              _ =>
                row['is_template'] == 1 ? PackKind.templates : PackKind.tasks,
            },
            name: switch (row['label']) {
              final String label when label.isNotEmpty => label,
              _ => '${row['name'] ?? row['title'] ?? ''}',
            },
            row: row,
          ),
  };

  static Iterable<Object?> _refs(Json row, String owner) => [
    for (final MapEntry(:key, :value) in row.entries)
      if (_isRef(key) && key != owner && value != null && value != '') value,
  ];

  /// What each element cannot do without.
  late final Map<Object?, Set<String>> _needs = () {
    final result = <Object?, Set<String>>{};
    void add(Object? owner, Iterable<Object?> ids) => (result[owner] ??= {})
        .addAll(ids.whereType<String>().where(items.containsKey));
    for (final MapEntry(key: table, value: owner) in _parts.entries) {
      if (const {'list_entries', 'task_parents'}.contains(table)) continue;
      for (final row in rows[table] ?? const <Json>[]) {
        add(_root(row[owner]), _refs(row, owner));
      }
    }
    for (final table in _elements) {
      for (final row in rows[table] ?? const <Json>[]) {
        add(row['id'], [
          ?row['folder_id'],
          ?row['defaults_id'],
          // Its time counts for that one.
          ?row['activity_id'],
        ]);
      }
    }
    for (final v in rows['views'] ?? const <Json>[]) {
      final filter = _filterOf(v);
      add(v['id'], [...filter.lists, ...filter.tags]);
    }
    return result;
  }();

  static Filter _filterOf(Json view) =>
      Filter.decode(view['filter'] as String? ?? '{}');

  Set<String> withNeeds(Iterable<String> chosen) {
    final result = {...chosen}, open = [...chosen];
    while (open.isNotEmpty) {
      open.addAll([
        for (final id in _needs[open.removeLast()] ?? const <String>{})
          if (result.add(id)) id,
      ]);
    }
    return result;
  }

  /// Reduced to [chosen] and what that needs.
  Pack only(Iterable<String> chosen, {String? name, String? about}) {
    final ids = withNeeds(chosen);
    bool has(Object? id) => ids.contains(_root(id)) || seedMetrics.contains(id);
    return Pack(
      {
        for (final MapEntry(key: table, :value) in rows.entries)
          table: [
            for (final row in value)
              if (switch (_parts[table]) {
                final owner? => has(row[owner]) && _refs(row, owner).every(has),
                null => has(row['id']),
              })
                {...row}..removeWhere(
                  (column, id) =>
                      const {'folder_id', 'defaults_id'}.contains(column) &&
                          !has(id) ||
                      column == 'parent_id' &&
                          !(table == 'tasks'
                              ? _parents.containsKey(row['id'])
                              : has(id)),
                ),
          ],
      }..removeWhere((_, rows) => rows.isEmpty),
      id: id,
      name: name ?? this.name,
      about: about ?? this.about,
    );
  }

  /// The same each time, so importing twice changes nothing.
  String _idIn(String profile, Object? original) => const Uuid().v5(
    Namespace.url.value,
    'fittodo:pack:$id:$profile:$original',
  );

  /// Elements [present] already has in [profile], with their ids there. They
  /// are used instead of importing them again.
  Map<String, String> matches(Pack present, String profile) {
    bool same(PackItem a, PackItem b) =>
        a.kind == b.kind &&
        a.row['kind'] == b.row['kind'] &&
        a.name.trim().toLowerCase() == b.name.trim().toLowerCase() &&
        a.row['dimension'] == b.row['dimension'];
    return {
      for (final i in items.values)
        i.id:
            ?(present.items[i.id] ??
                    present.items[_idIn(profile, i.id)] ??
                    present.items.values.firstWhereOrNull((p) => same(p, i)))
                ?.id,
    };
  }

  /// Rows that add this pack to [profile], except for what is in [present].
  List<(String, Json)> rowsFor(
    Db db,
    String profile,
    Map<String, String> present, {
    required String today,
    required int now,
    required int xp,
  }) {
    String idOf(Object? id) =>
        present[id] ?? (seedMetrics.contains(id) ? '$id' : _idIn(profile, id));
    String joined(Object? id) =>
        '$id'.split(':').map((p) => p.isEmpty ? p : idOf(p)).join(':');

    return [
      for (final MapEntry(key: table, :value) in rows.entries)
        for (final (i, row)
            in value.sorted((a, b) => _sort(a).compareTo(_sort(b))).indexed)
          if (!present.containsKey(_root(row[_parts[table] ?? 'id'])))
            (
              table,
              {
                for (final MapEntry(key: column, :value) in row.entries)
                  if (!_state.contains(column))
                    column: switch (column) {
                      'id' => joined(value),
                      'filter' => _mapped(_filterOf(row), idOf),
                      _ when _isRef(column) && value != null && value != '' =>
                        idOf(value),
                      _ => value,
                    },
                for (final c in ['deleted', 'archived'])
                  if (db.synced[table]!.columnsByName.containsKey(c)) c: 0,
                for (final c in ['profile', 'profiles'])
                  if (db.synced[table]!.columnsByName.containsKey(c))
                    c: profile,
                if (table == 'list_entries' ||
                    _elements.contains(table) && table != 'tags')
                  'sort': now.toDouble() + i,
                if (table == 'goals') 'reward_from': today,
                if (table == 'tasks') ...{
                  'since': now,
                  'xp': row['xp'] ?? xp,
                  if (row['rrule'] != null) ..._rhythm(row, today),
                },
              },
            ),
    ];
  }

  static num _sort(Json row) => row['sort'] as num? ?? 0;

  static String _mapped(Filter f, String Function(Object?) idOf) => f
      .copyWith(lists: {...f.lists.map(idOf)}, tags: {...f.tags.map(idOf)})
      .encode();

  /// A repeated task goes on in its rhythm, but nothing is created for days
  /// before the import.
  static Json _rhythm(Json row, String today) {
    final from = row['repeat_from'] as String? ?? today;
    return {
      'repeat_from': from,
      if (from.compareTo(today) < 0) 'paused_until': today,
    };
  }

  /// Files may have been changed by hand. What would break the app later on is
  /// refused before anything is written.
  void check(Db db) {
    final relative = RegExp(r'^\+\d{1,4}(T\d\d:\d\d)?$'),
        absolute = RegExp(r'^\d{4}-\d\d-\d\d(T\d\d:\d\d)?$');
    bool isDay(Object? v) =>
        v is String && absolute.hasMatch(v) && DateTime.tryParse(v) != null;
    bool isWhen(Object? v) =>
        v == null || v is String && relative.hasMatch(v) || isDay(v);
    try {
      for (final MapEntry(key: table, :value) in rows.entries) {
        final info = db.synced[table];
        if (info == null ||
            !_elements.contains(table) && !_parts.containsKey(table)) {
          throw _newer;
        }
        for (final row in value) {
          if (!row.keys.every(info.columnsByName.containsKey)) throw _newer;
          final id = row['id'] as String;
          if (id.isEmpty ||
              _elements.contains(table) && id.contains(':') ||
              ![..._dates, 'at'].every((c) => isWhen(row[c])) ||
              row['repeat_from'] != null && !isDay(row['repeat_from'])) {
            throw _damaged;
          }
          if (row['rrule'] case final String rule) {
            final r = Repeat.parse(rule);
            if (r.interval < 1 ||
                r.weekdays.contains(0) ||
                (r.monthDay ?? 1).abs() > 31 ||
                row['is_template'] != 1) {
              throw _damaged;
            }
          }
          bool isCount(String column, int from, int to) =>
              switch (row[column]) {
                null => true,
                final int n => n >= from && n <= to,
                _ => false,
              };
          if (table.startsWith('routine') &&
              !(isCount('rounds', 1, maxRepeats) &&
                  isCount('sets', 1, maxRepeats) &&
                  isCount('seconds', 1, _day) &&
                  isCount('rest', 0, _day) &&
                  isCount('round_rest', 0, _day) &&
                  isCount('lead', 0, _day))) {
            throw _damaged;
          }
          if (table == 'views') _filterOf(row);
          _sort(row);
        }
      }
      items; // reads names and kinds
    } on PackException {
      rethrow;
    } on Object {
      throw _damaged;
    }
  }
}

/// Ready-made packs that come with the app.
final builtInPacksProvider = FutureProvider((ref) async {
  final files = (await AssetManifest.loadFromAssetBundle(rootBundle))
      .listAssets()
      .where((a) => a.startsWith('assets/packs/'));
  return [
    for (final f in files.sorted(compareAsciiUpperCase))
      Pack.decode(await rootBundle.loadString(f)),
  ];
});

final packActions = Provider(PackActions.new);

class PackActions {
  PackActions(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);

  Future<Pack> present(String profile) =>
      Pack.of(store.db, ref.read(treeProvider).within(profile));

  /// Adds [pack] to [profile], which is created if it gets a [newName]. Call
  /// [undo] with the result to take it back.
  Future<Change> import(Pack pack, String profile, {String? newName}) async {
    final db = store.db, now = DateTime.now().millisecondsSinceEpoch;
    pack.check(db);
    final rows = [
      if (newName != null)
        (
          'profiles',
          <String, Object?>{
            'id': profile,
            'name': newName,
            'sort': now.toDouble(),
          },
        ),
      ...pack.rowsFor(
        db,
        profile,
        pack.matches(await present(profile), profile),
        today: ref.read(todayProvider),
        now: now,
        xp: ref.read(defaultXpProvider(profile)).round(),
      ),
    ];
    return db.transaction(() async {
      final change = await store.writeRows(rows);
      try {
        // Wrong types only show when they are read.
        for (final (table, row) in rows) {
          final found = await db
              .customSelect(
                'SELECT * FROM $table WHERE id = ?',
                variables: [Variable(row['id']! as String)],
              )
              .getSingle();
          db.synced[table]!.map(found.data);
        }
      } on Object {
        throw _damaged;
      }
      return change;
    });
  }

  /// Also takes away tasks that the imported templates created meanwhile.
  Future<void> undo(Change change) async {
    await change.undo();
    final db = store.db, template = db.alias(db.tasks, 'template');
    final left =
        await (db.select(db.tasks).join([
              innerJoin(
                template,
                template.id.equalsExp(db.tasks.templateId) & template.deleted,
              ),
            ])..where(
              db.tasks.deleted.not() &
                  template.id.isIn([
                    for (final (table, id) in change.touched)
                      if (table == 'tasks') id,
                  ]),
            ))
            .map((r) => r.readTable(db.tasks).id)
            .get();
    await store.write([
      for (final id in left)
        TasksCompanion(id: Value(id), deleted: const Value(true)),
    ]);
  }
}
