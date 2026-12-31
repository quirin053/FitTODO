import 'dart:async';
import 'dart:math' show max;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/rewards.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/ledger.dart';
import '../data/levels.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import 'common.dart';
import 'fields.dart';
import 'icons.dart';
import 'profiles.dart';
import 'rewards_page.dart';

/// "Jedes Level", "Alle 5 Level ab 10" or "Nur Level 20".
String _when(LevelSteps s) {
  if (s.last == s.first) return 'Nur Level ${s.first}';
  final from = s.every == 1 && s.first <= 2 ? '' : ' ab ${s.first}';
  return '${s.every == 1 ? 'Jedes' : 'Alle ${s.every}'} Level$from'
      '${s.last == null ? '' : ' bis ${s.last}'}';
}

/// What reaching levels brings, with the next one.
class LevelGainTile extends ConsumerWidget {
  const LevelGainTile(this.gain, {super.key, required this.compact});

  final LevelGain gain;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = gain, steps = g.steps, tree = ref.watch(treeProvider);
    final currency = tree.accounts[g.account];
    final reward = ref
        .watch(rewardsProvider)
        .where((r) => r.id == g.rewardId)
        .firstOrNull;
    final skill = tree.accounts[g.skillId];
    // Every skill has a next level of its own.
    final next = switch (g) {
      _ when skill != null => steps.after(
        ref.watch(skillLevelProvider(skill.id)).level,
      ),
      _ when g.kind == LevelKind.total => steps.after(
        ref.watch(totalLevelProvider).level,
      ),
      _ => null,
    };
    final amount = steps.at(next ?? steps.first);
    return HoldAction(
      () => showSheet<void>(
        context,
        title: 'Level-Up-Belohnung',
        builder: (_) => Column(
          children: [
            SheetAction(
              Icons.edit_outlined,
              'Bearbeiten',
              () => editLevelGain(context, ref, old: g),
            ),
            ...shareWithProfiles(
              context,
              ref,
              g.profiles,
              (p) => LevelGainsCompanion(id: Value(g.id), profiles: p),
            ),
          ],
        ),
      ),
      (menu) => AreaTile(
        compact: compact,
        leading: IconBadge(
          currency?.icon ?? reward?.icon ?? 'gift',
          currency?.color ?? reward?.color ?? 0xFF7C3AED,
          radius: compact ? 14 : 20,
        ),
        title: Text(
          skill?.name ??
              (g.kind == LevelKind.total ? 'Gesamtlevel' : 'Jeder Skill'),
        ),
        subtitle: Text(
          [
            _when(steps),
            if (next != null &&
                steps.last != steps.first &&
                (steps.every > 1 || steps.first > 2))
              'als Nächstes Level $next',
          ].join(' · '),
        ),
        trailing: currency != null
            ? PriceLabel({currency.id: amount})
            : Text('${amount.round()} × ${reward?.name ?? ''}'),
        onTap: () => editLevelGain(context, ref, old: g),
        onLongPress: menu,
      ),
    );
  }
}

/// Changes [old] or creates a new one, for [skill] if it is known already.
Future<void> editLevelGain(
  BuildContext context,
  WidgetRef ref, {
  LevelGain? old,
  String? skill,
}) => showSheet<void>(
  context,
  title: old == null ? 'Neue Level-Up-Belohnung' : 'Level-Up-Belohnung ändern',
  builder: (_) => _Form(old, skill),
);

class _Form extends ConsumerStatefulWidget {
  const _Form(this.old, this.skill);

  final LevelGain? old;
  final String? skill;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _old = widget.old;
  late final _here = ref.read(hereProvider);
  late final _skills = _accounts(AccountKind.skill, _old?.skillId);
  late final _currencies = _accounts(AccountKind.currency, _old?.account);
  late final _rewards = [
    for (final r in ref.read(rewardsProvider))
      if (_here.shows(r.profiles) || r.id == _old?.rewardId) r,
  ];

  List<Account> _accounts(AccountKind kind, String? used) => [
    for (final a in _here.accounts.values)
      if (a.kind == kind && (_here.shows(a.profiles) || a.id == used)) a,
  ];

  /// Name of a [LevelKind], or the id of a skill.
  late String _whose =
      widget.skill ?? _old?.skillId ?? (_old?.kind ?? LevelKind.total).name;

  /// Id of a currency or reward.
  late String? _what =
      _old?.account ??
      _old?.rewardId ??
      _currencies.firstOrNull?.id ??
      _rewards.firstOrNull?.id;

  /// Also pays for levels reached before.
  bool _past = false;

  TextEditingController _field(num? value) => TextEditingController(
    text: value == null ? '' : formatNumber(value.toDouble()),
  )..addListener(() => setState(() {}));

  late final _amount = _field(_old?.amount ?? 10);
  late final _factor = _field(_old?.factor ?? 1.1);
  late final _surcharge = _field(_old?.surcharge ?? 0);
  late final _first = _field(_old?.firstLevel ?? 2);
  late final _every = _field(_old?.every ?? 1);
  late final _last = _field(_old?.lastLevel);

  bool get _isReward => _rewards.any((r) => r.id == _what);

  LevelSteps get _steps {
    int? whole(TextEditingController c) => parseNumber(c.text)?.round();
    // Everybody starts at level 1.
    final first = max(2, whole(_first) ?? 2);
    return (
      first: first,
      every: max(1, whole(_every) ?? 1),
      last: switch (whole(_last)) {
        final last? => max(first, last),
        null => null,
      },
      base: max(0, parseNumber(_amount.text) ?? 0),
      factor: max(0, parseNumber(_factor.text) ?? 1),
      surcharge: parseNumber(_surcharge.text) ?? 0,
    );
  }

