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
    final goals = ref.watch(goalsProvider).value?[activityId] ?? <Goal>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Goals',
          trailing: TextButton.icon(
            onPressed: measures.isEmpty ? null : () => _edit(context, ref),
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
                  onTap: () => _edit(context, ref, g),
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

  Future<void> _edit(BuildContext context, WidgetRef ref, [Goal? old]) {
    var measure = measures.firstWhere(
      (m) => m.id == old?.metricId,
      orElse: () => measures.first,
    );
    var period = old?.period ?? Period.week;
    final amount = TextEditingController(
      text: old == null ? '' : formatNumber(measure.toShown(old.value)),
    );
    return showSheet<void>(
      context,
      title: old == null ? 'Neues Goal' : 'Goal ändern',
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) {
          Future<void> save() async {
            final value = parseNumber(amount.text);
            if (value == null || value <= 0) return;
            await ref.read(storeProvider).write([
              GoalsCompanion(
                id: Value(old?.id ?? newId()),
                activityId: Value(activityId),
                metricId: Value(measure.id),
                value: Value(measure.toBase(value)),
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
              TextField(
                controller: amount,
                autofocus: old == null,
                inputFormatters: numberInput,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Zielwert',
                  suffixText: measure.unit,
                ),
                onSubmitted: (_) => save(),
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

/// "12 von 20 km pro Woche" with a bar and the present streak.
class GoalBar extends ConsumerWidget {
  const GoalBar(this.goal, this.measure, {super.key, this.streak = false});

  final Goal goal;
  final Measure measure;
  final bool streak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context), p = ref.watch(progressProvider(goal));
    final done = p.value >= goal.value;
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
                '${measure.format(goal.value)} ${goal.period.per}',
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
                semanticLabel: 'Erreicht',
              ),
          ],
        ),
        LinearProgressIndicator(
          value: (p.value / goal.value).clamp(0, 1),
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
