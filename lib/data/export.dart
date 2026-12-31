import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/dates.dart';
import '../core/units.dart';
import 'db.dart';
import 'folder.dart';
import 'providers.dart';
import 'store.dart';
import 'tracking.dart';
import 'tree.dart';

// Entries and tasks for other programs. A backup is something else, see
// Store.pages.

String _time(int at) =>
    DateFormat('HH:mm').format(DateTime.fromMillisecondsSinceEpoch(at));

String? _iso(int? at) => at == null
    ? null
    : DateTime.fromMillisecondsSinceEpoch(at).toIso8601String();

/// Without the noise of binary fractions.
num _clean(double v) {
  final rounded = double.parse(v.toStringAsFixed(6));
  return rounded == rounded.roundToDouble() ? rounded.round() : rounded;
}

/// Readable by a German Excel.
String _csv(Iterable<String> cells) => [
  for (final c in cells)
    c.contains(RegExp('[;"\r\n]')) ? '"${c.replaceAll('"', '""')}"' : c,
].join(';');

const _byHand = '%% Schreibt FitTODO. Änderungen hier gehen verloren. %%';

/// Everything that is needed to write files for others. Entries are read month
/// by month, there may be too many to hold.
class Export {
  Export._(
    this._db,
    this._tree,
    this._activities,
    this._metrics,
    this._measures,
    this._months,
    this._dayStart,
  );

  static Future<Export> load(Db db) async {
    final metrics = await (db.select(
      db.metrics,
    )..where((m) => m.deleted.not())).get();
    final byId = {for (final m in metrics) m.id: m};
    final measures = <String, List<Measure>>{};
    for (final a
        in await (db.select(db.activityMetrics)
              ..where((a) => a.deleted.not())
              ..orderBy([(a) => OrderingTerm(expression: a.sort)]))
            .get()) {
      if (byId[a.metricId] case final m?) {
        (measures[a.activityId] ??= []).add(Measure(m, a));
      }
    }
    return Export._(
      db,
      await watchWholeTree(db).first,
      {for (final a in await db.select(db.activities).get()) a.id: a.name},
      metrics,
      measures,
      [
        for (final r
            in await db
                .customSelect(
                  'SELECT DISTINCT substr(day, 1, 7) AS month FROM entries '
                  'WHERE deleted = 0 ORDER BY month',
                )
                .get())
          r.read('month'),
      ],
      int.tryParse(
            (await (db.select(
                      db.settings,
                    )..where((s) => s.id.equals('dayStart'))).getSingleOrNull())
                    ?.value ??
                '',
          ) ??
          0,
    );
  }

  final Db _db;
  final Tree _tree;
  final Map<String, String> _activities;
  final List<Metric> _metrics;
  final Map<String, List<Measure>> _measures;

  /// Those with entries, such as "2026-12", the first one first.
  final List<String> _months;
  final int _dayStart;

  /// The entries of a month, the first one first.
  Future<List<Tracked>> _of(String month) async {
    final day = _db.entries.day;
    final all = await watchTracked(
      _db,
      day.isBiggerOrEqualValue(month) & day.isSmallerThanValue('$month~'),
    ).first;
    return all.reversed.toList();
  }

  List<String> _tagNames(Iterable<String> ids) =>
      [for (final id in ids) ?_tree.tags[id]?.name]..sort();

  late final _lists = {for (final l in _tree.lists) l.id: l.name};

  String _listNames(Task t) => [
    for (final l in _tree.lists)
      if (_tree.listsOf(t).contains(l.id)) l.name,
  ].join(', ');

