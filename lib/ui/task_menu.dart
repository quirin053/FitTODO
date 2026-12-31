import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/store.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import '../data/recurrence.dart';
import 'common.dart';
import 'edits_page.dart';
import 'people.dart';
import 'profiles.dart';
import 'repeat_sheet.dart';
import 'routine_page.dart';
import 'tags.dart';
import 'task_picker.dart';
import 'task_tile.dart';
import 'templates_page.dart';
import 'tracking_sheet.dart';
import 'when_picker.dart';

/// What a swipe over a task can do.
enum SwipeAction {
  today('Zu heute hinzufügen', Icons.today_outlined, Colors.teal),
  done('Erledigen', Icons.check, Colors.green),
  plan('Planen', Icons.event_outlined, Colors.indigo),
  tomorrow('Auf morgen', Icons.redo, Colors.indigo),
  track('Tracken', Icons.play_arrow, Colors.teal),
  lists('Listen', Icons.folder_outlined, Colors.blue),
  menu('Menü', Icons.more_horiz, Colors.blueGrey),
  delete('Löschen', Icons.delete_outline, Colors.red),
  none('Nichts', Icons.block, Colors.grey);

  const SwipeAction(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  Future<void> run(BuildContext context, WidgetRef ref, Task task) async {
    switch (this) {
      case today || done when task.isTemplate && task.parentId == null:
        await trigger(context, ref, task);
      case today when task.status == Status.open && !task.isTemplate:
        await toggleToday(context, ref, task);
      case today || done when !task.isTemplate:
        await toggleTask(context, ref, task);
      case plan:
        await planTask(context, ref, task);
      case tomorrow when !task.isTemplate:
        await postpone(context, ref, task);
      case track when !task.isTemplate:
        final tree = ref.read(treeProvider);
        final next = tree
            .targetsOf(task)
            .where((t) => tree.targetProgress(t) < 1);
        await showTracking(
          context,
          activityId: next.firstOrNull?.activityId,
          taskId: task.id,
        );
      case lists:
        await pickLists(context, ref, task);
      case menu:
        await showTaskMenu(context, ref, task);
      case delete:
        await deleteTask(context, ref, task);
      case _:
    }
  }
}

final swipeProvider = Provider((ref) {
  final s = ref.watch(settingsProvider).value ?? const {};
  final actions = SwipeAction.values.asNameMap();
  return (
    right: actions[s['swipeRight']] ?? SwipeAction.today,
    left: actions[s['swipeLeft']] ?? SwipeAction.plan,
  );
});

/// Whether to close [open] subtasks as well, null to do nothing at all.
Future<bool?> closeBelow(BuildContext context, WidgetRef ref, int open) async {
  final setting = ref.read(settingsProvider).value?['openChildren'];
  if (open == 0 || setting == 'leave') return false;
  if (setting == 'with') return true;
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Offene Subtasks'),
      content: Text(
        open == 1
            ? 'Ein Subtask ist noch offen.'
            : '$open Subtasks sind noch offen.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Offen lassen'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Alle abschließen'),
        ),
      ],
    ),
  );
}

Future<void> toggleTask(BuildContext context, WidgetRef ref, Task task) async {
  final actions = ref.read(taskActions);
  if (task.status != Status.open) {
    final change = await actions.reopen(task);
    if (context.mounted) showUndo(context, 'Wieder geöffnet', change);
    return;
  }
  final open = actions.openBelow([task]).length;
  final all = await closeBelow(context, ref, open);
  if (all == null) return;
  final change = await actions.close(task, withSubtasks: all);
  if (context.mounted) showUndo(context, 'Erledigt', change);
}

/// Moves the planned day to tomorrow and keeps the time of day.
Future<void> postpone(BuildContext context, WidgetRef ref, Task task) async {
  final time = switch (task.plannedStart) {
    final w? => timePart(w),
    _ => null,
  };
  final day = addDays(ref.read(todayProvider), 1);
  final change = await ref
      .read(taskActions)
      .update(task, planned(time == null ? day : '${day}T$time', ref));
  if (context.mounted) showUndo(context, 'Auf morgen verschoben', change);
}

