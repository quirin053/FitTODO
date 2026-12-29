import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/filter.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'codes.dart';
import 'breaks.dart';
import 'common.dart';
import 'icons.dart';
import 'profiles.dart';
import 'quick_add.dart';
import 'rewards_page.dart';
import 'search_page.dart';
import 'selection.dart';
import 'task_tile.dart';
import 'templates_page.dart';

/// A list, a saved filter or a fixed selection of tasks.
class TaskView {
  const TaskView(
    this.id,
    this.title,
    this.icon,
    this.test, {
    this.listId,
    this.sort = SortMode.urgency,
    this.open = true,
  });

  TaskView.list(TaskList l)
    : this(
        'list:${l.id}',
        l.name,
        appIcons[l.icon] ?? Icons.list,
        (tree, t, o) => tree
            .listsOf(t)
            .any((o.sublists ? tree.inside(l.id) : {l.id}).contains),
        listId: l.id,
        sort: SortMode.manual,
      );

  factory TaskView.saved(SavedView v) {
    final filter = Filter.decode(v.filter);
    return TaskView(
      'saved:${v.id}',
      v.name,
      appIcons[v.icon] ?? Icons.filter_alt_outlined,
      (tree, t, _) => filter.matches(tree, t),
      listId: filter.lists.length == 1 ? filter.lists.single : null,
      open: filter.open,
    );
  }

  final String id, title;
  final IconData icon;

  /// Says nothing about the status, see [open].
  final bool Function(Tree tree, Task task, ViewOptions options) test;
  final String? listId;
  final SortMode sort;

  /// Shows open or closed tasks, null for both.
  final bool? open;

  static final today = TaskView(
    'today',
    'Heute',
    Icons.today,
    (tree, t, _) => tree.isToday(t),
  );
  static final upcoming = TaskView(
    'upcoming',
    'Demnächst',
    Icons.date_range,
    (tree, t, _) => tree.isUpcoming(t) && !tree.isToday(t),
    sort: SortMode.date,
  );
  static final all = TaskView(
    'all',
    'Alle offenen',
    Icons.all_inbox,
    (_, _, _) => true,
  );
  static final unassigned = TaskView(
    'unassigned',
    'Ohne Liste',
    Icons.inbox_outlined,
    (tree, t, _) => tree.listsOf(t).isEmpty,
  );
  static final closed = TaskView(
    'closed',
    'Erledigt',
    Icons.done_all,
    (_, _, _) => true,
    open: false,
  );

  static final fixed = [today, upcoming, all, unassigned, closed];

  /// The one with this [id], such as "today" or "list:…". Null if it is gone.
  static TaskView? find(String id, Tree tree, List<SavedView> saved) {
    final [kind, ...rest] = id.split(':');
    final own = rest.join(':');
    return switch (kind) {
      'list' =>
        tree.lists.where((l) => l.id == own).map(TaskView.list).firstOrNull,
      'saved' =>
        saved.where((v) => v.id == own).map(TaskView.saved).firstOrNull,
      _ => fixed.where((v) => v.id == id).firstOrNull,
    };
  }

  ViewOptions options(WidgetRef ref, {bool listen = true}) {
    final stored = viewOptionsProvider(id);
    return ViewOptions.decode(
      listen ? ref.watch(stored) : ref.read(stored),
      sort,
    );
  }

  Future<void> save(WidgetRef ref, ViewOptions o) =>
      ref.read(storeProvider).write([
        SettingsCompanion(id: Value('view:$id'), value: Value(o.encode())),
      ]);

  /// Tasks of this view. Subtasks count only if asked for in the view or at
  /// the task, or if they were put into "Heute" by hand.
  List<Task> select(Tree tree, ViewOptions o) => [
    for (final t in tree.tasks)
      if ((o.subtasks || tree.isListed(t) || id == today.id && t.inToday) &&
          (open == null || (t.status == Status.open) == open) &&
          test(tree, t, o))
        t,
  ];

  /// Tasks closed at [since] or later that would belong here.
  List<Task> recent(Tree tree, ViewOptions o, int since) => [
    for (final t in tree.tasks)
      if (t.status != Status.open &&
          (t.closedAt ?? 0) >= since &&
          (o.subtasks || tree.isListed(t)) &&
          (id == today.id || test(tree, t, o)))
        t,
  ]..sort((a, b) => b.closedAt!.compareTo(a.closedAt!));
}

class TaskViewPage extends ConsumerWidget {
  const TaskViewPage(this.view, {super.key, this.adding = false});

  final TaskView view;

  /// Opens the keyboard for a new task.
  final bool adding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(hereProvider);
    final options = view.options(ref), sort = options.sort;
    void save(ViewOptions o) => view.save(ref, o);

    final closed = view.open == false;
    final tasks = view.select(tree, options);
    closed
        ? tasks.sort((a, b) => (b.closedAt ?? 0).compareTo(a.closedAt ?? 0))
        : tasks.sort(tree.comparator(sort, view.listId));
    final day = DateTime.parse(tree.today)
        .copyWith(hour: ref.watch(dayStartProvider));
    final since = view.id == TaskView.today.id
        ? day
        : day.subtract(Duration(days: ref.watch(archiveDaysProvider) - 1));
    final recent = options.closed && view.open == true
        ? view.recent(tree, options, since.millisecondsSinceEpoch)
        : const <Task>[];
    const padding = EdgeInsets.fromLTRB(12, 4, 12, 96);

