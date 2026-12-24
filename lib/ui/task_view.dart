import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';
import 'icons.dart';
import 'quick_add.dart';
import 'rewards_page.dart';
import 'task_tile.dart';

/// A list or a fixed selection of tasks.
class TaskView {
  const TaskView(
    this.id,
    this.title,
    this.icon,
    this.test, {
    this.listId,
    this.sort = SortMode.urgency,
  });

  TaskView.list(TaskList l)
    : this(
        'list:${l.id}',
        l.name,
        appIcons[l.icon] ?? Icons.list,
        (tree, t) => t.status == Status.open && tree.listsOf(t).contains(l.id),
        listId: l.id,
        sort: SortMode.manual,
      );

  final String id, title;
  final IconData icon;
  final bool Function(Tree tree, Task task) test;
  final String? listId;
  final SortMode sort;

  static final today = TaskView(
    'today',
    'Heute',
    Icons.today,
    (tree, t) => tree.isToday(t),
  );
  static final upcoming = TaskView(
    'upcoming',
    'Demnächst',
    Icons.date_range,
    (tree, t) => tree.isUpcoming(t) && !tree.isToday(t),
    sort: SortMode.date,
  );
  static final all = TaskView(
    'all',
    'Alle offenen',
    Icons.all_inbox,
    (_, t) => t.status == Status.open,
  );
  static final unassigned = TaskView(
    'unassigned',
    'Nicht zugeordnet',
    Icons.inbox_outlined,
    (tree, t) => t.status == Status.open && tree.listsOf(t).isEmpty,
  );
  static final closed = TaskView(
    'closed',
    'Erledigt',
    Icons.done_all,
    (_, t) => t.status != Status.open,
  );

  /// Tasks of this view. Subtasks count only if asked for.
  List<Task> select(Tree tree, {required bool subtasks}) => [
    for (final t in tree.tasks)
      if (test(tree, t) && (subtasks || tree.parentOf(t) == null)) t,
  ];
}

class TaskViewPage extends ConsumerWidget {
  const TaskViewPage(this.view, {super.key});

  final TaskView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final key = 'view:${view.id}';
    final saved = ref.watch(
      settingsProvider.select((s) => s.value?[key]?.split(',')),
    );
    final sort = SortMode.values.asNameMap()[saved?.first] ?? view.sort;
    final subtasks = saved?.last == 'sub';
    void save(SortMode sort, bool subtasks) => ref.read(storeProvider).write([
      SettingsCompanion(
        id: Value(key),
        value: Value('${sort.name},${subtasks ? 'sub' : ''}'),
      ),
    ]);

    final closed = view.id == TaskView.closed.id;
    final tasks = view.select(tree, subtasks: subtasks);
    closed
        ? tasks.sort((a, b) => (b.closedAt ?? 0).compareTo(a.closedAt ?? 0))
        : tasks.sort(tree.comparator(sort, view.listId));
    const padding = EdgeInsets.fromLTRB(12, 4, 12, 96);

    return Scaffold(
      appBar: AppBar(
        title: Text(view.title),
        actions: [
          IconButton(
            tooltip: subtasks ? 'Subtasks ausblenden' : 'Subtasks einblenden',
            isSelected: subtasks,
            icon: const Icon(Icons.account_tree_outlined),
            selectedIcon: const Icon(Icons.account_tree),
            onPressed: () => save(sort, !subtasks),
          ),
          if (!closed)
            PopupMenuButton<SortMode>(
              tooltip: 'Sortierung',
              icon: const Icon(Icons.sort),
              initialValue: sort,
              onSelected: (s) => save(s, subtasks),
              itemBuilder: (_) => [
                for (final s in SortMode.values)
                  PopupMenuItem(value: s, child: Text(s.label)),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          if (view.id == TaskView.today.id && ref.watch(showCharacterProvider))
            Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: const Padding(
                  padding: EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: CharacterCard(),
                ),
              ),
            ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: tasks.isEmpty && !closed
                    ? EmptyHint(view.icon, 'Hier ist gerade nichts offen.')
                    : sort == SortMode.manual && !closed
                    ? ReorderableListView.builder(
                        padding: padding,
                        buildDefaultDragHandles: false,
                        itemCount: tasks.length,
                        onReorderItem: (from, to) =>
                            _reorder(ref, tree, tasks, from, to),
                        itemBuilder: (_, i) => Padding(
                          key: ValueKey(tasks[i].id),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TaskTile(
                            tasks[i],
                            listId: view.listId,
                            handle: ReorderableDragStartListener(
                              index: i,
                              child: const Icon(Icons.drag_indicator, size: 20),
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: padding,
                        itemCount: tasks.length + (closed ? 1 : 0),
                        itemBuilder: (_, i) => i == tasks.length
                            ? TextButton(
                                onPressed: ref
                                    .read(historyProvider.notifier)
                                    .more,
                                child: Text(
                                  'Älter als ${ref.watch(historyProvider)} Tage laden',
                                ),
                              )
                            : Padding(
                                key: ValueKey(tasks[i].id),
                                padding: const EdgeInsets.only(bottom: 8),
                                child: TaskTile(tasks[i], listId: view.listId),
                              ),
                      ),
              ),
            ),
          ),
          if (!closed) QuickAddBar(view),
        ],
      ),
    );
  }

  void _reorder(WidgetRef ref, Tree tree, List<Task> tasks, int from, int to) {
    final rest = [...tasks]..removeAt(from);
    double? at(int i) => i < 0 || i >= rest.length
        ? null
        : tree.positionOf(rest[i], view.listId);
    ref
        .read(taskActions)
        .reorder(
          tasks[from],
          before: at(to - 1),
          after: at(to),
          listId: view.listId,
        );
  }
}
