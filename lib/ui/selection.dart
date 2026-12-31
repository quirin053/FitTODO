import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/store.dart';
import '../data/task_actions.dart';
import 'common.dart';
import 'people.dart';
import 'profiles.dart';
import 'tags.dart';
import 'task_menu.dart';
import 'task_tile.dart';
import 'when_picker.dart';

/// Ids of the selected tasks. Taps select while there are any.
final selectionProvider = NotifierProvider(Selection.new);

class Selection extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) =>
      state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
  void set(Iterable<String> ids) => state = {...ids};
  void clear() => state = const {};
}

/// Takes the place of the app bar while tasks are selected.
class SelectionBar extends ConsumerWidget implements PreferredSizeWidget {
  const SelectionBar(this.shown, {super.key});

  /// Everything that can be selected here.
  final List<Task> shown;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(selectionProvider);
    final selection = ref.read(selectionProvider.notifier);
    final actions = ref.read(taskActions);
    final tasks = [
      for (final t in shown)
        if (ids.contains(t.id)) t,
    ];

    /// Runs one step for all tasks and offers to undo it as a whole.
    Future<void> run(String text, Future<Change> Function() step) async {
      selection.clear();
      final change = await step();
      if (context.mounted) showUndo(context, '$text: ${tasks.length}', change);
    }

    Future<Change> each(Future<Change> Function(Task) step) async {
      var all = await step(tasks.first);
      for (final t in tasks.skip(1)) {
        all = all.then(await step(t));
      }
      return all;
    }

    Future<void> done() async {
      final open = actions.openBelow(tasks).length;
      final all = await closeBelow(context, ref, open);
      if (all == null) return;
      await run('Erledigt', () => actions.closeAll(tasks, withSubtasks: all));
    }

    Future<void> plan() async {
      final picked = await pickWhen(
        context,
        title: 'Geplant für',
        today: ref.read(todayProvider),
        value: tasks.first.plannedStart,
      );
      if (picked == null) return;
      await run(
        'Geplant',
        () => each((t) => actions.update(t, planned(picked.when, ref))),
      );
    }

    return AppBar(
      leading: IconButton(
        tooltip: 'Auswahl beenden',
        icon: const Icon(Icons.close),
        onPressed: selection.clear,
      ),
      title: Text('${tasks.length} ausgewählt'),
      actions: [
        IconButton(
          tooltip: 'Erledigen',
          icon: const Icon(Icons.check),
          onPressed: tasks.isEmpty ? null : done,
        ),
        IconButton(
          tooltip: 'Planen',
          icon: const Icon(Icons.event_outlined),
          onPressed: tasks.isEmpty ? null : plan,
        ),
        IconButton(
          tooltip: 'Weitere Aktionen',
          icon: const Icon(Icons.more_vert),
          onPressed: () => showSheet<void>(
            context,
            title: '${tasks.length} ausgewählt',
            builder: (sheet) => Column(
              children: [
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  emptySelectionAllowed: true,
                  segments: [
                    for (final (i, label) in priorityLabels.indexed)
                      ButtonSegment(value: i, label: Text(label)),
                  ],
                  selected: const {},
                  onSelectionChanged: (s) {
                    Navigator.pop(sheet);
                    run(
                      'Priorität geändert',
                      () => each(
                        (t) => actions.update(
                          t,
                          TasksCompanion(priority: Value(s.single)),
                        ),
                      ),
                    );
                  },
                ),
                SheetAction(
                  Icons.select_all,
                  'Alle auswählen',
                  () => selection.set([for (final t in shown) t.id]),
                ),
                SheetAction(Icons.folder_outlined, 'Listen …', () async {
                  final lists = await chooseLists(context, ref, const {});
                  if (lists == null) return;
                  await run(
                    'Verschoben',
                    () => each((t) => actions.setLists(t, lists)),
                  );
                }),
                ...peopleActions(context, ref, tasks, run),
                SheetAction(Icons.sell_outlined, 'Tags hinzufügen …', () async {
                  final spaces = {for (final t in tasks) t.space};
                  final tags = await pickTags(
                    context,
                    const {},
                    space: spaces.length == 1 ? spaces.single : null,
                  );
                  if (tags == null || tags.isEmpty) return;
                  await run(
                    'Tags ergänzt',
                    () => each(
                      (t) => actions.setTags(t.id, {
                        ...actions.tree.tagsOn(t.id),
                        ...tags,
                      }),
                    ),
                  );
                }),
                SheetAction(
                  Icons.account_tree_outlined,
                  'Übergeordnete Tasks …',
                  () async {
                    final change = await chooseParents(context, ref, tasks);
                    if (change != null) {
                      await run('Zugeordnet', () async => change);
                    }
                  },
                ),
                ...moveToProfile(
                  context,
                  ref,
                  ref.read(profileProvider),
                  (id) => run('Verschoben', () => actions.toProfile(tasks, id)),
                ),
                SheetAction(
                  Icons.block,
                  'Wird nicht erledigt',
                  () => run(
                    'Verworfen',
                    () => actions.closeAll(
                      tasks,
                      status: Status.dropped,
                      withSubtasks: true,
                    ),
                  ),
                ),
                SheetAction(
                  Icons.delete_outline,
                  'Löschen',
                  () => run('Gelöscht', () => each(actions.delete)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Goes back by one step: first the selection, then the page.
class SelectionScope extends ConsumerWidget {
  const SelectionScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopScope(
    canPop: ref.watch(selectionProvider).isEmpty,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) ref.read(selectionProvider.notifier).clear();
    },
    child: child,
  );
}
