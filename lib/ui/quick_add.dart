import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/quick_add.dart';
import '../data/db.dart';
import '../data/ledger.dart';
import '../data/providers.dart';
import '../data/store.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../platform/notifications.dart';
import 'common.dart';
import 'task_view.dart';

/// Everything the short syntax can refer to.
final namesProvider = Provider((ref) {
  final tree = ref.watch(hereProvider);
  final accounts = tree.ownAccounts;
  final activities = [
    for (final a in ref.watch(ownActivitiesProvider))
      if (!a.archived) a,
  ];
  final measures = ref.watch(measuresProvider);
  return Names(
    lists: {for (final l in tree.lists) l.id: l.name},
    tasks: {
      for (final t in tree.tasks)
        if (t.status == Status.open) t.id: t.title,
    },
    activities: {for (final a in activities) a.id: a.name},
    quantities: {
      for (final a in activities)
        a.id: [
          for (final m in measures[a.id] ?? const <Measure>[])
            (id: m.id, dimension: m.dimension, unit: m.unit),
        ],
    },
    currencies: {
      for (final a in accounts)
        if (a.kind == AccountKind.currency) a.id: a.name,
    },
    tags: {for (final t in tree.tags.values) t.id: t.name},
    skills: {
      for (final a in accounts)
        if (a.kind == AccountKind.skill) a.id: a.name,
    },
  );
});

/// Counts requests from outside, such as from the widget.
final quickAddRequests = NotifierProvider(QuickAddRequests.new);

class QuickAddRequests extends Notifier<int> {
  @override
  int build() => 0;
  void send() => state++;
}

/// Stays open and keeps the keyboard, so several tasks can be added in a row.
class QuickAddBar extends ConsumerStatefulWidget {
  const QuickAddBar(this.view, {super.key});

  final TaskView view;

