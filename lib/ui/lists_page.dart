import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'codes.dart';
import 'common.dart';
import 'folders.dart';
import 'icons.dart';
import 'profiles.dart';
import 'search_page.dart';
import 'sorting.dart';
import 'task_picker.dart';
import 'task_view.dart';
import 'templates_page.dart';

class ListsPage extends ConsumerStatefulWidget {
  const ListsPage({super.key});

  @override
  ConsumerState<ListsPage> createState() => _ListsPageState();
}

class _ListsPageState extends ConsumerState<ListsPage> {
  /// Everything has handles and does nothing else.
  bool _sorting = false;

  @override
  Widget build(BuildContext context) {
    final tree = ref.watch(hereProvider);
    final lists = flattenLists(tree.lists);
    // A folder takes the topmost lists, each with everything below it.
    final below = <String, List<(TaskList, int)>>{};
    for (final (list, depth) in lists) {
      (depth == 0 ? below[list.id] = [] : below.values.last).add((list, depth));
    }
    final foldered = Foldered<TaskList>(
      FolderKind.lists,
      [for (final l in below.values) l.first.$1],
      id: (l) => l.id,
      name: (l) => l.name,
      folder: (l) => l.folderId,
      move: (id, f) => TaskListsCompanion(id: Value(id), folderId: f),
      sort: (l) => l.sort,
      place: (id, f, sort) =>
          TaskListsCompanion(id: Value(id), folderId: f, sort: sort),
      parts: (l) => below[l.id]!.sublist(1),
    );
    final actions = ref.watch(taskActions);
    int count(TaskView v) => v.select(tree, v.options(ref)).length;
    final views = [
      for (final v in ref.watch(viewsProvider).value ?? <SavedView>[])
        if (tree.home(v.profile) == tree.profile) v,
    ];
    Future<void> saveView(SavedView v, ViewsCompanion c, String text) async {
      final change = await ref.read(storeProvider).write([
        c.copyWith(id: Value(v.id)),
      ]);
      if (context.mounted) showUndo(context, text, change);
    }

    void open(TaskView v) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => TaskViewPage(v)),
    );

    void viewMenu(SavedView v) => showSheet<void>(
      context,
      title: v.name,
      builder: (_) => Column(
        children: [
          SheetAction(
            Icons.filter_alt_outlined,
            'Filter ändern …',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => SearchPage(view: v)),
            ),
          ),
          SheetAction(Icons.edit_outlined, 'Umbenennen …', () async {
            final name = await askText(context, 'Name', initial: v.name);
            if (name == null || name.trim().isEmpty) return;
            await saveView(
              v,
              ViewsCompanion(name: Value(name.trim())),
              'Ansicht umbenannt',
            );
          }),
          SheetAction(
            Icons.delete_outline,
            'Löschen',
            () => saveView(
              v,
              const ViewsCompanion(deleted: Value(true)),
              'Ansicht gelöscht',
            ),
          ),
        ],
      ),
    );

    Widget viewRow(SavedView v) => _Row(
      key: ValueKey(v.id),
      leading: IconBadge(
        v.icon,
        v.color,
        radius: 14,
        onPick: (icon, color) => saveView(
          v,
          ViewsCompanion(icon: Value(icon), color: Value(color)),
          'Symbol geändert',
        ),
      ),
      title: v.name,
      count: count(TaskView.saved(v)),
      onTap: () => open(TaskView.saved(v)),
      onLongPress: () => viewMenu(v),
    );

    Widget listRow(TaskList list, {bool top = false}) => _Row(
      leading: IconBadge(
        list.icon,
        list.color,
        radius: 14,
        onPick: (icon, color) => actions.saveList(
          TaskListsCompanion(
            id: Value(list.id),
            icon: Value(icon),
            color: Value(color),
          ),
        ),
      ),
      title: list.name,
      count: count(TaskView.list(list)),
      onTap: () => open(TaskView.list(list)),
      onLongPress: () => _menu(
        context,
        ref,
        list,
        top ? foldered.action(context, ref, list) : null,
      ),
    );

    final slivers = [
      SliverToBoxAdapter(
        child: Card(
          child: LayoutBuilder(
            builder: (context, box) => Wrap(
              children: [
                for (final v in [
                  TaskView.upcoming,
                  TaskView.all,
                  TaskView.unassigned,
                  TaskView.closed,
                ])
                  SizedBox(
                    width: box.maxWidth / 2,
                    child: _Row(
                      leading: Icon(v.icon, size: 20),
                      title: v.title,
                      count: v == TaskView.closed ? null : count(v),
                      onTap: () => open(v),
                    ),
                  ),
                SizedBox(
                  width: box.maxWidth / 2,
                  child: _Row(
                    leading: const Icon(Icons.copy_all_outlined, size: 20),
                    title: 'Vorlagen',
                    count: tree.templates.length,
                    onTap: () => openTemplates(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      if (views.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SectionTitle('Ansichten')),
        if (_sorting)
          SortableSliver(
            views,
            viewRow,
            id: (v) => v.id,
            sort: (v) => v.sort,
            place: (id, sort) =>
                ViewsCompanion(id: Value(id), sort: Value(sort)),
          )
        else
          SliverToBoxAdapter(
            child: Card(child: Column(children: views.map(viewRow).toList())),
          ),
      ],
      SliverToBoxAdapter(
        child: SectionTitle(
          'Meine Listen',
          trailing: lists.isEmpty ? null : foldered.newButton(context, ref),
        ),
      ),
      if (lists.isEmpty)
        const SliverToBoxAdapter(
          child: EmptyHint(
            Icons.playlist_add,
            'Lege unten rechts deine erste Liste an.',
          ),
        )
      else if (_sorting)
        foldered.sortable(context, ref, listRow, compact: true)
      else
        SliverToBoxAdapter(
          child: Card(
            child: Column(
              children: foldered.build(
                context,
                ref,
                compact: true,
                (top) => Column(
                  key: ValueKey(top.id),
                  children: [
                    for (final (list, depth) in below[top.id]!)
                      Padding(
                        padding: EdgeInsets.only(left: depth * 20),
                        child: listRow(list, top: depth == 0),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: profileButton(context, ref),
        title: const Text('Listen'),
        actions: [
          ?scanButton(context, ref),
          IconButton(
            tooltip: 'Suchen und filtern',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SearchPage()),
            ),
          ),
          if (_sorting || lists.isNotEmpty || views.isNotEmpty)
            SortButton(_sorting, (on) => setState(() => _sorting = on)),
        ],
      ),
      // Would cover handles.
      floatingActionButton: _sorting
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: 'Neue Liste',
              onPressed: () => newList(context, ref),
              child: const Icon(Icons.playlist_add),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                sliver: SliverMainAxisGroup(slivers: slivers),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _menu(
    BuildContext context,
    WidgetRef ref,
    TaskList list,
    Widget? folder,
  ) {
    final actions = ref.read(taskActions);
    final all = flattenLists(ref.read(hereProvider).lists);
    final inside = ref.read(treeProvider).inside(list.id);
    Future<void> save(TaskListsCompanion c) async {
      final change = await actions.saveList(c.copyWith(id: Value(list.id)));
      if (context.mounted) showUndo(context, 'Liste geändert', change);
    }

    showSheet<void>(
      context,
      title: list.name,
      builder: (_) => Column(
        children: [
          SheetAction(Icons.edit_outlined, 'Umbenennen …', () async {
            final name = await askText(context, 'Name', initial: list.name);
            if (name != null && name.trim().isNotEmpty) {
              await save(TaskListsCompanion(name: Value(name.trim())));
            }
          }),
          SheetAction(
            Icons.add_task,
            'Tasks hinzufügen …',
            () => addExistingTo(context, ref, list),
            hint: 'Vorhandene Tasks oder ganze Listen',
          ),
          SheetAction(
            Icons.playlist_add,
            'Unterliste anlegen …',
            () => newList(context, ref, list),
          ),
          SheetAction(
            Icons.copy_all_outlined,
            'Vorlagen …',
            () => openTemplates(context, listId: list.id),
            hint: 'Knöpfe über dem Eingabefeld dieser Liste',
          ),
          SheetAction(
            Icons.playlist_add_check,
            'Vorgaben für neue Tasks …',
            () => openDefaults(context, ref, list),
            hint: 'Priorität, Termine, Tags, Skills, XP und mehr',
          ),
          if (ref.read(treeProvider).defaultsOf(list.id) != null)
            SheetAction(Icons.playlist_remove, 'Vorgaben entfernen', () async {
              final change = await actions.removeDefaults(list);
              if (context.mounted) {
                showUndo(context, 'Vorgaben entfernt', change);
              }
            }),
          ?folder,
          SheetAction(Icons.drive_file_move_outline, 'Verschieben …', () {
            showSheet<void>(
              context,
              title: 'Verschieben nach',
              builder: (_) => Column(
                children: [
                  SheetAction(
                    Icons.vertical_align_top,
                    'Oberste Ebene',
                    () => save(const TaskListsCompanion(parentId: Value(null))),
                  ),
                  for (final (l, _) in all)
                    if (!inside.contains(l.id))
                      SheetAction(
                        appIcons[l.icon] ?? Icons.list,
                        l.name,
                        () => save(TaskListsCompanion(parentId: Value(l.id))),
                      ),
                ],
              ),
            );
          }),
          ...moveToProfile(context, ref, list.profile, (id) async {
            final change = await actions.listToProfile(list, id);
            if (context.mounted) {
              showUndo(context, 'Liste mit ihren Tasks verschoben', change);
            }
          }),
          SheetAction(Icons.delete_outline, 'Löschen', () async {
            final change = await actions.deleteList(list);
            if (context.mounted) showUndo(context, 'Liste gelöscht', change);
          }, hint: 'Die Tasks darin bleiben erhalten'),
        ],
      ),
    );
  }
}

Future<void> newList(
  BuildContext context,
  WidgetRef ref, [
  TaskList? parent,
]) async {
  final name = await askText(
    context,
    parent == null ? 'Neue Liste' : 'Neue Unterliste',
  );
  if (name == null || name.trim().isEmpty) return;
  await ref
      .read(taskActions)
      .saveList(
        TaskListsCompanion(
          name: Value(name.trim()),
          parentId: Value(parent?.id),
          color: Value.absentIfNull(parent?.color),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.leading,
    required this.title,
    this.count,
    required this.onTap,
    this.onLongPress,
  });

  final Widget leading;
  final String title;
  final int? count;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => HoldAction(
    onLongPress,
    (menu) => ListTile(
      dense: true,
      minTileHeight: 40,
      minVerticalPadding: 0,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      horizontalTitleGap: 10,
      minLeadingWidth: 20,
      leading: leading,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      trailing: count == null ? null : Text('$count'),
      onTap: onTap,
      onLongPress: menu,
    ),
  );
}