  /// One line per set and one column per metric.
  Stream<String> entriesCsv() async* {
    final used = {
      for (final r
          in await _db
              .customSelect(
                'SELECT DISTINCT metric_id FROM entry_values v '
                'JOIN entries e ON e.id = v.entry_id '
                'WHERE v.deleted = 0 AND e.deleted = 0',
              )
              .get())
        r.read<String>('metric_id'),
    };
    final metrics = [
      for (final m in _metrics)
        if (used.contains(m.id)) Measure(m),
    ];
    yield '\uFEFF${_csv(['Tag', 'Beginn', 'Ende', 'Activity', 'Task', 'Satz', for (final m in metrics) m.title, 'Tags', 'Notiz'])}\r\n';
    for (final month in _months) {
      yield [
        for (final t in await _of(month))
          for (final (i, set) in t.sets.indexed)
            '${_csv([t.entry.day, _time(t.entry.startedAt), _time(t.entry.endedAt), _activities[t.entry.activityId] ?? '', _tree.byId[t.entry.taskId]?.title ?? '', '${i + 1}', for (final m in metrics) switch (set[m.id]) {
                final v? when m.metric.kind == MetricKind.choice => m.format(v),
                final v? => '${_clean(m.toShown(v))}'.replaceFirst('.', ','),
                null => '',
              }, _tagNames(t.tags).join(', '), t.entry.note])}\r\n',
      ].join();
    }
  }

  /// One line per task, without templates.
  Stream<String> tasksCsv() async* {
    yield '\uFEFF${_csv(const ['Titel', 'Stand', 'Listen', 'Teil von', 'Tags', 'Priorität', 'Beginn', 'Geplant', 'Ende', 'Fällig', 'Dauer in min', 'Angelegt', 'Abgeschlossen', 'XP', 'Notizen'])}\r\n';
    String day(int? at) => (_iso(at) ?? '').split('.').first;
    yield [
      for (final t in _tree.byId.values)
        if (!t.isTemplate)
          '${_csv([
            t.title,
            switch (t.status) {
              Status.open => 'offen',
              Status.done => 'erledigt',
              Status.missed => 'verpasst',
              Status.dropped => 'verworfen',
            },
            _listNames(t),
            [for (final p in _tree.parentsOf(t)) p.title].join(', '),
            _tagNames(_tree.tagsOn(t.id)).join(', '),
            '${t.priority}',
            t.start ?? '',
            t.plannedStart ?? '',
            t.plannedEnd ?? '',
            t.due ?? '',
            if (t.estimate case final s?) '${s ~/ 60}' else '',
            day(t.since == 0 ? null : t.since),
            day(t.closedAt),
            '${t.xp}',
            t.notes,
          ])}\r\n',
    ].join();
  }

  /// Values are in the base units listed under "units".
  Stream<String> json() async* {
    final names = {for (final m in _metrics) m.id: m.name};
    String fields(Map<String, Object?> all) =>
        jsonEncode(all).replaceFirst(RegExp(r'\}$'), '');
    var first = true;
    String item(Object? value) {
      final text = '${first ? '\n' : ',\n'}${jsonEncode(value)}';
      first = false;
      return text;
    }

    yield fields({
      'units': {for (final m in _metrics) m.name: m.dimension.base ?? m.unit},
      'answers': {
        for (final m in _metrics)
          if (Measure(m).answers case final answers?)
            m.name: {
              for (final MapEntry(:key, :value) in answers.all.entries)
                '${key.round()}': value,
            },
      },
    });
    yield ',"entries":[';
    for (final month in _months) {
      yield [
        for (final t in await _of(month))
          item({
            'day': t.entry.day,
            'start': _iso(t.entry.startedAt),
            'end': _iso(t.entry.endedAt),
            'activity': _activities[t.entry.activityId],
            'task': _tree.byId[t.entry.taskId]?.title,
            'tags': _tagNames(t.tags),
            'note': t.entry.note,
            'sets': [
              for (final s in t.sets)
                {
                  for (final MapEntry(:key, :value) in s.entries)
                    names[key] ?? key: _clean(value),
                },
            ],
          }),
      ].join();
    }
    first = true;
    yield '],"tasks":[';
    yield [
      for (final t in _tree.byId.values)
        item({
          'id': t.id,
          'title': t.title,
          'notes': t.notes,
          'parent': t.parentId,
          'lists': [for (final e in _tree.entriesOf(t)) ?_lists[e.listId]],
          'template': t.isTemplate,
          'status': t.status.name,
          'closed': _iso(t.closedAt),
          'priority': t.priority,
          'tags': _tagNames(_tree.tagsOn(t.id)),
          'start': t.start,
          'plannedStart': t.plannedStart,
          'plannedEnd': t.plannedEnd,
          'due': t.due,
        }),
    ].join();
    yield ']}\n';
  }

  /// Open tasks by list, in the format of the Tasks plugin of Obsidian.
  String tasksMarkdown() {
    final out = StringBuffer('$_byHand\n\n# Tasks\n');
    final compare = _tree.comparator(SortMode.manual);
    void write(Task t, int depth, Set<String> above) {
      if (t.status != Status.open || above.contains(t.id)) return;
      final indent = '    ' * depth;
      String date(String sign, String? when) =>
          when == null ? '' : ' $sign ${dayPart(when)}';
      final time = switch (t.plannedStart) {
        final w? => timePart(w),
        _ => null,
      };
      out.writeln(
        '$indent- [ ] ${time == null ? '' : '$time '}${_line(t.title)}'
        '${[for (final tag in _tagNames(_tree.tagsOn(t.id))) ' #${tag.replaceAll(RegExp(r'[\s#]+'), '-')}'].join()}'
        '${const ['', ' 🔽', ' 🔼', ' ⏫'][t.priority]}'
        '${date('🛫', t.start)}${date('⏳', t.plannedStart)}'
        '${date('📅', t.due)}',
      );
      for (final l in t.notes.trim().split('\n')) {
        if (l.trim().isNotEmpty) out.writeln('$indent    ${l.trimRight()}');
      }
      for (final c in _tree.childrenOf(t).sorted(compare)) {
        write(c, depth + 1, {...above, t.id});
      }
    }

    final open = [
      for (final t in _tree.tasks)
        if (t.status == Status.open) t,
    ];
    void section(String title, int depth, String? list) {
      final here = [
        for (final t in open)
          if (list == null
              ? _tree.listsOf(t).isEmpty && _tree.parentsOf(t).isEmpty
              : _tree.entriesOf(t).any((e) => e.listId == list))
            t,
      ]..sort(_tree.comparator(SortMode.manual, list));
      if (here.isEmpty && list == null) return;
      out.writeln('\n${'#' * (depth + 2).clamp(2, 6)} ${_line(title)}\n');
      for (final t in here) {
        write(t, 0, const {});
      }
    }

    section('Ohne Liste', 0, null);
    for (final (l, depth) in flattenLists(_tree.lists)) {
      section(l.name, depth, l.id);
    }
    return '$out';
  }

  /// What was done and tracked, by month such as "2026-12".
  Stream<(String, String)> diary() async* {
    final done = <String, Map<String, List<Task>>>{};
    for (final t in _tree.byId.values) {
      if (t.isTemplate || t.status != Status.done) continue;
      final at = DateTime.fromMillisecondsSinceEpoch(t.closedAt ?? 0);
      final day = todayAt(at, _dayStart);
      ((done[day.substring(0, 7)] ??= {})[day] ??= []).add(t);
    }
    final month = DateFormat('MMMM yyyy', 'de');
    final weekday = DateFormat('EEEE, d. MMMM', 'de');
    for (final m in {..._months, ...done.keys}.toList()..sort()) {
      final days = groupBy(await _of(m), (t) => t.entry.day);
      final out = StringBuffer(
        '$_byHand\n\n# ${month.format(DateTime.parse('$m-01'))}\n',
      );
      final tasks = done[m] ?? const {};
      for (final day in {...days.keys, ...tasks.keys}.toList()..sort()) {
        out.writeln('\n## ${weekday.format(DateTime.parse(day))}\n');
        for (final t in (tasks[day] ?? const <Task>[]).sortedBy<num>(
          (t) => t.closedAt ?? 0,
        )) {
          final lists = _listNames(t);
          out.writeln(
            '- [x] ${_line(t.title)}${lists.isEmpty ? '' : ' ($lists)'}',
          );
        }
        for (final t in days[day] ?? const <Tracked>[]) {
          final what = _activities[t.entry.activityId] ?? '';
          final task = _tree.byId[t.entry.taskId]?.title ?? '';
          final values = t.describe(_measures[t.entry.activityId] ?? const []);
          out.writeln(
            '- ${_time(t.entry.startedAt)} ${_line([what, task].where((s) => s.isNotEmpty).join(', '))}'
            '${values.isEmpty ? '' : ': $values'}'
            '${t.entry.note.isEmpty ? '' : ' (${_line(t.entry.note)})'}',
          );
        }
      }
      yield (m, '$out');
    }
  }
}

