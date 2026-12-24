import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/db.dart';
import '../data/providers.dart';
import 'task_menu.dart';
import 'task_page.dart';

/// Green through yellow to red, faint without any urgency.
Color urgencyColor(double score, ColorScheme scheme) => score < 1
    ? scheme.outlineVariant.withValues(alpha: .4)
    : HSVColor.fromAHSV(1, 120 * (1 - score / 100), .75, .85).toColor();

const priorityLabels = ['Keine', 'Niedrig', 'Mittel', 'Hoch'];

Color? priorityColor(int priority) =>
    [null, Colors.blue, Colors.orange, Colors.red][priority];

class TaskTile extends ConsumerWidget {
  const TaskTile(
    this.task, {
    super.key,
    this.listId,
    this.inParent = false,
    this.handle,
  });

  final Task task;

  /// List that is being shown, its name is left out.
  final String? listId;

  /// Shown below its parent, whose name is left out.
  final bool inParent;
  final Widget? handle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final scheme = Theme.of(context).colorScheme;
    final closed = task.status != Status.open;
    final overdue = tree.isOverdue(task);
    final parent = inParent ? null : tree.parentOf(task);
    final children = tree.childrenOf(task);
    final lists = {
      for (final l in ref.watch(listsProvider).value ?? <TaskList>[]) l.id: l,
    };
    final meta = <Widget>[
      if (task.status == Status.missed)
        _Meta(Icons.event_busy, 'Verpasst', color: scheme.error),
      if (task.status == Status.dropped) const _Meta(Icons.block, 'Verworfen'),
      if (parent != null) _Meta(Icons.subdirectory_arrow_right, parent.title),
      if (task.start case final w? when !tree.isStarted(task))
        _Meta(Icons.play_arrow_outlined, 'ab ${whenLabel(w, tree.today)}'),
      if (task.plannedStart ?? task.plannedEnd case final w?)
        _Meta(Icons.event_outlined, whenLabel(w, tree.today)),
      if (task.due case final w?)
        _Meta(
          Icons.flag_outlined,
          whenLabel(w, tree.today),
          color: overdue ? scheme.error : null,
        ),
      if (children.isNotEmpty)
        _Meta(
          Icons.account_tree_outlined,
          '${children.where((c) => c.status != Status.open).length}'
          '/${children.length}',
        ),
      if (task.templateId != null) const _Meta(Icons.repeat, null),
      if (task.notes.isNotEmpty) const _Meta(Icons.notes, null),
      for (final e in tree.entriesOf(task))
        if (e.listId != listId && lists[e.listId] != null)
          _Meta(
            Icons.circle,
            lists[e.listId]!.name,
            iconColor: Color(lists[e.listId]!.color),
          ),
    ];
    return Dismissible(
      key: ValueKey(task.id),
      background: _SwipeHint(
        closed ? Icons.undo : Icons.check,
        closed ? 'Öffnen' : 'Erledigt',
        Colors.green,
        Alignment.centerLeft,
      ),
      secondaryBackground: const _SwipeHint(
        Icons.event_outlined,
        'Planen',
        Colors.indigo,
        Alignment.centerRight,
      ),
      // The list changes through the data, not through the gesture.
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await toggleTask(context, ref, task);
        } else {
          await planTask(context, ref, task);
        }
        return false;
      },
      child: Card(
        child: InkWell(
          onTap: () => openTask(context, task.id),
          onLongPress: () => showTaskMenu(context, ref, task),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TaskCheck(task),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                decoration: closed
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: closed ? scheme.onSurfaceVariant : null,
                              ),
                        ),
                        if (meta.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 2,
                              children: meta,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                ?handle,
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Dringlichkeit ${tree.urgencyOf(task).round()}',
                  child: Container(
                    width: 6,
                    color: urgencyColor(tree.urgencyOf(task), scheme),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Check mark inside a ring that shows the progress of subtasks and targets.
class TaskCheck extends ConsumerWidget {
  const TaskCheck(this.task, {super.key});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final progress = ref.watch(treeProvider).progressOf(task);
    final color = priorityColor(task.priority) ?? scheme.outline;
    final closed = task.status != Status.open;
    return Semantics(
      checked: closed,
      label: task.title,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => toggleTask(context, ref, task),
        child: SizedBox(
          width: 52,
          child: Center(
            child: SizedBox.square(
              dimension: 24,
              child: closed
                  ? Icon(Icons.check_circle, color: scheme.primary)
                  : progress == null
                  ? Icon(Icons.circle_outlined, color: color)
                  : CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 3,
                      color: scheme.primary,
                      backgroundColor: color.withValues(alpha: .4),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text, {this.color, this.iconColor});

  final IconData icon;
  final String? text;
  final Color? color, iconColor;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: icon == Icons.circle ? 9 : 14,
          color: iconColor ?? tint,
        ),
        if (text != null) ...[
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: tint),
            ),
          ),
        ],
      ],
    );
  }
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint(this.icon, this.label, this.color, this.alignment);

  final IconData icon;
  final String label;
  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .2),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Icon(icon, color: color),
        Text(label),
      ],
    ),
  );
}

void openTask(BuildContext context, String id) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => TaskPage(id)),
);
