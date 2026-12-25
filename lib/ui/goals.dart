import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/period.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import 'common.dart';
import 'fields.dart';

/// Section of the activity page. Tap to change, swipe to delete.
class GoalSection extends ConsumerWidget {
  const GoalSection(this.activityId, this.measures, {super.key});

  final String activityId;
  final List<Measure> measures;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measures = [
      for (final m in this.measures)
        if (m.metric.kind != MetricKind.choice) m,
    ];
    final goals = ref.watch(goalsProvider).value?[activityId] ?? <Goal>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Goals',
          trailing: TextButton.icon(
            onPressed: measures.isEmpty
                ? null
                : () => _edit(context, ref, measures),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Goal'),
          ),
        ),
        for (final g in goals)
          if (measures.where((m) => m.id == g.metricId).firstOrNull
              case final m?)
            Dismissible(
              key: ValueKey(g.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete_outline),
              ),
              confirmDismiss: (_) async {
                final change = await ref.read(storeProvider).write([
                  GoalsCompanion(id: Value(g.id), deleted: const Value(true)),
                ]);
                if (context.mounted) showUndo(context, 'Goal gelöscht', change);
                return false;
              },
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _edit(context, ref, measures, g),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: GoalBar(g, m, streak: true),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    List<Measure> measures, [
    Goal? old,
  ]) {
    var measure = measures.firstWhere(
      (m) => m.id == old?.metricId,
      orElse: () => measures.first,
    );
    var period = old?.period ?? Period.week;
    String shown(double? v) =>
        v == null ? '' : formatNumber(measure.toShown(v));
    final least = TextEditingController(
      text: old == null || old.value == 0 ? '' : shown(old.value),
    );
    final most = TextEditingController(text: shown(old?.most));
    var wrong = false;
    return showSheet<void>(
      context,
      title: old == null ? 'Neues Goal' : 'Goal ändern',
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) {
          Future<void> save() async {
            final from = parseNumber(least.text) ?? 0,
                to = parseNumber(most.text);
            if (from < 0 || (to == null ? from == 0 : to < from)) {
              return setState(() => wrong = true);
            }
            await ref.read(storeProvider).write([
              GoalsCompanion(
                id: Value(old?.id ?? newId()),
                activityId: Value(activityId),
                metricId: Value(measure.id),
                value: Value(measure.toBase(from)),
                most: Value(to == null ? null : measure.toBase(to)),
                period: Value(period),
              ),
            ]);
            if (sheet.mounted) Navigator.pop(sheet);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (measures.length > 1)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in measures)
                      ChoiceChip(
                        label: Text(m.name),
                        selected: m.id == measure.id,
                        onSelected: (_) => setState(() => measure = m),
                      ),
                  ],
                ),
              Row(
                spacing: 12,
                children: [
                  for (final (label, field) in [
                    ('Mindestens', least),
                    ('Höchstens', most),
                  ])
                    Expanded(
                      child: TextField(
                        controller: field,
                        autofocus: old == null && field == least,
                        inputFormatters: numberInput,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: label,
                          suffixText: measure.unit,
                        ),
                        onSubmitted: (_) => save(),
                      ),
                    ),
                ],
              ),
              if (wrong)
                Text(
                  'Gib einen Wert an, oder einen Bereich von klein nach groß.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in Period.values)
                    ChoiceChip(
                      label: Text(p.per),
                      selected: p == period,
                      onSelected: (_) => setState(() => period = p),
                    ),
                ],
              ),
              FilledButton(onPressed: save, child: const Text('Speichern')),
            ],
          );
        },
      ),
    );
  }
}

/// "12 von 20 km pro Woche" with a bar and the present streak. With a limit
/// "1 von höchstens 2 × pro Tag" or "7,5 von 7 bis 9 h pro Tag".
class GoalBar extends ConsumerWidget {
  const GoalBar(this.goal, this.measure, {super.key, this.streak = false});

  final Goal goal;
  final Measure measure;
  final bool streak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context), p = ref.watch(progressProvider(goal));
    final bounds = goal.bounds, most = goal.most;
    final exceeded = bounds.exceeded(p.value);
    // Without entries only a sum is known.
    final done =
        bounds.contains(p.value) &&
        (p.value > 0 || measure.metric.aggregation == Aggregation.sum);
    final wanted = [
      if (goal.value > 0 && most != null)
        '${formatNumber(measure.toShown(goal.value))} bis'
      else if (most != null)
        'höchstens',
      measure.amount(most ?? goal.value),
    ].join(' ');
    final full = most ?? goal.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Row(
          spacing: 6,
          children: [
            Expanded(
              child: Text(
                '${formatNumber(measure.toShown(p.value))} von '
                '$wanted ${goal.period.per}',
                style: streak
                    ? theme.textTheme.titleSmall
                    : theme.textTheme.bodySmall,
              ),
            ),
            if (done)
              Icon(
                Icons.check_circle,
                size: 16,
                color: theme.colorScheme.primary,
                semanticLabel: most == null ? 'Erreicht' : 'Eingehalten',
              ),
            if (exceeded)
              Icon(
                Icons.error_outline,
                size: 16,
                color: theme.colorScheme.error,
                semanticLabel: 'Überschritten',
              ),
          ],
        ),
        LinearProgressIndicator(
          value: full > 0 ? (p.value / full).clamp(0, 1) : (exceeded ? 1 : 0),
          color: exceeded ? theme.colorScheme.error : null,
          minHeight: streak ? 8 : 4,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
        ),
        if (streak && p.streak.best > 0 && goal.period != Period.total)
          StreakLabel(
            p.streak,
            p.streak.best == 1 ? goal.period.label : goal.period.many,
          ),
      ],
    );
  }
}

/// "Serie 4 · beste 9 Wochen".
class StreakLabel extends StatelessWidget {
  const StreakLabel(this.streak, this.unit, {super.key});

  final Streak streak;
  final String unit;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      const Icon(Icons.local_fire_department_outlined, size: 18),
      Text('Serie ${streak.now} · beste ${streak.best} $unit'.trimRight()),
    ],
  );
}