String _line(String text) => text.trim().replaceAll(RegExp(r'\s*\n\s*'), ' ');

enum ExportFormat {
  md('Markdown', 'Offene Tasks und ein Tagebuch je Monat, für Obsidian'),
  csv('CSV', 'Tasks und Einträge, für Excel'),
  json('JSON', 'Tasks und Einträge, für eigene Skripte');

  const ExportFormat(this.label, this.hint);
  final String label, hint;
}

/// Settings of this device: folder, days between two exports with 0 for every
/// hour, what to write, when that last happened and what went wrong.
typedef ExportState = ({
  String? folder,
  int days,
  Set<ExportFormat> formats,
  int? last,
  String? error,
});

const _keys = [
  'exportDir', 'exportDays', 'exportFormats', 'exportLast', 'exportError', //
];

ExportState _state(Map<String, String> local) => (
  folder: local['exportDir'],
  days: int.tryParse(local['exportDays'] ?? '') ?? 1,
  formats: {
    for (final f in (local['exportFormats'] ?? 'md').split(' '))
      ?ExportFormat.values.asNameMap()[f],
  },
  last: int.tryParse(local['exportLast'] ?? ''),
  error: local['exportError'],
);

final exportProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.isIn(_keys))).watch().map(
    (rows) => _state({for (final r in rows) r.key: r.value}),
  );
});

