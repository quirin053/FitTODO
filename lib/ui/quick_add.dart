import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/quick_add.dart';
import '../data/providers.dart';
import '../data/quick_tasks.dart';
import '../data/store.dart';
import '../platform/notifications.dart';
import 'common.dart';
import 'task_view.dart';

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

  QuickEntry? _entry(String text) =>
      ref.read(quickLines).entryIn(text, ignored: _ignored);

  List<Token> _tokens(String text) =>
      _entry(text)?.tokens ?? _parse(text).tokens;

  Future<void> _submit() async {
    _focus.requestFocus();
    final text = _controller.text, ignored = {..._ignored};
    final shown = _tokens(text).isNotEmpty;
    if (_entry(text) == null && _parse(text).title.isEmpty) return;
    _controller.clear();
    _ignored.clear();
    final added = await _create(text, ignored);
    // The new task may not be part of what is on screen.
    if (added != null && shown && mounted) {
      showUndo(context, added.label, added.change);
    }
  }

  Future<void> _paste(String text) async {
    final lines = taskLines(text);
    if (lines.length < 2) {
      _controller.text = lines.firstOrNull ?? '';
      return;
    }
    _controller.clear();
    Change? all;
    for (final l in lines) {
      final change = (await _create(l, const {}))?.change;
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

  void _write(String next) {
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    _focus.requestFocus();
  }

  Future<Added?> _create(String text, Set<String> ignored) async {
    final view = widget.view;
    final today = view.id == TaskView.today.id ? ref.read(todayProvider) : null;
    final timed =
        ref.read(autoRemindProvider) &&
        _entry(text) == null &&
        [
          _parse(text).planned,
          _parse(text).due,
        ].any((w) => w?.contains('T') ?? false);
    final added = await ref
        .read(quickLines)
        .add(text, ignored: ignored, planned: today, listId: view.listId);
    if (timed) await ref.read(notificationsProvider)?.askPermission();
    return added;
  }

  @override
  Widget build(BuildContext context) {
    final names = ref.watch(namesProvider);
    final entry = _entry(_controller.text);
    final task = _parse(_controller.text);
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
        _Help(
          'Laufen 5km gestern',
          'Gleich als Eintrag. Mit = am Anfang auch von heute oder @mo 18:00',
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
