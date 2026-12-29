import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/quick_tasks.dart';
import '../data/recurrence.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';
import 'task_tile.dart';

/// Menu entry for what new tasks of [list] start with.
SheetAction defaultsAction(BuildContext context, WidgetRef ref, TaskList list) {
  final tree = ref.read(treeProvider);
  final above = tree.ownDefaultsOf(list.id) == null
      ? _aboveWithDefaults(tree, list)
      : null;
  return SheetAction(
    Icons.playlist_add_check,
    'Vorgaben für neue Tasks …',
    () => openDefaults(context, ref, list),
    hint: above == null
        ? 'Priorität, Termine, Tags, Skills, XP und mehr'
        : 'Bisher die von „${above.name}“, danach eigene',
  );
}

/// The list whose defaults [list] uses without any of its own.
TaskList? _aboveWithDefaults(Tree tree, TaskList list) =>
    switch (tree.defaultsOf(list.parentId)) {
      final t? => tree.listWithDefaults(t.id),
      _ => null,
    };

/// Null if [list] has none of its own.
SheetAction? removeDefaultsAction(
  BuildContext context,
  WidgetRef ref,
  TaskList list,
) {
  final tree = ref.read(treeProvider);
  if (tree.ownDefaultsOf(list.id) == null) return null;
  final above = _aboveWithDefaults(tree, list);
  return SheetAction(Icons.playlist_remove, 'Vorgaben entfernen', () async {
    final change = await ref.read(taskActions).removeDefaults(list);
    if (context.mounted) showUndo(context, 'Vorgaben entfernt', change);
  }, hint: above == null ? null : 'Dann gelten die von „${above.name}“');
}

/// What new tasks of [list] start with.
Future<void> openDefaults(
  BuildContext context,
  WidgetRef ref,
  TaskList list,
) async {
  // The sheet this was chosen in may be gone by then.
  final navigator = Navigator.of(context);
  final id = await ref.read(taskActions).defaultsOf(list);
  if (navigator.mounted) openTask(navigator.context, id);
}

/// Templates grouped by what triggers them, all of them or those of a list.
class TemplatesPage extends ConsumerWidget {
  const TemplatesPage({super.key, this.listId});

  final String? listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(hereProvider), listId = this.listId;
    final list = tree.lists.where((l) => l.id == listId).firstOrNull;
    final templates = listId == null
        ? tree.templates
        : tree.templatesIn(listId);
    final timed = [
      for (final t in templates)
        if (t.rrule != null) t,
    ];
    final manual = [
      for (final t in templates)
        if (t.rrule == null) t,
    ];
    Widget tile(Task t, [Widget? handle]) => Padding(
      key: ValueKey(t.id),
      padding: const EdgeInsets.only(bottom: 8),
      child: TaskTile(t, listId: listId, handle: handle),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(list == null ? 'Vorlagen' : 'Vorlagen: ${list.name}'),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Neue Vorlage',
        onPressed: () => newTemplate(context, ref, listId: listId),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: templates.isEmpty
              ? EmptyHint(
                  Icons.copy_all_outlined,
                  listId == null
                      ? 'Vorlagen entstehen, wenn du einen Task wiederholst '
                            'oder als Vorlage speicherst.'
                      : 'Lege unten rechts eine Vorlage für diese Liste an, '
                            'etwa einen Laden. Sie erscheint dann als Knopf '
                            'über dem Eingabefeld.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                  children: [
                    if (timed.isNotEmpty) const SectionTitle('Zeitlich'),
                    for (final t in timed) tile(t),
                    if (manual.isNotEmpty) const SectionTitle('Von Hand'),
                    ReorderableListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      onReorderItem: (from, to) {
                        final rest = [...manual]..removeAt(from);
                        double at(int i) => tree.positionOf(rest[i], listId);
                        ref
                            .read(taskActions)
                            .reorder(
                              manual[from],
                              before: to == 0 ? null : at(to - 1),
                              after: to == rest.length ? null : at(to),
                              listId: listId,
                            );
                      },
                      children: [
                        for (final (i, t) in manual.indexed)
                          tile(
                            t,
                            ReorderableDragStartListener(
                              index: i,
                              child: const Icon(Icons.drag_indicator, size: 20),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

void openTemplates(BuildContext context, {String? listId}) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => TemplatesPage(listId: listId)),
);

/// Asks for a name and opens the new template. Its tasks have no title until
/// one is given.
Future<void> newTemplate(
  BuildContext context,
  WidgetRef ref, {
  String? listId,
}) async {
  final name = await askText(
    context,
    'Neue Vorlage',
    hint:
        'Name der Vorlage, etwa ein Laden. Den Titel der Tasks legst du '
        'danach fest oder lässt ihn leer.',
  );
  if (name == null || name.trim().isEmpty) return;
  final (id, _) = await ref
      .read(taskActions)
      .add(
        TasksCompanion(
          label: Value(name.trim()),
          isTemplate: const Value(true),
        ),
        lists: {?listId},
      );
  if (context.mounted) openTask(context, id);
}

/// Creates a task from [template] right now, after asking for a title if the
/// template has none.
Future<void> trigger(BuildContext context, WidgetRef ref, Task template) async {
  if (template.title.isEmpty) {
    final text = await askText(
      context,
      template.name.isEmpty ? 'Neuer Task' : 'Neuer Task: ${template.name}',
      hint: 'Titel, auch mit Kurzsyntax',
    );
    if (text == null || text.trim().isEmpty) return;
    final added = await ref.read(quickLines).add(text, templateId: template.id);
    if (added == null || !context.mounted) return;
    showUndo(context, 'Task angelegt', added.change);
    return openTask(context, added.id!);
  }
  final (id, change) = await ref
      .read(recurrence)
      .create(ref.read(treeProvider), template, whenOf(DateTime.now()));
  if (!context.mounted) return;
  showUndo(context, 'Task angelegt', change);
  openTask(context, id);
}