/// Planning for a later day also takes a task out of "Heute".
TasksCompanion planned(String? when, WidgetRef ref) => TasksCompanion(
  plannedStart: Value(when),
  inToday: when != null && dayPart(when).compareTo(ref.read(todayProvider)) > 0
      ? const Value(false)
      : const Value.absent(),
);

/// Puts the task into "Heute" or takes it out again, its dates stay the same.
Future<void> toggleToday(BuildContext context, WidgetRef ref, Task task) async {
  final on = !task.inToday;
  final change = await ref
      .read(taskActions)
      .update(task, TasksCompanion(inToday: Value(on)));
  if (!context.mounted) return;
  final dated = ref.read(treeProvider).isToday(task.copyWith(inToday: false));
  showUndo(
    context,
    on
        ? 'Zu heute hinzugefügt'
        : dated
        ? 'Markierung entfernt, der Termin hält den Task in „Heute“'
        : 'Aus heute entfernt',
    change,
  );
}

Future<void> planTask(BuildContext context, WidgetRef ref, Task task) async {
  final picked = await pickWhen(
    context,
    title: 'Geplant für',
    today: ref.read(todayProvider),
    value: task.plannedStart,
    relative: task.isTemplate,
  );
  if (picked == null) return;
  final change = await ref
      .read(taskActions)
      .update(task, planned(picked.when, ref));
  if (context.mounted) {
    showUndo(
      context,
      picked.when == null
          ? 'Planung entfernt'
          : 'Geplant: ${whenLabel(picked.when!, ref.read(todayProvider))}',
      change,
    );
  }
}

Future<void> deleteTask(BuildContext context, WidgetRef ref, Task task) async {
  final change = await ref.read(taskActions).delete(task);
  if (context.mounted) showUndo(context, 'Gelöscht', change);
}

