import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/repeat.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/store.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import '../data/versions.dart';
import 'common.dart';
import 'task_tile.dart';

String momentLabel(int at) => DateFormat(
  'E, d.M.yy HH:mm',
  'de',
).format(DateTime.fromMillisecondsSinceEpoch(at));

/// What was changed in a task, when, and on which device.
class EditsPage extends ConsumerWidget {
  const EditsPage(this.task, {super.key});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edits = ref.watch(editsProvider(task.id)).value;
    final tree = ref.watch(treeProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Verlauf: ${task.name}')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 32),
            children: [
              if (edits != null && edits.isEmpty)
                const EmptyHint(Icons.history, 'Noch keine Änderung'),
              for (final e in edits ?? const <Edit>[])
                ListTile(
                  leading: Icon(
                    e.created && e.table == 'tasks'
                        ? Icons.add_circle_outline
                        : Icons.edit_outlined,
                    color: scheme.onSurfaceVariant,
                  ),
                  title: Text(_describe(ref, tree, e).join('\n')),
                  subtitle: Text(
                    [
                      if (e.at case final at?) momentLabel(at),
                      if (e.device.isNotEmpty)
                        ref.watch(deviceNameProvider(e.device)),
                      if (e.at == null) 'von selbst',
                    ].join(' · '),
                  ),
                  trailing: e.undoable.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Zurücknehmen',
                          icon: const Icon(Icons.undo),
                          onPressed: () async {
                            final store = ref.read(storeProvider);
                            final change = await revert(store, e);
                            if (!context.mounted) return;
                            change.isEmpty
                                ? showMessage(context, 'Das ist schon so')
                                : showUndo(context, 'Zurückgenommen', change);
                          },
                        ),
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  'Was vor dem Update auf diese Version geändert wurde, steht '
                  'hier nur mit dem letzten Stand.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _fields = {
  'title': 'Titel',
  'label': 'Name der Vorlage',
  'notes': 'Notizen',
  'priority': 'Priorität',
  'start': 'Beginn',
  'planned_start': 'Geplant',
  'planned_end': 'Geplantes Ende',
  'due': 'Fällig',
  'in_today': 'In „Heute“',
  'auto_complete': 'Von selbst erledigen',
  'count_external': 'Einträge von überall zählen',
  'estimate': 'Dauer',
  'xp': 'XP',
  'listed': 'In Listen zeigen',
  'rrule': 'Wiederholung',
  'after_done': 'Ab Erledigung wiederholen',
  'backlog': 'Wenn noch einer offen ist',
  'paused_until': 'Pausiert bis',
  'restless': 'Auch während einer Auszeit',
};

const _flags = {
  'in_today', 'auto_complete', 'count_external', 'listed', 'after_done', //
  'restless',
};

const _status = {
  'open': 'Wieder geöffnet',
  'done': 'Erledigt',
  'missed': 'Verpasst',
  'dropped': 'Verworfen',
};

List<String> _describe(WidgetRef ref, Tree tree, Edit e) {
  String value(String field, Object? v) => switch (v) {
    null || '' => 'nichts',
    _ when _flags.contains(field) => v == 1 ? 'ja' : 'nein',
    final int v when field == 'priority' => priorityLabels[v],
    final int v when field == 'estimate' => durationLabel(v),
    final String v when field == 'rrule' => Repeat.parse(v).label,
    final String v when field == 'backlog' =>
      Backlog.values.asNameMap()[v]?.label ?? v,
    final String v
        when const {
          'start', 'planned_start', 'planned_end', 'due', 'paused_until', //
        }.contains(field) =>
      whenLabel(v, tree.today),
    final String v => '„${v.length > 80 ? '${v.substring(0, 80)}…' : v}“',
    _ => '$v',
  };
  String change(String field, [String Function(Object?)? show]) {
    show ??= (v) => value(field, v);
    final now = show(e.now[field]);
    return e.old.containsKey(field) ? '${show(e.old[field])} → $now' : now;
  }

  final gone = e.now['deleted'] == 1;
  if (e.table == 'tasks') {
    return [
      if (e.created) 'Angelegt',
      if (gone) 'Gelöscht',
      if (e.now['deleted'] == 0 && e.old['deleted'] == 1) 'Wiederhergestellt',
      if (e.now['status'] case final String s when !e.created || s != 'open')
        _status[s] ?? s,
      if (e.now.containsKey('parent_id') &&
          (!e.created || e.now['parent_id'] != null))
        'Teil von: ${change('parent_id', (v) => v == null ? 'nichts' : '„${tree.byId[v]?.name ?? 'gelöschter Task'}“')}',
      for (final MapEntry(key: field, value: label) in _fields.entries)
        if (e.now.containsKey(field) && !(e.created && _usual(e.now[field])))
          '$label: ${change(field)}',
    ];
  }
  final row = e.row;
  final (kind, name) = switch (e.table) {
    'task_parents' => ('Teil von', tree.byId[row['parent_id']]?.name),
    'list_entries' => (
      'Liste',
      tree.lists.where((l) => l.id == row['list_id']).firstOrNull?.name,
    ),
    'taggings' => ('Tag', tree.tags[row['tag_id']]?.name),
    'targets' => ('Ziel', _target(ref, row)),
    _ => ('Erinnerung', _reminder(row, tree.today)),
  };
  final title = '$kind ${name == null ? '(gelöscht)' : '„$name“'}';
  if (gone) return ['$title entfernt'];
  if (e.created || e.now['deleted'] == 0) return ['$title hinzugefügt'];
  final measure = _measure(ref, row);
  return [
    '$title geändert',
    if (e.table == 'targets' && e.old.containsKey('value') && measure != null)
      change('value', (v) => measure.amount((v! as num).toDouble())),
  ];
}

/// A new task has all fields, most of them say nothing.
bool _usual(Object? v) =>
    v == null || v == '' || v == 0 || v == Backlog.replace.name;

Measure? _measure(WidgetRef ref, Json row) =>
    (ref.watch(measuresProvider)[row['activity_id']] ?? const [])
        .where((m) => m.id == row['metric_id'])
        .firstOrNull;

String? _target(WidgetRef ref, Json row) {
  final activity = (ref.watch(activitiesProvider).value ?? <Activity>[])
      .where((a) => a.id == row['activity_id'])
      .firstOrNull;
  final amount = _measure(ref, row)?.amount((row['value']! as num).toDouble());
  return activity == null || amount == null ? null : '${activity.name} $amount';
}

String _reminder(Json row, String today) => switch (row['at']) {
  final String at => whenLabel(at, today),
  _ =>
    '${Anchor.values.asNameMap()[row['anchor']]?.label}: '
        '${beforeLabel(row['minutes']! as int)}',
};
