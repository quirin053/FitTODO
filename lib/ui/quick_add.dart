import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import 'task_view.dart';

/// Stays open and keeps the keyboard, so several tasks can be added in a row.
class QuickAddBar extends ConsumerStatefulWidget {
  const QuickAddBar(this.view, {super.key});

  final TaskView view;

  @override
  ConsumerState<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends ConsumerState<QuickAddBar> {
  final _controller = TextEditingController(), _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit(String text) async {
    _focus.requestFocus();
    if (text.trim().isEmpty) return;
    _controller.clear();
    await ref
        .read(taskActions)
        .add(
          TasksCompanion(
            title: Value(text.trim()),
            plannedStart: widget.view.id == TaskView.today.id
                ? Value(ref.read(todayProvider))
                : const Value.absent(),
          ),
          lists: {?widget.view.listId},
        );
  }

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: _submit,
          decoration: InputDecoration(
            hintText: 'Task hinzufügen',
            prefixIcon: const Icon(Icons.add),
            suffixIcon: IconButton(
              tooltip: 'Anlegen',
              icon: const Icon(Icons.arrow_upward),
              onPressed: () => _submit(_controller.text),
            ),
          ),
        ),
      ),
    ),
  );
}