/// [select] starts selecting several tasks where that is possible.
Future<void> showTaskMenu(
  BuildContext context,
  WidgetRef ref,
  Task task, {
  VoidCallback? select,
}) {
  final actions = ref.read(taskActions);
  return showSheet<void>(
    context,
    title: task.name,
    builder: (sheet) => Column(
      children: [
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (final (i, label) in priorityLabels.indexed)
              ButtonSegment(value: i, label: Text(label)),
          ],
          selected: {task.priority},
          onSelectionChanged: (s) async {
            Navigator.pop(sheet);
            final change = await actions.update(
              task,
              TasksCompanion(priority: Value(s.single)),
            );
            if (context.mounted) {
              showUndo(context, 'Priorität geändert', change);
            }
          },
        ),
        const SizedBox(height: 8),
        if (task.isTemplate && task.parentId == null)
          SheetAction(
            Icons.play_arrow,
            'Jetzt auslösen',
            () => trigger(context, ref, task),
          ),
        if (select != null)
          SheetAction(Icons.checklist, 'Mehrere auswählen', select),
        SheetAction(
          Icons.event_outlined,
          'Planen …',
          () => planTask(context, ref, task),
        ),
        if (task.status == Status.open && !task.isTemplate)
          SheetAction(
            Icons.redo,
            'Auf morgen verschieben',
            () => postpone(context, ref, task),
          ),
        if (task.status == Status.open && !task.isTemplate)
          SheetAction(
            Icons.loop,
            'Routine starten …',
            () => pickRoutine(context, ref, taskId: task.id),
            hint: 'Pomodoro oder Zirkel für diesen Task',
          ),
        SheetAction(
          Icons.folder_outlined,
          'Listen …',
          () => pickLists(context, ref, task),
        ),
        ...peopleActions(context, ref, [task], (text, step) async {
          final change = await step();
          if (context.mounted) showUndo(context, text, change);
        }),
        SheetAction(Icons.sell_outlined, 'Tags …', () async {
          final picked = await pickTags(
            context,
            ref.read(treeProvider).tagsOn(task.id),
            space: task.space,
          );
          if (picked == null) return;
          final change = await actions.setTags(task.id, picked);
          if (context.mounted) showUndo(context, 'Tags geändert', change);
        }),
        // Defaults would bring tasks by themselves.
        if (ref.read(treeProvider).parentOf(task) == null &&
            !ref.read(treeProvider).isDefaults(task.id))
          SheetAction(
            Icons.repeat,
            'Wiederholen …',
            () => editRepeat(context, ref, task),
          ),
        if (ref.read(treeProvider).byId[task.templateId] case final t?)
          SheetAction(
            Icons.copy_all_outlined,
            'Vorlage öffnen',
            () => openTask(context, t.id),
          )
        else if (!task.isTemplate)
          SheetAction(
            Icons.copy_all_outlined,
            'Als Vorlage speichern',
            () async {
              final (_, change) = await ref
                  .read(recurrence)
                  .fromTask(ref.read(treeProvider), task);
              if (context.mounted) {
                showUndo(context, 'Vorlage angelegt', change);
              }
            },
          ),
        SheetAction(Icons.content_copy, 'Duplizieren', () async {
          final (_, change) = await actions.duplicate(task);
          if (context.mounted) showUndo(context, 'Dupliziert', change);
        }),
        SheetAction(Icons.add, 'Subtask hinzufügen …', () async {
          final title = await askText(context, 'Neuer Subtask');
          if (title == null || title.trim().isEmpty) return;
          final (_, change) = await actions.add(
            TasksCompanion(
              title: Value(title.trim()),
              parentId: Value(task.id),
              isTemplate: Value(task.isTemplate),
            ),
          );
          if (context.mounted) showUndo(context, 'Subtask angelegt', change);
        }),
        if (!task.isTemplate)
          SheetAction(
            Icons.playlist_add,
            'Vorhandene Tasks als Subtasks …',
            () => addExistingParts(context, ref, task),
          ),
        SheetAction(
          Icons.history,
          'Verlauf',
          () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => EditsPage(task)),
          ),
          hint: 'Was wann auf welchem Gerät geändert wurde',
        ),
        SheetAction(
          Icons.account_tree_outlined,
          task.isTemplate ? 'Übergeordneter Task …' : 'Übergeordnete Tasks …',
          () => pickParents(context, ref, task),
        ),
        if (ref.read(treeProvider).parentOf(task) != null && !task.isTemplate)
          SheetAction(
            task.listed
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            task.listed ? 'In Listen ausblenden' : 'In Listen zeigen',
            () async {
              final change = await actions.update(
                task,
                TasksCompanion(listed: Value(!task.listed)),
              );
              if (context.mounted) {
                showUndo(
                  context,
                  task.listed ? 'In Listen ausgeblendet' : 'In Listen sichtbar',
                  change,
                );
              }
            },
          ),
        ...moveToProfile(context, ref, ref.read(treeProvider).profileOf(task), (
          id,
        ) async {
          final change = await actions.toProfile([task], id);
          if (context.mounted) showUndo(context, 'Verschoben', change);
        }),
        if (task.status == Status.open && !task.isTemplate)
          SheetAction(Icons.block, 'Wird nicht erledigt', () async {
            final change = await actions.close(
              task,
              status: Status.dropped,
              withSubtasks: true,
            );
            if (context.mounted) showUndo(context, 'Verworfen', change);
          }),
        if (task.isTemplate && task.parentId == null)
          SheetAction(
            Icons.check_circle_outline,
            'In normalen Task umwandeln',
            () async {
              final (id, created) = await ref
                  .read(recurrence)
                  .create(ref.read(treeProvider), task, whenOf(DateTime.now()));
              final removed = await actions.delete(task);
              if (!context.mounted) return;
              showUndo(context, 'Umgewandelt', created.then(removed));
              Navigator.popUntil(context, (r) => r.isFirst);
              openTask(context, id);
            },
          ),
        SheetAction(
          Icons.delete_outline,
          'Löschen',
          () => deleteTask(context, ref, task),
        ),
      ],
    ),
  );
}

