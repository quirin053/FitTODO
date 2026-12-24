import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';
import 'icons.dart';
import 'profiles.dart';
import 'search_page.dart';
import 'task_view.dart';
import 'templates_page.dart';

class ListsPage extends ConsumerWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(hereProvider);
    final lists = flattenLists(tree.lists);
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

    return Scaffold(
      appBar: AppBar(
        leading: profileButton(context, ref),
        title: const Text('Listen'),
        actions: [
          IconButton(
            tooltip: 'Suchen und filtern',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SearchPage()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Neue Liste',
        onPressed: () => _create(context, ref, null),
        child: const Icon(Icons.create_new_folder_outlined),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
            children: [
              Card(
                child: Column(
                  children: [
                    for (final v in [
                      TaskView.upcoming,
                      TaskView.all,
                      TaskView.unassigned,
                      TaskView.closed,
                    ])
                      ListTile(
                        leading: Icon(v.icon),
                        title: Text(v.title),
                        trailing: v == TaskView.closed
                            ? null
                            : Text('${count(v)}'),
                        onTap: () => open(v),
                      ),
                    ListTile(
                      leading: const Icon(Icons.copy_all_outlined),
                      title: const Text('Vorlagen'),
                      trailing: Text('${tree.templates.length}'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const TemplatesPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (views.isNotEmpty) const SectionTitle('Ansichten'),
              for (final v in views)
                Padding(
                  key: ValueKey(v.id),
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Dismissible(
                    key: ValueKey('swipe-${v.id}'),
                    direction: DismissDirection.endToStart,
                    background: const _DeleteHint(),
                    confirmDismiss: (_) async {
                      await saveView(
                        v,
                        const ViewsCompanion(deleted: Value(true)),
                        'Ansicht gelöscht',
                      );
                      return false;
                    },
                    child: Card(
                      child: ListTile(
                        leading: IconBadge(
                          v.icon,
                          v.color,
                          onPick: (icon, color) => saveView(
                            v,
                            ViewsCompanion(
                              icon: Value(icon),
                              color: Value(color),
                            ),
                            'Symbol geändert',
                          ),
                        ),
                        title: Text(v.name),
                        trailing: Text('${count(TaskView.saved(v))}'),
                        onTap: () => open(TaskView.saved(v)),
                        onLongPress: () => showSheet<void>(
                          context,
                          title: v.name,
                          builder: (_) => Column(
                            children: [
                              SheetAction(
                                Icons.filter_alt_outlined,
                                'Filter ändern …',
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => SearchPage(view: v),
                                  ),
                                ),
                              ),
                              SheetAction(
                                Icons.edit_outlined,
                                'Umbenennen …',
                                () async {
                                  final name = await askText(
                                    context,
                                    'Name',
                                    initial: v.name,
                                  );
                                  if (name == null || name.trim().isEmpty) {
                                    return;
                                  }
                                  await saveView(
                                    v,
                                    ViewsCompanion(name: Value(name.trim())),
                                    'Ansicht umbenannt',
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              const SectionTitle('Meine Listen'),
              if (lists.isEmpty)
                const EmptyHint(
                  Icons.create_new_folder_outlined,
                  'Lege unten rechts deine erste Liste an.',
                ),
              for (final (list, depth) in lists)
                Padding(
                  key: ValueKey(list.id),
                  padding: EdgeInsets.only(left: depth * 24, bottom: 6),
                  child: Dismissible(
                    key: ValueKey('swipe-${list.id}'),
                    direction: DismissDirection.endToStart,
                    background: const _DeleteHint(),
                    confirmDismiss: (_) async {
                      final change = await actions.deleteList(list);
                      if (context.mounted) {
                        showUndo(context, 'Liste gelöscht', change);
                      }
                      return false;
                    },
                    child: Card(
                      child: ListTile(
                        leading: IconBadge(
                          list.icon,
                          list.color,
                          onPick: (icon, color) => actions.saveList(
                            TaskListsCompanion(
                              id: Value(list.id),
                              icon: Value(icon),
                              color: Value(color),
                            ),
                          ),
                        ),
                        title: Text(list.name),
                        trailing: Text('${count(TaskView.list(list))}'),
                        onTap: () => open(TaskView.list(list)),
                        onLongPress: () => _menu(context, ref, list),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    TaskList? parent,
  ) async {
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

  void _menu(BuildContext context, WidgetRef ref, TaskList list) {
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
            Icons.create_new_folder_outlined,
            'Unterliste anlegen …',
            () => _create(context, ref, list),
          ),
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

class _DeleteHint extends StatelessWidget {
  const _DeleteHint();

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(Icons.delete_outline),
  );
}