/// Own folder, so that no file of somebody else is ever replaced.
const exportFolder = 'FitTODO';

/// Writes readable files if it is time and something has changed.
Future<void> autoExport(Store store, {DateTime? now}) async {
  final s = _state({for (final k in _keys) k: ?await store.local(k)});
  final path = s.folder;
  if (path == null || s.formats.isEmpty) return;
  now ??= DateTime.now();
  if (s.last case final last?) {
    final before = DateTime.fromMillisecondsSinceEpoch(last);
    if (s.days == 0
        ? now.difference(before).inMinutes.abs() < 60
        : daysBetween(dayOf(before), dayOf(now)) < s.days) {
      return;
    }
  }
  // Moves on with every change, from here or from another device.
  final state = store.clock.last;
  try {
    final folder = Folder(path);
    if (!await folder.exists()) throw const FileSystemException();
    if (await store.local('exportState') != state) {
      final export = await Export.load(store.db);
      Future<void> write(String name, Stream<String> parts) =>
          folder.writeAll('$exportFolder/$name', parts);
      if (s.formats.contains(ExportFormat.md)) {
        await write('Tasks.md', Stream.value(export.tasksMarkdown()));
        // Old months hardly ever change, others would sync them again.
        final there = {...await folder.files('$exportFolder/Tagebuch')};
        await for (final (month, text) in export.diary()) {
          final name = '$month.md', path = 'Tagebuch/$name';
          if (there.contains(name) &&
              await folder.read('$exportFolder/$path') == text) {
            continue;
          }
          await write(path, Stream.value(text));
        }
      }
      if (s.formats.contains(ExportFormat.csv)) {
        await write('Tasks.csv', export.tasksCsv());
        await write('Einträge.csv', export.entriesCsv());
      }
      if (s.formats.contains(ExportFormat.json)) {
        await write('fittodo.json', export.json());
      }
      await store.setLocal('exportState', state);
    }
    await store.setLocal('exportLast', '${now.millisecondsSinceEpoch}');
    if (s.error != null) await store.setLocal('exportError', null);
  } on FileSystemException {
    if (s.error == null) {
      await store.setLocal('exportError', 'Kein Zugriff auf den Ordner');
    }
  }
}