  @override
  ConsumerState<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends ConsumerState<QuickAddBar> {
  final _controller = _Controller(), _focus = FocusNode();

  /// Recognised parts that were turned back into text.
  final _ignored = <String>{};

  @override
  void initState() {
    super.initState();
    _controller
      ..parse = _parse
      ..addListener(() => setState(() {}));
    if (widget.view.id == TaskView.today.id) {
      ref.listenManual(
        quickAddRequests,
        (_, count) => count > 0 ? _focus.requestFocus() : null,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  QuickAdd _parse(String text) => QuickAdd.parse(
    text,
    today: ref.read(todayProvider),
    names: ref.read(namesProvider),
    ignored: _ignored,
  );

  Future<void> _submit() async {
    _focus.requestFocus();
    final q = _parse(_controller.text);
    if (q.title.isEmpty) return;
    _controller.clear();
    _ignored.clear();
    final change = await _create(q);
    // The new task may not be part of what is on screen.
    if (q.tokens.isNotEmpty && mounted) {
      showUndo(
        context,
        [
          q.title,
          for (final t in q.tokens) t.label,
          if (q.repeat != null)
            'ab ${whenLabel(q.base!, ref.read(todayProvider))}',
        ].join(' · '),
        change,
      );
    }
  }

  /// Every line becomes a task, without its bullet.
  Future<void> _paste(String text) async {
    final bullet = RegExp(r'^\s*(?:(?:[-*+•]|\d+[.)])\s+)?(?:\[[ xX]\]\s+)?');
    final lines = [
      for (final l in text.split(RegExp(r'[\r\n]+')))
        if (l.replaceFirst(bullet, '').trim() case final s when s.isNotEmpty) s,
    ];
    if (lines.length < 2) {
      _controller.text = lines.firstOrNull ?? '';
      return;
    }
    _controller.clear();
    Change? all;
    for (final l in lines) {
      final q = _parse(l);
      if (q.title.isEmpty) continue;
      final change = await _create(q);
      all = all?.then(change) ?? change;
    }
    if (all != null && mounted) {
      showUndo(context, '${lines.length} Tasks angelegt', all);
    }
  }

  void _complete(String suggestion) {
    final text = _controller.text;
    final start = text.length - text.split(RegExp(r'\s')).last.length;
    final next = '${text.substring(0, start)}$suggestion ';
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    _focus.requestFocus();
  }

  Future<Change> _create(QuickAdd q) async {
    final view = widget.view, today = ref.read(todayProvider);
    final base = q.base ?? today, repeats = q.repeat != null;
    String? when(String? w) => repeats ? toRelative(w, base) : w;
    final planned =
        q.planned ?? (view.id == TaskView.today.id && !repeats ? today : null);
    final (_, change) = await ref
        .read(taskActions)
        .add(
          TasksCompanion(
            title: Value(q.title),
            priority: Value(q.priority),
            plannedStart: Value(when(planned)),
            due: Value(when(q.due)),
            isTemplate: Value(repeats),
            rrule: Value(q.repeat?.rule),
            repeatFrom: Value(repeats ? base : null),
            afterDone: Value(q.afterDone),
            parentId: Value(q.parentId),
            estimate: Value(q.estimate),
            xp: Value.absentIfNull(q.xp),
          ),
          lists: {?q.listId ?? (q.parentId == null ? view.listId : null)},
          remind: ref.read(autoRemindProvider),
          attached: (id) => [
            for (final MapEntry(:key, :value) in q.targets.entries)
              TaskActions.target(id, q.activityId!, key, value),
            for (final MapEntry(:key, :value) in q.rewards.entries)
              Ledger.gives(id, key, amount: value ?? 0),
            for (final t in q.tags) TaskActions.tag(id, t),
          ],
        );
    if (ref.read(autoRemindProvider) &&
        [planned, q.due].any((w) => w?.contains('T') ?? false)) {
      await ref.read(notificationsProvider)?.askPermission();
    }
    return change;
  }

  @override
  Widget build(BuildContext context) {
    final names = ref.watch(namesProvider);
    final tokens = _parse(_controller.text).tokens;
    final typing =
        _focus.hasFocus &&
        _controller.selection.baseOffset == _controller.text.length;
    final suggestions = typing
        ? suggest(_controller.text, names)
        : const <String>[];
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tokens.isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in tokens)
                      InputChip(
                        label: Text(t.label),
                        deleteButtonTooltipMessage: 'Als Text behalten',
                        onDeleted: () => setState(() => _ignored.add(t.text)),
                      ),
                  ],
                ),
              if (suggestions.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final s in suggestions)
                        ActionChip(
                          label: Text(s),
                          onPressed: () => _complete(s),
                        ),
                    ],
                  ),
                ),
              TextField(
                controller: _controller,
                focusNode: _focus,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                // Several lines only arrive by pasting.
                keyboardType: TextInputType.text,
                minLines: 1,
                maxLines: 4,
                inputFormatters: [
                  TextInputFormatter.withFunction((old, next) {
                    if (!next.text.contains('\n')) return next;
                    scheduleMicrotask(() => _paste(next.text));
                    return old;
                  }),
                ],
                // Keeps the keyboard open.
                onEditingComplete: _submit,
                decoration: InputDecoration(
                  hintText: 'Task hinzufügen',
                  prefixIcon: IconButton(
                    tooltip: 'Kurzsyntax',
                    icon: const Icon(Icons.add),
                    onPressed: () => _help(context),
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Anlegen',
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: _submit,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _help(BuildContext context) => showSheet<void>(
    context,
    title: 'Kurzsyntax',
    builder: (_) => const Column(
      children: [
        _Help('@morgen 18:00', 'Geplant. Auch @fr, @3t, @2w, @24.12.'),
        _Help('!fr', 'Fällig, gleiche Schreibweise'),
        _Help('p1  p2  p3', 'Priorität hoch, mittel, niedrig'),
        _Help('#Name', 'In Liste ablegen oder mit Tag versehen'),
        _Help('*täglich', 'Wiederholen. Auch *werktags, *mo,mi, *2w, *6m'),
        _Help('*3t!', 'Mit ! zählt der Abstand ab Erledigung'),
        _Help(
          'Laufen 30min 5km',
          'Ziele, sobald der Name einer Activity steht',
        ),
        _Help('>Projekt', 'Als Subtask anlegen'),
        _Help('~45min', 'Erwartete Dauer. Auch ~1,5h'),
        _Help('+20xp  +5 Münzen  +Skill', 'Belohnung'),
      ],
    ),
  );
}

class _Help extends StatelessWidget {
  const _Help(this.syntax, this.text);

  final String syntax, text;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(syntax, style: Theme.of(context).textTheme.titleMedium),
    subtitle: Text(text),
  );
}

/// Highlights the recognised parts while typing.
class _Controller extends TextEditingController {
  late QuickAdd Function(String text) parse;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final mark = TextStyle(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.w600,
    );
    final spans = <TextSpan>[];
    var at = 0;
    for (final t in parse(text).tokens) {
      spans
        ..add(TextSpan(text: text.substring(at, t.start)))
        ..add(TextSpan(text: t.text, style: mark));
      at = t.end;
    }
    return TextSpan(
      style: style,
      children: [
        ...spans,
        TextSpan(text: text.substring(at)),
      ],
    );
  }
}