  Future<void> _save() async {
    final s = _steps, now = DateTime.now().millisecondsSinceEpoch;
    if (_what == null || s.base <= 0) return;
    final kind = LevelKind.values.asNameMap()[_whose];
    Navigator.pop(context);
    await ref.read(storeProvider).write([
      LevelGainsCompanion(
        id: Value(_old?.id ?? newId()),
        profiles: Value(_old?.profiles ?? _here.profile!),
        kind: Value(kind ?? LevelKind.total),
        skillId: Value(kind == null ? _whose : null),
        account: Value(_isReward ? null : _what),
        rewardId: Value(_isReward ? _what : null),
        amount: Value(s.base),
        factor: Value(s.factor),
        surcharge: Value(s.surcharge),
        firstLevel: Value(s.first),
        every: Value(s.every),
        lastLevel: Value(s.last),
        since: Value(_past ? 0 : now),
        sort: Value(_old?.sort ?? now.toDouble()),
      ),
    ]);
  }

  /// The next levels from the present one on.
  String _preview(LevelSteps s) {
    final now = switch (_whose) {
      'total' => ref.read(totalLevelProvider).level,
      'skills' => 1,
      final skill => ref.read(skillLevelProvider(skill)).level,
    };
    final parts = <String>[];
    int? level = s.after(_past ? 1 : now);
    for (; level != null && parts.length < 4; level = s.after(level)) {
      final amount = s.at(level);
      parts.add(
        'Level $level: ${_isReward ? '${amount.round()} ×' : formatNumber(amount)}',
      );
    }
    return parts.isEmpty
        ? 'Alle diese Level sind schon erreicht.'
        : parts.join(', ');
  }

  Widget _number(
    TextEditingController c,
    String label, {
    String? hint,
    bool decimal = true,
  }) => Expanded(
    child: TextField(
      controller: c,
      inputFormatters: numberInput,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    ),
  );

  DropdownMenuItem<String> _item(
    String value,
    String name, [
    String? icon,
    int? color,
  ]) => DropdownMenuItem(
    value: value,
    child: Row(
      spacing: 8,
      children: [
        Icon(
          appIcons[icon] ?? Icons.military_tech_outlined,
          size: 18,
          color: color == null ? null : Color(color),
        ),
        Expanded(child: Text(name, overflow: TextOverflow.ellipsis)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_what == null) {
      return const Text(
        'Lege zuerst eine Währung oder einen Reward an, den es für ein neues '
        'Level geben soll.',
      );
    }
    final style = Theme.of(context).textTheme.bodyLarge, steps = _steps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _whose,
          isExpanded: true,
          style: style,
          decoration: const InputDecoration(labelText: 'Für das Level von'),
          items: [
            _item(LevelKind.total.name, 'Gesamtlevel'),
            _item(LevelKind.skills.name, 'Jeder Skill'),
            for (final s in _skills) _item(s.id, s.name, s.icon, s.color),
          ],
          onChanged: (v) => setState(() => _whose = v!),
        ),
        DropdownButtonFormField<String>(
          initialValue: _what,
          isExpanded: true,
          style: style,
          decoration: const InputDecoration(labelText: 'Belohnung'),
          items: [
            for (final c in _currencies) _item(c.id, c.name, c.icon, c.color),
            for (final r in _rewards) _item(r.id, r.name, r.icon, r.color),
          ],
          onChanged: (v) => setState(() {
            _what = v;
            // Ten cinema evenings are hardly what somebody wants.
            if (_isReward && _old == null && _amount.text == '10') {
              _amount.text = '1';
              _factor.text = '1';
            }
          }),
        ),
        Row(
          spacing: 10,
          children: [
            _number(_amount, _isReward ? 'Stück' : 'Betrag'),
            _number(_factor, 'Faktor', hint: '1'),
            _number(_surcharge, 'Aufschlag', hint: '0'),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            _number(_first, 'Ab Level', hint: '2', decimal: false),
            _number(_every, 'Alle … Level', hint: '1', decimal: false),
            _number(_last, 'Bis Level', hint: 'ohne', decimal: false),
          ],
        ),
        Text(_preview(steps)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Auch für schon erreichte Level'),
          value: _past,
          onChanged: (on) => setState(() => _past = on),
        ),
        FilledButton(onPressed: _save, child: const Text('Speichern')),
      ],
    );
  }
}

/// Tells about [ups] at the top, where nothing is covered that is needed for
/// going on, for a few seconds or until a tap.
void showLevelUps(OverlayState overlay, List<LevelUp> ups) {
  late final OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _LevelNote(ups, entry.remove));
  overlay.insert(entry);
}

class _LevelNote extends StatefulWidget {
  const _LevelNote(this.ups, this.onDone);

  final List<LevelUp> ups;
  final VoidCallback onDone;

  @override
  State<_LevelNote> createState() => _LevelNoteState();
}

class _LevelNoteState extends State<_LevelNote> {
  late final _timer = Timer(const Duration(seconds: 5), widget.onDone);

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme, ups = widget.ups;
    // Many levels at once, such as after a correction by hand.
    final shown = ups.length > 4 ? ups.sublist(ups.length - 3) : ups;
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Material(
              color: scheme.primaryContainer,
              elevation: 6,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  _timer.cancel();
                  widget.onDone();
                },
                child: Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        Icon(
                          Icons.military_tech,
                          color: scheme.onPrimaryContainer,
                        ),
                        Expanded(
                          child: Text(
                            [
                              if (shown.length < ups.length)
                                '${ups.length} Belohnungen, zuletzt:',
                              for (final u in shown)
                                [
                                  if (u.of.isNotEmpty) u.of,
                                  'Level ${u.level}',
                                  u.gain,
                                ].join(' · '),
                            ].join('\n'),
                            style: TextStyle(color: scheme.onPrimaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
