import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/quick_add.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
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
    lists: {
      for (final l in ref.read(listsProvider).value ?? <TaskList>[])
        l.id: l.name,
    },
    ignored: _ignored,
  );

  Future<void> _submit() async {
    _focus.requestFocus();
    final q = _parse(_controller.text);
    if (q.title.isEmpty) return;
    _controller.clear();
    _ignored.clear();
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
          ),
          lists: {?q.listId ?? view.listId},
          remind: ref.read(autoRemindProvider),
        );
    if (ref.read(autoRemindProvider) &&
        [planned, q.due].any((w) => w?.contains('T') ?? false)) {
      await ref.read(notificationsProvider)?.askPermission();
    }
    // The new task may not be part of what is on screen.
    if (q.tokens.isNotEmpty && mounted) {
      showUndo(
        context,
        [
          q.title,
          for (final t in q.tokens) t.label,
          if (repeats) 'ab ${whenLabel(base, today)}',
        ].join(' · '),
        change,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _parse(_controller.text).tokens;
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
              TextField(
                controller: _controller,
                focusNode: _focus,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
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
        _Help('#Liste', 'In Liste ablegen'),
        _Help('*täglich', 'Wiederholen. Auch *werktags, *mo,mi, *2w, *6m'),
        _Help('*3t!', 'Mit ! zählt der Abstand ab Erledigung'),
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
