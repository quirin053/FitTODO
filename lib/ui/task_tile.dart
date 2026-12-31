import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../core/repeat.dart';
import '../data/places.dart';
import '../data/providers.dart';
import '../data/recurrence.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import 'people.dart';
import 'selection.dart';
import 'targets.dart';
import 'task_menu.dart';
import 'task_page.dart';
import 'templates_page.dart';
import 'theme.dart';
import 'tracking_sheet.dart';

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
    this.options = const ViewOptions(),
  });

  final Task task;

  /// List that is being shown, its name is left out.
  final String? listId;

  /// Shown below a parent, whose name is left out if it is the only one.
  final bool inParent;
  final Widget? handle;
  final ViewOptions options;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final scheme = Theme.of(context).colorScheme;
    final closed = task.status != Status.open;
    final overdue = tree.isOverdue(task);
    final parents = tree.parentsOf(task);
    final children = tree.childrenOf(task);
    final lists = {for (final l in tree.lists) l.id: l};
    final targets = tree.targetsOf(task);
    final activities = {
      for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
        a.id: a.name,
    };
    final next = targets
        .where((t) => tree.targetProgress(t) < 1)
        .firstOrNull
        ?.activityId;
    final spent = tree.spent[task.id] ?? 0;
    final timed = task.estimate != null || spent > 0 && !task.isTemplate;
    final root = task.isTemplate && task.parentId == null;
    final selected = ref.watch(
      selectionProvider.select((s) => s.contains(task.id)),
    );
    final selecting = ref.watch(selectionProvider.select((s) => s.isNotEmpty));
    void select() => ref.read(selectionProvider.notifier).toggle(task.id);
    final meta = <Widget>[
      if (task.label.isNotEmpty && task.title.isNotEmpty)
        _Meta(Icons.title, task.title),
      if (task.rrule case final rule? when options.shows(Field.repeat)) ...[
        _Meta(Icons.repeat, Repeat.parse(rule).label),
        if (ref.watch(nextProvider(task.id)).value case final day?)
          _Meta(Icons.arrow_forward, whenLabel(day, tree.today)),
      ],
      if (task.status == Status.missed)
        _Meta(Icons.event_busy, 'Verpasst', color: scheme.error),
      if (task.status == Status.dropped) const _Meta(Icons.block, 'Verworfen'),
      // Below one parent only the others are news.
      if (parents.length > (inParent ? 1 : 0) && options.shows(Field.parent))
        _Meta(
          Icons.subdirectory_arrow_right,
          parents.map((p) => p.name).join(', '),
        ),
      if (task.inToday && !closed && options.shows(Field.planned))
        const _Meta(Icons.wb_sunny_outlined, null),
      if (task.start case final w?
          when !tree.isStarted(task) && options.shows(Field.start))
        _Meta(Icons.play_arrow_outlined, 'ab ${whenLabel(w, tree.today)}'),
      if (task.plannedStart ?? task.plannedEnd case final w?
          when options.shows(Field.planned))
        _Meta(Icons.event_outlined, whenLabel(w, tree.today)),
      if (task.due case final w? when options.shows(Field.due))
        _Meta(
          Icons.flag_outlined,
          whenLabel(w, tree.today),
          color: overdue ? scheme.error : null,
        ),
      if (timed && options.shows(Field.estimate))
        // A time target already shows both numbers.
        if (task.estimate != null || !targets.any((t) => t.metricId == 'time'))
          _Meta(
            Icons.timelapse,
            task.isTemplate
                ? durationLabel(task.estimate!)
                : effortLabel(spent, task.estimate),
          ),
      if (options.shows(Field.targets))
        for (final t in targets)
          _Meta(
            Icons.bolt,
            '${activities[t.activityId] ?? ''} ${targetLabel(ref, tree, t)}',
          ),
      if (children.isNotEmpty && options.shows(Field.children))
        _Meta(
          Icons.account_tree_outlined,
          task.isTemplate
              ? '${children.length}'
              : '${children.where((c) => c.status != Status.open).length}'
                    '/${children.length}',
        ),
      if (task.templateId != null && options.shows(Field.repeat))
        const _Meta(Icons.repeat, null),
      if (options.shows(Field.marks)) ...[
        if (tree.remindersOf(task).isNotEmpty)
          const _Meta(Icons.notifications_outlined, null),
        for (final (_, place) in ref.watch(placesOfProvider(task.id)))
          _Meta(Icons.place_outlined, place.name),
        if (task.notes.isNotEmpty) const _Meta(Icons.notes, null),
      ],
      if (options.shows(Field.lists))
        for (final e in tree.entriesOf(task))
          if (e.listId != listId && lists[e.listId] != null)
            _Meta(
              Icons.circle,
              lists[e.listId]!.name,
              iconColor: Color(lists[e.listId]!.color),
            ),
      if (options.shows(Field.tags))
        for (final t in tree.tags.values)
          if (tree.tagsOn(task.id).contains(t.id))
            _Meta(Icons.sell_outlined, t.name, iconColor: Color(t.color)),
      if (options.shows(Field.people)) ...[
        if (tree.assignedTo(task) case final ids when ids.isNotEmpty)
          _Meta(Icons.person_outline, peopleLabel(tree, ids)),
        if (tree.doersOf(task) case final ids when closed && ids.isNotEmpty)
          _Meta(Icons.how_to_reg_outlined, peopleLabel(tree, ids)),
      ],
    ];
    final swipe = ref.watch(swipeProvider);
    Widget hint(SwipeAction a, Alignment alignment) => switch (a) {
      SwipeAction.today || SwipeAction.done when root => _SwipeHint(
        Icons.play_arrow,
        'Auslösen',
        a.color,
        alignment,
      ),
      SwipeAction.today || SwipeAction.done when closed => _SwipeHint(
        Icons.undo,
        'Öffnen',
        a.color,
        alignment,
      ),
      SwipeAction.today when task.inToday => _SwipeHint(
        Icons.event_busy_outlined,
        'Aus heute entfernen',
        a.color,
        alignment,
      ),
      _ => _SwipeHint(a.icon, a.label, a.color, alignment),
    };
    void hold() => selecting
        ? select()
        : showTaskMenu(
            context,
            ref,
            task,
            select: inParent || task.isTemplate ? null : select,
          );
    return Dismissible(
      key: ValueKey(task.id),
      direction: selecting
          ? DismissDirection.none
          : DismissDirection.horizontal,
      background: hint(swipe.right, Alignment.centerLeft),
      secondaryBackground: hint(swipe.left, Alignment.centerRight),
      // The list changes through the data, not through the gesture.
      confirmDismiss: (direction) async {
        final action = direction == DismissDirection.startToEnd
            ? swipe.right
            : swipe.left;
        await action.run(context, ref, task);
        return false;
      },
      child: Card(
        color: selected ? scheme.secondaryContainer : null,
        child: InkWell(
          onTap: () {
            if (selecting) return select();
            // It may have been closed so long ago that it is not loaded.
            if (task.closedAt case final at?) {
              ref.read(historyProvider.notifier).reach(at);
            }
            openTask(context, task.id);
          },
          onLongPress: hold,
          onSecondaryTap: hold,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (selecting)
                  SizedBox(
                    width: 52,
                    child: Icon(
                      selected
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: scheme.primary,
                    ),
                  )
                else if (task.isTemplate)
                  SizedBox(
                    width: 52,
                    child: Icon(
                      root ? Icons.copy_all_outlined : Icons.circle_outlined,
                      size: 20,
                      color: scheme.outline,
                    ),
                  )
                else
                  TaskCheck(task),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: options.dense ? 5 : 10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.name.isEmpty ? 'Ohne Titel' : task.name,
                          maxLines: options.dense ? 1 : 3,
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
                            padding: EdgeInsets.only(
                              top: options.dense ? 0 : 4,
                            ),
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
                if (root)
                  IconButton(
                    tooltip: 'Jetzt auslösen',
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => trigger(context, ref, task),
                  )
                else if ((next != null || timed) && !closed && !task.isTemplate)
                  IconButton(
                    tooltip: 'Tracken',
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => showTracking(
                      context,
                      activityId: next ?? targets.firstOrNull?.activityId,
                      taskId: task.id,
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
