import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import 'common.dart';
import 'fields.dart';
import 'icons.dart';
import 'repeat_sheet.dart';
import 'tracking_sheet.dart';

/// What the activities of a task still need.
class TargetsSection extends ConsumerWidget {
  const TargetsSection(this.task, {super.key});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider), actions = ref.watch(taskActions);
    final targets = tree.targetsOf(task);
    final activities = [
      for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
        if (targets.any((t) => t.activityId == a.id)) a,
    ];
    final template = task.isTemplate ? task : tree.byId[task.templateId];
    final hasParts = targets.isNotEmpty || tree.childrenOf(task).isNotEmpty;
    // Small enough for both to share a line on most phones.
    Widget toggle(
      String label,
      String hint,
      bool on,
      TasksCompanion Function(Value<bool>) set,
    ) => FilterChip(
      label: Text(label),
      labelStyle: Theme.of(context).textTheme.labelMedium,
      labelPadding: EdgeInsets.zero,
      showCheckmark: false,
      tooltip: hint,
      selected: on,
      onSelected: (v) => actions.update(task, set(Value(v))),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Ziele',
          trailing: TextButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Activity'),
            onPressed: () => _add(context, ref),
          ),
        ),
        for (final a in activities)
          Padding(
            key: ValueKey(a.id),
            padding: const EdgeInsets.only(bottom: 6),
            child: Card(
              child: ListTile(
                leading: IconBadge(a.icon, a.color),
                title: Text(a.name),
                subtitle: Text(
                  [
                    for (final t in targets)
                      if (t.activityId == a.id) targetLabel(ref, tree, t),
                  ].join(' · '),
                ),
                trailing: task.isTemplate
                    ? null
                    : IconButton.filledTonal(
                        tooltip: 'Tracken',
                        icon: const Icon(Icons.play_arrow),
                        onPressed: () => showTracking(
                          context,
                          activityId: a.id,
                          taskId: task.id,
                        ),
                      ),
                onTap: () => _edit(context, ref, a),
              ),
            ),
          ),
        if (hasParts)
          Wrap(
            spacing: 8,
            children: [
              toggle(
                'Automatisch abschließen',
                'Sobald Subtasks und Ziele erfüllt sind',
                task.autoComplete,
                (v) => TasksCompanion(autoComplete: v),
              ),
              if (targets.isNotEmpty)
                toggle(
                  'Außerhalb Erfasstes zählt mit',
                  'Auch frei oder aus anderen Tasks getrackt',
                  task.countExternal,
                  (v) => TasksCompanion(countExternal: v),
                ),
            ],
          ),
        if (task.countExternal &&
            targets.isNotEmpty &&
            template?.rrule != null &&
            !template!.afterDone &&
            template.backlog == Backlog.stack)
          const Warning(stackWarning),
      ],
    );
  }

  void _add(BuildContext context, WidgetRef ref) {
    final all = ref.read(ownActivitiesProvider);
    showSheet<void>(
      context,
      title: 'Welche Activity?',
      builder: (_) => Column(
        children: [
          if (all.isEmpty)
            const Text('Activities legst du im Bereich „Activities“ an.'),
          for (final a in all)
            if (!a.archived)
              SheetAction(
                appIcons[a.icon] ?? Icons.bolt,
                a.name,
                () => _edit(context, ref, a),
              ),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Activity a) async {
    final amounts = [
      for (final m in ref.read(measuresProvider)[a.id] ?? <Measure>[])
        if (m.metric.kind != MetricKind.choice) m,
    ];
    final old = {
      for (final t in ref.read(treeProvider).targetsOf(task))
        if (t.activityId == a.id) t.metricId: t,
    };
    final fields = {
      for (final m in amounts)
        m.id: TextEditingController(
          text: old[m.id] == null
              ? ''
              : formatNumber(m.toShown(old[m.id]!.value)),
        ),
    };
    final saved = await showSheet<bool>(
      context,
      title: a.name,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final (i, m) in amounts.indexed)
            TextField(
              controller: fields[m.id],
              autofocus: i == 0,
              inputFormatters: numberInput,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Ziel für ${m.name}',
                suffixText: m.unit,
              ),
              onSubmitted: (_) => Navigator.pop(context, true),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              if (old.isNotEmpty)
                TextButton(
                  onPressed: () {
                    for (final f in fields.values) {
                      f.clear();
                    }
                    Navigator.pop(context, true);
                  },
                  child: const Text('Entfernen'),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Übernehmen'),
              ),
            ],
          ),
        ],
      ),
    );
    if (saved != true) return;
    final change = await ref.read(storeProvider).write([
      for (final m in amounts)
        if (parseNumber(fields[m.id]!.text) case final v? when v > 0)
          TaskActions.target(task.id, a.id, m.id, m.toBase(v))
        else if (old[m.id] case final t?)
          TargetsCompanion(id: Value(t.id), deleted: const Value(true)),
    ]);
    if (context.mounted) showUndo(context, 'Ziele geändert', change);
  }
}

/// "10/30 min", or just the goal in templates.
String targetLabel(WidgetRef ref, Tree tree, Target t) {
  final m = (ref.watch(measuresProvider)[t.activityId] ?? [])
      .where((m) => m.id == t.metricId)
      .firstOrNull;
  if (m == null) return '';
  final done = tree.tracked[t.id];
  return done == null || done == 0
      ? m.amount(t.value)
      : '${formatNumber(m.toShown(done))}/${m.amount(t.value)}';
}
