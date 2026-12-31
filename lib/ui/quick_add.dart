import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/quick_add.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/places.dart';
import '../data/providers.dart';
import '../data/quick_tasks.dart';
import '../data/store.dart';
import '../data/task_actions.dart';
import '../platform/notifications.dart';
import 'common.dart';
import 'task_menu.dart';
import 'task_page.dart';
import 'task_tile.dart';
import 'task_view.dart';
import 'templates_page.dart';

/// Counts requests from outside, such as from the widget.
final quickAddRequests = NotifierProvider(QuickAddRequests.new);

class QuickAddRequests extends Notifier<int> {
  @override
  int build() => 0;
  void send() => state++;
}

/// Stays open and keeps the keyboard, so several tasks can be added in a row.
class QuickAddBar extends ConsumerStatefulWidget {
  const QuickAddBar(this.view, {super.key, this.autofocus = false});

  final TaskView view;
  final bool autofocus;

  @override
  ConsumerState<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends ConsumerState<QuickAddBar> {
  final _controller = _Controller(), _focus = FocusNode();

  /// Recognised parts that were turned back into text.
  final _ignored = <String>{};

  /// Keeps a second tap from creating another one.
  bool _drafting = false;

  /// Id of the template that fills in the next tasks.
  String? _chosen;

  /// Null as well once it was deleted.
  Task? get _template => switch (ref.read(hereProvider).byId[_chosen]) {
    final t? when t.isTemplate => t,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _controller
      ..tokens = _tokens
      ..addListener(() => setState(() {}));
    if (widget.view.id == TaskView.today.id) {
      ref.listenManual(
        quickAddRequests,
        // Hidden behind another area it cannot take the focus yet.
        (_, _) => WidgetsBinding.instance.endOfFrame.then((_) {
          if (mounted) _focus.requestFocus();
        }),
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

  QuickEntry? _entry(String text) => _template != null
      ? null
      : ref.read(quickLines).entryIn(text, ignored: _ignored);

  List<Token> _tokens(String text) =>
      _entry(text)?.tokens ?? _parse(text).tokens;

  Future<void> _submit() async {
    _focus.requestFocus();
    final text = _controller.text, ignored = {..._ignored};
    final shown =
        _tokens(text).isNotEmpty ||
        _template != null && widget.view.listId == null;
    if (_entry(text) == null) {
      final q = _parse(text);
      final named = ref.read(hereProvider).templateOf(q);
      // An emptied title is no wish for the one of the template.
      if (q.titleWith(named).isEmpty) return;
    }
    final template = _template;
    _controller.clear();
    _ignored.clear();
    final added = await _create(text, ignored, template, sort: _first);
    // Without a title of its own it waits for the next task.
    if (template != null && template.title.isNotEmpty && mounted) {
      setState(() => _chosen = null);
    }
    // The new task may not be part of what is on screen.
    if (added != null && shown && mounted) {
      showUndo(context, added.label, added.change);
    }
  }

  /// Creates the task and opens it with everything there is to set. It may not
  /// even have a title yet.
  Future<void> _openDraft() async {
    if (_drafting) return;
    _drafting = true;
    try {
      _focus.unfocus();
      final template = _template, text = _controller.text;
      final added = await _create(
        text,
        {..._ignored},
        template,
        sort: _first,
        draft: true,
      );
      if (added == null || !mounted) return;
      // Moves on with every change.
      final clock = ref.read(storeProvider).clock, created = clock.last;
      _controller.clear();
      _ignored.clear();
      if (template != null && template.title.isNotEmpty) {
        setState(() => _chosen = null);
      }
      await openDraft(
        context,
        added.id!,
        title: added.title,
        onDrop: () =>
            _drop(added, silent: text.trim().isEmpty && clock.last == created),
      );
    } finally {
      _drafting = false;
    }
  }

  /// [silent] if nothing was entered that could come back.
  Future<void> _drop(Added added, {required bool silent}) async {
    // Left so quickly that it has not been read yet, or deleted there.
    final change = switch (ref.read(treeProvider).byId[added.id]) {
      final task? => await ref.read(taskActions).delete(task),
      null => await added.change.undo(),
    };
    if (mounted && !silent) showUndo(context, 'Task verworfen', change);
  }

  Future<void> _paste(String text) async {
    final lines = taskLines(text);
    if (lines.length < 2) {
      _controller.text = lines.firstOrNull ?? '';
      return;
    }
    _controller.clear();
    Change? all;
    final first = _first;
    for (final (i, l) in lines.indexed) {
      final change = (await _create(
        l,
        const {},
        _template,
        sort: first == null ? null : first + i,
      ))?.change;
      if (change != null) all = all?.then(change) ?? change;
    }
    if (all != null && mounted) {
      showUndo(context, '${lines.length} Tasks angelegt', all);
    }
  }

  void _complete(String suggestion) {
    final text = _controller.text;
    final start = text.length - text.split(RegExp(r'\s')).last.length;
    _write('${text.substring(0, start)}$suggestion ');
  }

  /// Uses [t] for the next tasks, a second time puts it away again.
  void _choose(Task t) {
    final old = _template, text = _controller.text.trim();
    setState(() => _chosen = old?.id == t.id ? null : t.id);
    // What was typed is kept.
    if (text.isEmpty || text == old?.title) _write(_template?.title ?? '');
    _focus.requestFocus();
  }

  void _pick() => showSheet<void>(
    context,
    title: 'Vorlagen',
    builder: (sheet) => Column(
      children: [
        for (final t in ref.read(hereProvider).templates)
          HoldAction(
            () {
              Navigator.pop(sheet);
              showTaskMenu(context, ref, t);
            },
            (menu) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Icon(Icons.copy_all_outlined),
              title: Text(t.name),
              subtitle: switch (_presets(t)) {
                '' => null,
                final presets => Text(presets),
              },
              selected: t.id == _chosen,
              onLongPress: menu,
              onTap: () {
                Navigator.pop(sheet);
                _choose(t);
              },
            ),
          ),
        SheetAction(
          Icons.add,
          'Neue Vorlage …',
          () => newTemplate(context, ref, listId: widget.view.listId),
        ),
      ],
    ),
  );

  /// Everything [t] fills in besides the title.
  String _presets(Task t) {
    final tree = ref.read(hereProvider), today = tree.today;
    String day(String when) => whenLabel(resolveWhen(when, today)!, today);
    // The view goes before the standard task.
    final isStandard = tree.profileWithStandard(t.id) != null;
    final lists = {
      if (!isStandard || widget.view.listId == null)
        for (final e in tree.entriesOf(t)) e.listId,
    };
    final parts = tree.childrenOf(t).length, targets = tree.targetsOf(t).length;
    return [
      if (t.priority > 0) 'Priorität ${priorityLabels[t.priority]}',
      if (tree.isDefaults(t.id)) '${formatNumber(t.fullXp)} XP',
      if (t.start case final w?) 'Beginn ${day(w)}',
      if (t.plannedStart case final w?
          when !isStandard || widget.view.id != TaskView.today.id)
        'Geplant ${day(w)}',
      if (t.due case final w?) 'Fällig ${day(w)}',
      if (t.estimate case final s?) durationLabel(s),
      for (final (trigger, place) in ref.read(placesOfProvider(t.id)))
        if (trigger.passOn) trigger.describe(place),
      for (final l in tree.lists)
        if (lists.contains(l.id) && l.id != widget.view.listId) '# ${l.name}',
      for (final id in tree.tagsOn(t.id)) ?tree.tags[id]?.name,
      for (final y in tree.yieldsOf(t.id))
        if (tree.accounts[y.account] case final a?
            when !isStandard || tree.shows(a.profiles))
          a.kind == AccountKind.skill
              ? '+${a.name}'
              : '+${formatNumber(y.amount)} ${a.name}',
      if (parts > 0) '$parts Subtasks',
      if (targets > 0) targets == 1 ? '1 Ziel' : '$targets Ziele',
      if (tree.remindersOf(t).isNotEmpty) 'Erinnerung',
      if (t.notes.isNotEmpty) 'Beschreibung',
    ].join(' · ');
  }

  void _write(String next) {
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    _focus.requestFocus();
  }

  /// Null if new tasks go below all others.
  double? get _first => widget.view.options(ref, listen: false).onTop
      ? ref.read(taskActions).first
      : null;

  Future<Added?> _create(
    String text,
    Set<String> ignored,
    Task? template, {
    double? sort,
    bool draft = false,
  }) async {
    final view = widget.view;
    final today = view.id == TaskView.today.id ? ref.read(todayProvider) : null;
    final timed =
        ref.read(autoRemindProvider) &&
        (draft || _entry(text) == null) &&
        [
          _parse(text).planned,
          _parse(text).due,
          template?.plannedStart,
          template?.due,
        ].any((w) => w?.contains('T') ?? false);
    final added = await ref
        .read(quickLines)
        .add(
          text,
          ignored: ignored,
          planned: today,
          listId: view.listId,
          templateId: template?.id,
          sort: sort,
          draft: draft,
        );
    if (timed) await ref.read(notificationsProvider)?.askPermission();
    return added;
  }

  @override
  Widget build(BuildContext context) {
    final names = ref.watch(namesProvider), tree = ref.watch(hereProvider);
    final template = _template, options = widget.view.options(ref);
    if (template != null) ref.watch(placesOfProvider(template.id));
    final offered = options.flags.contains('plain')
        ? <Task>[]
        : [
            for (final t in tree.templatesIn(widget.view.listId))
              if (t.rrule == null) t,
          ];
    final buttons = [
      // One from somewhere else comes first.
      if (template != null && !offered.any((t) => t.id == template.id))
        template,
      ...offered,
    ];
    final entry = _entry(_controller.text);
    final task = _parse(_controller.text);
    // Defaults only matter once something is typed.
    final filler = template == null && _controller.text.isNotEmpty
        ? entry == null
              ? tree.fillerOf(task, widget.view.listId)
              : null
        : template;
    final presets = filler == null ? '' : _presets(filler);
    final tokens = entry?.tokens ?? task.tokens;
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
              if (buttons.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final t in buttons)
                        HoldAction(
                          () => showTaskMenu(context, ref, t),
                          (menu) => GestureDetector(
                            onLongPress: menu,
                            child: ChoiceChip(
                              key: ValueKey('template-${t.id}'),
                              label: Text(t.name),
                              selected: t.id == template?.id,
                              onSelected: (_) => _choose(t),
                            ),
                          ),
                        ),
                      if (widget.view.listId case final id?
                          when offered.isNotEmpty)
                        IconButton(
                          tooltip: 'Vorlagen dieser Liste',
                          icon: const Icon(Icons.tune, size: 20),
                          onPressed: () => openTemplates(context, listId: id),
                        ),
                    ],
                  ),
                ),
              if (presets.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                  child: Text(
                    presets,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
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
                    if (entry == null && task.targets.isNotEmpty)
                      ActionChip(
                        avatar: const Icon(Icons.done_all, size: 18),
                        label: const Text('Als Eintrag speichern'),
                        onPressed: () => _write('= ${_controller.text}'),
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
                autofocus: widget.autofocus,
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
                  hintText: template == null
                      ? 'Task hinzufügen'
                      : 'Titel für „${template.name}“',
                  prefixIcon: HoldAction(
                    _pick,
                    (pick) => IconButton(
                      icon: const Icon(Icons.add, semanticLabel: 'Kurzsyntax'),
                      onPressed: () => _help(context),
                      onLongPress: pick,
                    ),
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Mit allen Optionen anlegen',
                        icon: const Icon(Icons.open_in_full, size: 20),
                        onPressed: _openDraft,
                      ),
                      IconButton(
                        tooltip: options.onTop
                            ? 'Neue Tasks kommen nach oben'
                            : 'Neue Tasks kommen nach unten',
                        icon: Icon(
                          options.onTop
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                        ),
                        onPressed: () =>
                            widget.view.save(ref, options.toggle('top')),
                      ),
                    ],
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
        _Help(
          'Laufen 5km gestern',
          'Gleich als Eintrag. Mit = am Anfang auch von heute oder @mo 18:00',
        ),
        _Help('>Projekt', 'Als Subtask anlegen'),
        _Help('/Name', 'Alles andere aus dieser Vorlage übernehmen'),
        _Help('~45min', 'Erwartete Dauer. Auch ~1,5h'),
        _Help('+20xp  +5 Münzen  +Skill', 'Belohnung'),
        _Help(
          'Langes Tippen auf das Plus',
          'Alle Vorlagen. Die einer Liste stehen über dem Eingabefeld',
        ),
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
  late List<Token> Function(String text) tokens;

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
    for (final t in tokens(text)) {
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
