import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/period.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/goals.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import 'common.dart';
import 'fields.dart';
import 'gains.dart';
import 'icons.dart';
import 'tags.dart';

/// Section of the activity page. Goals that count several activities appear at
/// each of them.
class GoalSection extends ConsumerWidget {
  const GoalSection(this.activity, {super.key});

  final Activity activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionTitle(
        'Goals',
        trailing: TextButton.icon(
          onPressed: () => editGoal(context, activityId: activity.id),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Goal'),
        ),
      ),
      for (final g in [
        ...ref.watch(goalsProvider).value?[activity.id] ?? <Goal>[],
        ...ref.watch(sharedGoalsProvider(activity)),
      ])
        GoalCard(g, titled: g.isWide || g.name.isNotEmpty || g.tagId != null),
    ],
  );
}

/// Goals that count several activities.
class WideGoals extends ConsumerWidget {
  const WideGoals({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionTitle(
        'Goals über mehrere Activities',
        trailing: TextButton.icon(
          onPressed: () => editGoal(context),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Goal'),
        ),
      ),
      for (final g in ref.watch(wideGoalsProvider))
        GoalCard(
          g,
          titled: true,
          compact: ref.watch(compactProvider(AppArea.activities)),
        ),
    ],
  );
}

/// Tap to change, swipe to delete.
class GoalCard extends ConsumerWidget {
  const GoalCard(
    this.goal, {
    super.key,
    required this.titled,
    this.compact = false,
  });

  final Goal goal;