Future<void> pickLists(BuildContext context, WidgetRef ref, Task task) async {
  final result = await chooseLists(context, ref, {
    for (final e in ref.read(treeProvider).entriesOf(task)) e.listId,
  });
  if (result == null) return;
  final change = await ref.read(taskActions).setLists(task, result);
  if (context.mounted) showUndo(context, 'Listen geändert', change);
}

Future<Set<String>?> chooseLists(
  BuildContext context,
  WidgetRef ref,
  Set<String> initial,
) {
  final lists = flattenLists(ref.read(hereProvider).lists);
  final chosen = {...initial};
  return showSheet<Set<String>>(
    context,
    title: 'Listen',
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lists.isEmpty)
            const Text('Listen legst du im Bereich „Listen“ an.'),
          for (final (list, depth) in lists)
            CheckboxListTile(
              contentPadding: EdgeInsets.only(left: 4 + depth * 20),
              secondary: Icon(Icons.circle, size: 14, color: Color(list.color)),
              title: Text(list.name),
              value: chosen.contains(list.id),
              onChanged: (on) => setState(
                () => on! ? chosen.add(list.id) : chosen.remove(list.id),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context, chosen),
            child: const Text('Übernehmen'),
          ),
        ],
      ),
    ),
  );
}

Future<void> pickParents(BuildContext context, WidgetRef ref, Task task) async {
  final change = await chooseParents(context, ref, [task]);
  if (change != null && context.mounted) {
    showUndo(context, 'Übergeordnete Tasks geändert', change);
  }
}

/// Changes what all [tasks] belong to. Parents that only some of them have
/// stay as they are.
Future<Change?> chooseParents(
  BuildContext context,
  WidgetRef ref,
  List<Task> tasks,
) async {
  final tree = ref.read(hereProvider), actions = ref.read(taskActions);
  final initial = [
    for (final p in tree.parentsOf(tasks.first))
      if (tasks.every((t) => tree.parentsOf(t).any((x) => x.id == p.id))) p,
  ];
  // Triggering copies a template as a whole, its parts belong to it alone.
  final single = tasks.first.isTemplate;
  final options = [
    ...initial,
    for (final t in tree.byId.values)
      if (t.status == Status.open &&
          tree.contains(t) &&
          !initial.contains(t) &&
          tasks.every((task) => actions.canMove(task, t)))
        t,
  ];
  var filter = '';
  final chosen = {...initial};
  final done = await showSheet<bool>(
    context,
    title: single ? 'Übergeordneter Task' : 'Übergeordnete Tasks',
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Suchen',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => filter = v.toLowerCase()),
          ),
          for (final t in {
            ...chosen,
            ...options
                .where((t) => t.name.toLowerCase().contains(filter))
                .take(30),
          })
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.name),
              subtitle: tree.parentOf(t) == null
                  ? null
                  : Text(tree.pathOf(t).map((a) => a.name).join(' › ')),
              value: chosen.contains(t),
              onChanged: (on) => setState(() {
                if (single) chosen.clear();
                on! ? chosen.add(t) : chosen.remove(t);
              }),
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Übernehmen'),
          ),
        ],
      ),
    ),
  );
  if (done == null) return null;
  var change = await actions.store.write(const []);
  for (final t in tasks) {
    change = change.then(
      await actions.setParents(t, [
        for (final p in tree.parentsOf(t))
          if (!initial.contains(p)) p,
        ...chosen,
      ]),
    );
  }
  return change;
}
