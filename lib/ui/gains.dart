import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/rewards.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/ledger.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import 'common.dart';
import 'fields.dart';
import 'icons.dart';

/// What closing a task brings.
class TaskGains extends ConsumerStatefulWidget {
  const TaskGains(this.task, {super.key});

  final Task task;

  @override
  ConsumerState<TaskGains> createState() => _TaskGainsState();
}

class _TaskGainsState extends ConsumerState<TaskGains> {
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final task = widget.task, tree = ref.watch(treeProvider);
    final here = ref.watch(hereProvider);
    final yields = {for (final y in tree.yieldsOf(task.id)) y.account: y};
    final accounts = [
      for (final a in tree.accounts.values)
        if (here.shows(a.profiles) || yields.containsKey(a.id)) a,
    ];
    final store = ref.read(storeProvider);
    final xp = _dragged ?? task.xp.toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Belohnung'),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(64, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      onPressed: _xp,
                      child: Text('${xp.round()} XP'),
                    ),
                    Expanded(
                      child: Slider(
                        max: 100,
                        divisions: 20,
                        value: xp.clamp(0, 100),
                        label: '${xp.round()}',
                        onChanged: (v) => setState(() => _dragged = v),
                        onChangeEnd: (v) async {
                          await ref
                              .read(taskActions)
                              .update(
                                task,
                                TasksCompanion(xp: Value(v.round())),
                              );
                          if (mounted) setState(() => _dragged = null);
                        },
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final a in accounts)
                      if (a.kind == AccountKind.skill)
                        FilterChip(
                          avatar: Icon(
                            appIcons[a.icon],
                            size: 18,
                            color: Color(a.color),
                          ),
                          label: Text(a.name),
                          showCheckmark: false,
                          selected: yields.containsKey(a.id),
                          onSelected: (on) => store.write([
                            Ledger.gives(task.id, a.id, deleted: !on),
                          ]),
                        )
                      else
                        InputChip(
                          avatar: Icon(
                            appIcons[a.icon],
                            size: 18,
                            color: Color(a.color),
                          ),
                          label: Text(
                            yields[a.id] == null
                                ? a.name
                                : '${formatNumber(yields[a.id]!.amount)} ${a.name}',
                          ),
                          showCheckmark: false,
                          selected: yields.containsKey(a.id),
                          onPressed: () => _amount(a, yields[a.id]?.amount),
                          onDeleted: yields[a.id] == null
                              ? null
                              : () => store.write([
                                  Ledger.gives(task.id, a.id, deleted: true),
                                ]),
                        ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The slider ends at 100, more has to be typed.
  Future<void> _xp() async {
    final text = await askText(
      context,
      'XP für diesen Task',
      initial: '${widget.task.xp}',
      keyboard: TextInputType.number,
    );
    final xp = parseNumber(text ?? '');
    if (xp == null || xp < 0) return;
    await ref
        .read(taskActions)
        .update(widget.task, TasksCompanion(xp: Value(xp.round())));
  }

  Future<void> _amount(Account a, double? old) async {
    final text = await askText(
      context,
      '${a.name} für diesen Task',
      initial: old == null ? '' : formatNumber(old),
      keyboard: const TextInputType.numberWithOptions(decimal: true),
    );
    final amount = parseNumber(text ?? '');
    if (amount == null) return;
    await ref.read(storeProvider).write([
      Ledger.gives(widget.task.id, a.id, amount: amount, deleted: amount <= 0),
    ]);
  }
}

/// What tracking an activity brings per unit.
class ActivityGains extends ConsumerWidget {
  const ActivityGains(this.id, this.measures, {super.key});

  final String id;
  final List<Measure> measures;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final yields = tree.yieldsOf(id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Ertrag',
          trailing: TextButton.icon(
            onPressed: () => _edit(context, ref, null),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Ertrag'),
          ),
        ),
        if (yields.isNotEmpty)
          Card(
            child: Column(
              children: [
                for (final y in yields)
                  if ((
                        tree.accounts[y.account],
                        measures.where((m) => m.id == y.metricId).firstOrNull,
                      )
                      case (final a?, final m?))
                    ListTile(
                      leading: IconBadge(a.icon, a.color),
                      title: Text(
                        '${formatNumber(y.amount)} ${a.name} pro ${y.unit}',
                      ),
                      subtitle: Text(
                        [
                          m.name,
                          if (y.exponent != 1) _preview(y.amount, y.exponent),
                        ].join(' · '),
                      ),
                      onTap: () => _edit(context, ref, y),
                    ),
              ],
            ),
          ),
      ],
    );
  }

  static String _preview(double amount, double exponent) => [
    for (final n in const [1, 5, 10])
      '$n → ${formatNumber(earn(n.toDouble(), amount, exponent))}',
  ].join(', ');

  Future<void> _edit(BuildContext context, WidgetRef ref, Yield? old) {
    final here = ref.read(hereProvider);
    final accounts = [
      for (final a in here.accounts.values)
        if (here.shows(a.profiles) || a.id == old?.account) a,
    ];
    if (accounts.isEmpty || measures.isEmpty) {
      return showSheet<void>(
        context,
        title: 'Ertrag',
        builder: (_) => const Text(
          'Lege zuerst im Bereich „Belohnungen“ einen Skill oder eine '
          'Währung an.',
        ),
      );
    }
    var account = old?.account ?? accounts.first.id;
    var measure = measures.firstWhere(
      (m) => m.id == old?.metricId,
      orElse: () => measures.first,
    );
    final amount = TextEditingController(
      text: old == null ? '10' : formatNumber(old.amount),
    );
    final exponent = TextEditingController(
      text: formatNumber(old?.exponent ?? 1),
    );
    return showSheet<void>(
      context,
      title: 'Ertrag',
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) {
          final unit = old != null && old.metricId == measure.id
              ? old.unit
              : measure.unit;
          final a = parseNumber(amount.text) ?? 0;
          final e = parseNumber(exponent.text) ?? 1;
          final store = ref.read(storeProvider);
          YieldsCompanion row(
            String account,
            Metric m, {
            bool deleted = false,
          }) => Ledger.gives(
            id,
            account,
            metric: m,
            unit: unit,
            amount: a,
            exponent: e,
            deleted: deleted,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final a in accounts)
                    ChoiceChip(
                      avatar: Icon(
                        appIcons[a.icon],
                        size: 18,
                        color: Color(a.color),
                      ),
                      showCheckmark: false,
                      label: Text(a.name),
                      selected: a.id == account,
                      onSelected: (_) => setState(() => account = a.id),
                    ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in measures)
                    ChoiceChip(
                      label: Text(m.name),
                      selected: m == measure,
                      onSelected: (_) => setState(() => measure = m),
                    ),
                ],
              ),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: TextField(
                      controller: amount,
                      inputFormatters: numberInput,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: 'Pro $unit'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: exponent,
                      inputFormatters: numberInput,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Exponent'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              Text(
                'In $unit: ${_preview(a, e)}\n'
                'Über 1 lohnen sich lange Einheiten überproportional.',
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  if (old != null)
                    TextButton(
                      onPressed: () {
                        Navigator.pop(sheet);
                        store.write([
                          YieldsCompanion(
                            id: Value(old.id),
                            deleted: const Value(true),
                          ),
                        ]);
                      },
                      child: const Text('Entfernen'),
                    ),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(sheet);
                      final next = row(account, measure.metric);
                      store.write([
                        if (old != null && old.id != next.id.value)
                          YieldsCompanion(
                            id: Value(old.id),
                            deleted: const Value(true),
                          ),
                        next,
                      ]);
                    },
                    child: const Text('Speichern'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