  /// Whether it says what it counts.
  final bool titled;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(goalNamesProvider).of(goal);
    if (name == null || ref.watch(goalMeasureProvider(goal)) == null) {
      return const SizedBox();
    }
    return Dismissible(
      key: ValueKey(goal.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline),
      ),
      confirmDismiss: (_) async {
        final change = await ref.read(storeProvider).write([
          GoalsCompanion(id: Value(goal.id), deleted: const Value(true)),
        ]);
        if (context.mounted) showUndo(context, 'Goal gelöscht', change);
        return false;
      },
      child: Card(
        margin: EdgeInsets.only(bottom: compact ? 4 : 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => editGoal(context, old: goal),
          child: Padding(
            padding: compact
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 4)
                : const EdgeInsets.all(14),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: GoalBar(
                    goal,
                    detailed: !compact,
                    compact: compact,
                    title: titled ? name : null,
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.redeem, size: 18),
                  label: Text(switch (goalGains(
                    ref.watch(treeProvider),
                    goal,
                  )) {
                    '' => 'Belohnung',
                    final gains => gains,
                  }),
                  onPressed: () => editGoalGains(context, goal),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A new goal belongs to [activityId], or without one to whatever is chosen.
Future<void> editGoal(BuildContext context, {Goal? old, String? activityId}) =>
    showSheet<void>(
      context,
      title: old == null ? 'Neues Goal' : 'Goal ändern',
      builder: (_) => _GoalForm(old, old?.activityId ?? activityId ?? ''),
    );

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm(this.old, this.activityId);

  final Goal? old;

  /// Empty for a goal of several.
  final String activityId;

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  late final Goal? _old = widget.old;
  late final bool _wide = widget.activityId.isEmpty;
  late final _name = TextEditingController(text: _old?.name);
  late final _activities = {
    ...?_old?.activities.split(' ').where((id) => id.isNotEmpty),
  };
  late String? _folder = _old?.folderId, _tag = _old?.tagId;
  late var _counts = _old?.counts ?? (_wide ? GoalCount.days : GoalCount.value);
  late String? _metric = _old?.metricId;
  late var _period = _old?.period ?? Period.week;
  late final _least = TextEditingController(
    text: _old == null || _old.value == 0 ? '' : _shown(_old.value),
  );
  late final _most = TextEditingController(text: _shown(_old?.most));
  String? _wrong;

  @override
  void dispose() {
    for (final c in [_name, _least, _most]) {
      c.dispose();
    }
    super.dispose();
  }

  /// In the unit that the goal had when it was opened.
  String _shown(double? v) => v == null
      ? ''
      : formatNumber(ref.read(goalMeasureProvider(_old!))?.toShown(v) ?? v);

  /// What can be counted, a choice between names is no amount.
  List<Measure> get _measures {
    final all = ref.read(measuresProvider);
    if (!_wide) {
      return [
        for (final m in all[widget.activityId] ?? const <Measure>[])
          if (m.metric.kind != MetricKind.choice) m,
      ];
    }
    final any = _activities.isEmpty && _folder == null;
    final used = {
      for (final a in ref.read(ownActivitiesProvider))
        if (any || _activities.contains(a.id) || _inFolder(a))
          for (final m in all[a.id] ?? const <Measure>[]) m.id,
    };
    return [
      for (final m in ref.read(metricsProvider).value ?? <Metric>[])
        if (used.contains(m.id) && m.kind != MetricKind.choice) Measure(m),
    ];
  }

  bool _inFolder(Activity a) => _folder != null && a.folderId == _folder;

  /// Null if nothing can be counted.
  Measure? _measureIn(List<Measure> measures) =>
      tallies[_counts] ??
      measures.where((m) => m.id == _metric).firstOrNull ??
      measures.firstOrNull;

  Future<void> _save() async {
    final from = parseNumber(_least.text) ?? 0, to = parseNumber(_most.text);
    final measure = _measureIn(_measures);
    final wrong =
        _wide && _activities.isEmpty && _folder == null && _tag == null
        ? 'Wähle mindestens eine Activity, einen Ordner oder ein Tag.'
        : measure == null
        ? 'Diese Activities haben keine Metrik. Zähle Einträge oder Tage.'
        : from < 0 || (to == null ? from == 0 : to < from)
        ? 'Gib einen Wert an, oder einen Bereich von klein nach groß.'
        : null;
    if (wrong != null) return setState(() => _wrong = wrong);
    Navigator.pop(context);
    await ref.read(storeProvider).write([
      GoalsCompanion(
        id: Value(_old?.id ?? newId()),
        name: Value(_name.text.trim()),
        activityId: Value(widget.activityId),
        activities: Value(_activities.join(' ')),
        folderId: Value(_folder),
        tagId: Value(_tag),
        profile: _old == null
            ? Value(ref.read(profileProvider))
            : const Value.absent(),
        counts: Value(_counts),
        metricId: Value(_counts == GoalCount.value ? measure!.id : ''),
        value: Value(measure!.toBase(from)),
        most: Value(to == null ? null : measure.toBase(to)),
        period: Value(_period),
        // What was earned under the old terms stays.
        rewardFrom: _old?.rewardFrom == null
            ? const Value.absent()
            : Value(_period.startOf(ref.read(todayProvider))),
      ),
    ]);
  }

  Future<void> _pickTag() async {
    final picked = await showSheet<String>(
      context,
      title: 'Nur mit Tag',
      builder: (sheet) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final t in ref.read(treeProvider).tags.values)
            TagChip(
              t,
              selected: t.id == _tag,
              onTap: () => Navigator.pop(sheet, t.id),
            ),
          if (ref.read(treeProvider).tags.isEmpty)
            const Text('Tags legst du an Tasks und Activities an.'),
        ],
      ),
    );
    if (picked != null && mounted) setState(() => _tag = picked);
  }

  @override
  Widget build(BuildContext context) {
    final measures = _measures, measure = _measureIn(measures);
    final tags = ref.watch(treeProvider).tags;
    final folders = [
      for (final f in ref.watch(foldersProvider).value ?? <ItemFolder>[])
        if (f.kind == FolderKind.activities &&
            (ref.watch(hereProvider).shows(f.profiles) || f.id == _folder))
          f,
    ];
    void change(VoidCallback fn) => setState(() {
      fn();
      _wrong = null;
      // Every day either counts or not.
      if (_counts == GoalCount.days && _period == Period.day) {
        _period = Period.week;
      }
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (_wide) ...[
          Wrap(
            spacing: 8,
            children: [
              for (final a in ref.watch(ownActivitiesProvider))
                if (!a.archived || _activities.contains(a.id))
                  FilterChip(
                    avatar: Icon(
                      appIcons[a.icon],
                      size: 18,
                      color: Color(a.color),
                    ),
                    showCheckmark: false,
                    label: Text(a.name),
                    selected: _activities.contains(a.id) || _inFolder(a),
                    onSelected: _inFolder(a) && !_activities.contains(a.id)
                        ? null
                        : (on) => change(
                            () => on
                                ? _activities.add(a.id)
                                : _activities.remove(a.id),
                          ),
                  ),
            ],
          ),
          if (folders.isNotEmpty)
            Wrap(
              spacing: 8,
              children: [
                for (final f in folders)
                  FilterChip(
                    avatar: Icon(
                      appIcons[f.icon] ?? Icons.folder,
                      size: 18,
                      color: Color(f.color),
                    ),
                    showCheckmark: false,
                    label: Text('Ordner ${f.name}'),
                    selected: f.id == _folder,
                    onSelected: (on) =>
                        change(() => _folder = on ? f.id : null),
                  ),
              ],
            ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: InputChip(
            avatar: const Icon(Icons.sell_outlined, size: 18),
            label: Text(
              _tag == null
                  ? 'Nur mit Tag …'
                  : 'Nur mit ${tags[_tag]?.name ?? 'gelöschtem Tag'}',
            ),
            selected: _tag != null,
            showCheckmark: false,
            onPressed: _pickTag,
            onDeleted: _tag == null ? null : () => change(() => _tag = null),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final m in measures)
              ChoiceChip(
                label: Text(m.name),
                selected: m.id == measure?.id,
                onSelected: (_) => change(() {
                  _counts = GoalCount.value;
                  _metric = m.id;
                }),
              ),
            for (final c in tallies.keys)
              ChoiceChip(
                label: Text(c.label),
                selected: c == _counts,
                onSelected: (_) => change(() => _counts = c),
              ),
          ],
        ),
        Row(
          spacing: 12,
          children: [
            for (final (label, field) in [
              ('Mindestens', _least),
              ('Höchstens', _most),
            ])
              Expanded(
                child: TextField(
                  controller: field,
                  autofocus: _old == null && !_wide && field == _least,
                  inputFormatters: numberInput,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: label,
                    suffixText: measure?.unit,
                  ),
                  onSubmitted: (_) => _save(),
                ),
              ),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final p in Period.values)
              if (p != Period.day || _counts != GoalCount.days)
                ChoiceChip(
                  label: Text(p.per),
                  selected: p == _period,
                  onSelected: (_) => change(() => _period = p),
                ),
          ],
        ),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            helperText: 'Leer: nach dem, was zählt',
          ),
        ),
        if (_wrong case final wrong?)
          Text(
            wrong,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        FilledButton(onPressed: _save, child: const Text('Speichern')),
      ],
    );
  }
}