    Widget tile(Task t, [Widget? handle]) => Padding(
      key: ValueKey(t.id),
      padding: EdgeInsets.only(bottom: options.dense ? 4 : 8),
      child: TaskTile(t, listId: view.listId, options: options, handle: handle),
    );
    // Below the open tasks, or a way to load more in "Erledigt".
    final footer = <Widget>[
      if (closed)
        TextButton(
          onPressed: ref.read(historyProvider.notifier).more,
          child: Text('Älter als ${ref.watch(historyProvider)} Tage laden'),
        ),
      if (recent.isNotEmpty) const SectionTitle('Erledigt'),
      for (final t in recent) tile(t),
    ];

    final bar = GlobalObjectKey(context);
    return SelectionScope(
      child: NotesAbove(
        bar,
        child: Scaffold(
          appBar: ref.watch(selectionProvider).isNotEmpty
              ? SelectionBar([...tasks, ...recent])
              : AppBar(
                  leading: view.id == TaskView.today.id
                      ? profileButton(context, ref)
                      : null,
                  title: Text(view.title),
                  actions: [
                    if (view.id == TaskView.today.id) ?scanButton(context, ref),
                    IconButton(
                      tooltip: 'Suchen',
                      icon: const Icon(Icons.search),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const SearchPage(),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: options.subtasks
                          ? 'Subtasks ausblenden'
                          : 'Subtasks einblenden',
                      isSelected: options.subtasks,
                      icon: const Icon(Icons.account_tree_outlined),
                      selectedIcon: const Icon(Icons.account_tree),
                      onPressed: () => save(options.toggle('sub')),
                    ),
                    IconButton(
                      tooltip: 'Ansicht anpassen',
                      icon: const Icon(Icons.tune),
                      onPressed: () => showSheet<void>(
                        context,
                        title: 'Ansicht anpassen',
                        builder: (_) => _OptionsForm(view, save),
                      ),
                    ),
                  ],
                ),
          body: Column(
            children: [
              if (view.id == TaskView.today.id &&
                  ref.watch(showCharacterProvider))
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
              if (view.id == TaskView.today.id)
                Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 4),
                      child: BreakBanner(),
                    ),
                  ),
                ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: tasks.isEmpty && footer.isEmpty
                        ? EmptyHint(view.icon, 'Hier ist gerade nichts offen.')
                        : CustomScrollView(
                            slivers: [
                              SliverPadding(
                                padding: padding.copyWith(bottom: 0),
                                sliver: sort == SortMode.manual && !closed
                                    ? SliverReorderableList(
                                        itemCount: tasks.length,
                                        onReorderItem: (from, to) => _reorder(
                                          ref,
                                          tree,
                                          tasks,
                                          from,
                                          to,
                                        ),
                                        itemBuilder: (_, i) => tile(
                                          tasks[i],
                                          ReorderableDragStartListener(
                                            index: i,
                                            child: const Icon(
                                              Icons.drag_indicator,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      )
                                    : SliverList.builder(
                                        itemCount: tasks.length,
                                        itemBuilder: (_, i) => tile(tasks[i]),
                                      ),
                              ),
                              SliverPadding(
                                padding: padding.copyWith(top: 0),
                                sliver: SliverList.list(children: footer),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              if (!closed && ref.watch(selectionProvider).isEmpty)
                QuickAddBar(view, key: bar, autofocus: adding),
            ],
          ),
        ),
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

class _OptionsForm extends ConsumerWidget {
  const _OptionsForm(this.view, this.save);

  final TaskView view;
  final ValueChanged<ViewOptions> save;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = view.options(ref);
    final lists = ref.watch(treeProvider).lists;
    final list = lists.where((l) => l.id == view.listId).firstOrNull;
    final hasSublists = lists.any(
      (l) => l.parentId != null && l.parentId == view.listId,
    );
    Widget toggle(String flag, String title, [String? hint]) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: hint == null ? null : Text(hint),
      value: o.flags.contains(flag),
      onChanged: (_) => save(o.toggle(flag)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view.open != false)
          SegmentedButton<SortMode>(
            showSelectedIcon: false,
            segments: [
              for (final s in SortMode.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {o.sort},
            onSelectionChanged: (s) => save(o.sorted(s.single)),
          ),
        toggle(
          'sub',
          'Alle Subtasks einzeln zeigen',
          'Sonst nur die, bei denen es eingeschaltet ist',
        ),
        if (hasSublists && view.id.startsWith('list:'))
          toggle('lists', 'Unterlisten einbeziehen'),
        if (view.open ?? false)
          toggle(
            'closed',
            'Erledigte zeigen',
            view.id == TaskView.today.id
                ? 'Was heute erledigt wurde'
                : 'Aus den letzten ${ref.watch(archiveDaysProvider)} Tagen',
          ),
        toggle('dense', 'Kompakt'),
        if (view.open != false) ...[
          toggle('plain', 'Knöpfe für Vorlagen ausblenden'),
          SheetAction(
            Icons.copy_all_outlined,
            view.listId == null ? 'Vorlagen …' : 'Vorlagen dieser Liste …',
            () => openTemplates(context, listId: view.listId),
          ),
          if (list != null && view.id.startsWith('list:'))
            SheetAction(
              Icons.playlist_add_check,
              'Vorgaben für neue Tasks …',
              () => openDefaults(context, ref, list),
              hint: 'Priorität, Termine, Tags, Skills, XP und mehr',
            ),
        ],
        const SectionTitle('Angaben'),
        Wrap(
          spacing: 8,
          children: [
            for (final f in Field.values)
              FilterChip(
                label: Text(f.label),
                showCheckmark: false,
                selected: o.shows(f),
                onSelected: (_) => save(o.toggle('-${f.name}')),
              ),
          ],
        ),
      ],
    );
  }
}
