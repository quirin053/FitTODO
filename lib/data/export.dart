import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

import '../core/units.dart';
import 'db.dart';
import 'tracking.dart';

// Entries and tasks for other programs. A backup is something else, see
// Store.snapshot.

Future<
  ({
    List<Tracked> entries,
    List<Metric> metrics,
    Map<String, String> activities,
    List<Task> tasks,
    Map<String, List<String>> tags,
  })
>
_load(Db db) async => (
  entries: await watchTracked(db, db.entries.deleted.not()).first,
  metrics: await (db.select(db.metrics)..where((m) => m.deleted.not())).get(),
  activities: {
    for (final a in await db.select(db.activities).get()) a.id: a.name,
  },
  tasks: await (db.select(db.tasks)..where((t) => t.deleted.not())).get(),
  tags: {
    for (final MapEntry(:key, :value) in groupBy(
      await (db.select(db.taggings).join([
        innerJoin(db.tags, db.tags.id.equalsExp(db.taggings.tagId)),
      ])..where(db.taggings.deleted.not() & db.tags.deleted.not())).get(),
      (r) => r.readTable(db.taggings).owner,
    ).entries)
      key: [for (final r in value) r.readTable(db.tags).name]..sort(),
  },
);

String _time(int at) =>
    DateFormat('HH:mm').format(DateTime.fromMillisecondsSinceEpoch(at));

/// Without the noise of binary fractions.
num _clean(double v) {
  final rounded = double.parse(v.toStringAsFixed(6));
  return rounded == rounded.roundToDouble() ? rounded.round() : rounded;
}

/// One line per set and one column per metric, readable by a German Excel.
Future<String> exportCsv(Db db) async {
  final data = await _load(db);
  final used = {for (final t in data.entries) ...t.values.keys};
  final metrics = [
    for (final m in data.metrics)
      if (used.contains(m.id)) Measure(m),
  ];
  final titles = {for (final t in data.tasks) t.id: t.title};
  String line(Iterable<String> cells) => [
    for (final c in cells)
      c.contains(RegExp('[;"\r\n]')) ? '"${c.replaceAll('"', '""')}"' : c,
  ].join(';');
  return [
    '\uFEFF${line(['Tag', 'Beginn', 'Ende', 'Activity', 'Task', 'Satz', for (final m in metrics) m.title, 'Tags', 'Notiz'])}',
    for (final t in data.entries.reversed)
      for (final (i, set) in t.sets.indexed)
        line([
          t.entry.day,
          _time(t.entry.startedAt),
          _time(t.entry.endedAt),
          data.activities[t.entry.activityId] ?? '',
          titles[t.entry.taskId] ?? '',
          '${i + 1}',
          for (final m in metrics)
            switch (set[m.id]) {
              final v? when m.metric.kind == MetricKind.choice => m.format(v),
              final v? => '${_clean(m.toShown(v))}'.replaceFirst('.', ','),
              null => '',
            },
          (data.tags[t.entry.id] ?? const []).join(', '),
          t.entry.note,
        ]),
    '',
  ].join('\r\n');
}

/// Values are in the base units listed under "units".
Future<String> exportJson(Db db) async {
  final data = await _load(db);
  final metrics = {for (final m in data.metrics) m.id: m};
  final titles = {for (final t in data.tasks) t.id: t.title};
  String? iso(int? at) => at == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(at).toIso8601String();
  return const JsonEncoder.withIndent('  ').convert({
    'units': {for (final m in data.metrics) m.name: m.dimension.base ?? m.unit},
    'answers': {
      for (final m in data.metrics)
        if (Measure(m).answers case final answers?)
          m.name: {
            for (final MapEntry(:key, :value) in answers.all.entries)
              '${key.round()}': value,
          },
    },
    'entries': [
      for (final t in data.entries.reversed)
        {
          'day': t.entry.day,
          'start': iso(t.entry.startedAt),
          'end': iso(t.entry.endedAt),
          'activity': data.activities[t.entry.activityId],
          'task': titles[t.entry.taskId],
          'tags': data.tags[t.entry.id] ?? const [],
          'note': t.entry.note,
          'sets': [
            for (final s in t.sets)
              {
                for (final MapEntry(:key, :value) in s.entries)
                  metrics[key]?.name ?? key: _clean(value),
              },
          ],
        },
    ],
    'tasks': [
      for (final t in data.tasks)
        {
          'id': t.id,
          'title': t.title,
          'notes': t.notes,
          'parent': t.parentId,
          'template': t.isTemplate,
          'status': t.status.name,
          'closed': iso(t.closedAt),
          'priority': t.priority,
          'tags': data.tags[t.id] ?? const [],
          'start': t.start,
          'plannedStart': t.plannedStart,
          'plannedEnd': t.plannedEnd,
          'due': t.due,
        },
    ],
  });
}