/// "12 von 20 km pro Woche" with a bar, in detail also with the present streak
/// and how it will go on.
class GoalBar extends ConsumerWidget {
  const GoalBar(
    this.goal, {
    super.key,
    this.title,
    this.detailed = false,
    this.compact = false,
  });

  final Goal goal;
  final String? title;
  final bool detailed;

  /// Puts everything into one line.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measure = ref.watch(goalMeasureProvider(goal));
    if (measure == null) return const SizedBox();
    final theme = Theme.of(context), p = ref.watch(progressProvider(goal));
    final outlook = detailed ? ref.watch(outlookProvider(goal)) : '';
    final exceeded = goal.bounds.exceeded(p.value);
    final bar = LinearProgressIndicator(
      value: goal.shareOf(p.value),
      color: exceeded ? theme.colorScheme.error : null,
      minHeight: detailed ? 8 : 4,
      borderRadius: BorderRadius.circular(4),
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (title case final title? when !compact)
          Text(title, style: theme.textTheme.titleSmall),
        Row(
          spacing: 6,
          children: [
            Expanded(
              child: Text(
                [
                  if (compact) ?title,
                  goal.describe(measure, p.value),
                ].join(' · '),
                style: detailed && title == null
                    ? theme.textTheme.titleSmall
                    : theme.textTheme.bodySmall,
              ),
            ),
            if (compact) SizedBox(width: 72, child: bar),
            if (goal.isMet(measure, p.value))
              Icon(
                Icons.check_circle,
                size: 16,
                color: theme.colorScheme.primary,
                semanticLabel: goal.most == null ? 'Erreicht' : 'Eingehalten',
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
        if (!compact) bar,
        if (goal.streakLabel(p.streak) case final label
            when detailed && label.isNotEmpty)
          StreakLabel(label),
        if (outlook.isNotEmpty) Text(outlook, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// "Serie 4 · beste 9 Wochen".
class StreakLabel extends StatelessWidget {
  const StreakLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      const Icon(Icons.local_fire_department_outlined, size: 18),
      Text(text),
    ],
  );
}
