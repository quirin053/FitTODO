import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/units.dart';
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
        ? tree.standardIn(list.profile) == null
              ? 'Priorität, Termine, Tags, Skills, XP und mehr'
              : 'Bisher der Standard Task, danach eigene'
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
  return SheetAction(
    Icons.playlist_remove,
    'Vorgaben entfernen',
    () async {
      final change = await ref.read(taskActions).removeDefaults(list);
      if (context.mounted) showUndo(context, 'Vorgaben entfernt', change);
    },
    hint: above != null
        ? 'Dann gelten die von „${above.name}“'
        : tree.standardIn(list.profile) != null
        ? 'Dann gilt der Standard Task'
        : null,
  );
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

/// Opens what every new task of the present profile starts with. A long press
/// goes back to how it was before there was one.
class StandardTaskTile extends ConsumerWidget {
  const StandardTaskTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider), profile = ref.watch(profileProvider);
    final own = tree.ownStandardOf(profile);
    final name = tree.profiles.where((p) => p.id == profile).firstOrNull?.name;
    final main = tree.profiles
        .where((p) => p.id == mainProfile)
        .firstOrNull
        ?.name;
    final actions = ref.read(taskActions);
    return HoldAction(
      own == null
          ? null
          : () => showSheet<void>(
              context,
              title: 'Standard Task',
              builder: (_) =>
                  SheetAction(Icons.restart_alt, 'Zurücksetzen', () async {
                    final change = await actions.removeStandard(profile);
                    if (context.mounted) {
                      showUndo(context, 'Standard Task zurückgesetzt', change);
                    }
                  }),
            ),
      (menu) => ListTile(
        leading: const Icon(Icons.playlist_add_check),
        title: const Text('Standard Task'),
        subtitle: Text(
          own == null && tree.standardIn(profile) != null
              ? 'Bisher der von „$main“, danach ein eigener'
              : tree.profiles.length > 1
              ? 'Womit neue Tasks in „$name“ beginnen'
              : 'Womit neue Tasks beginnen',
        ),
        trailing: Text(
          '${formatNumber(ref.watch(defaultXpProvider(profile)))} XP',
        ),
        onTap: () async {
          final id = await actions.standardOf(profile);
          if (context.mounted) openTask(context, id);
        },
        onLongPress: menu,
      ),
    );
  }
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
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: TaskTile(t, listId: listId, handle: handle),
    );
    Widget title(String text) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SectionTitle(text),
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
              ? listId == null
                    ? const Column(
                        children: [
                          _StandardCard(),
                          Expanded(
                            child: EmptyHint(
                              Icons.copy_all_outlined,
                              'Vorlagen entstehen, wenn du einen Task '
                              'wiederholst oder als Vorlage speicherst.',
                            ),
                          ),
                        ],
                      )
                    : const EmptyHint(
                        Icons.copy_all_outlined,
                        'Lege unten rechts eine Vorlage für diese Liste an, '
                        'etwa einen Laden. Sie erscheint dann als Knopf '
                        'über dem Eingabefeld.',
                      )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    if (listId == null) const _StandardCard(),
                    if (timed.isNotEmpty) title('Zeitlich'),
                    for (final t in timed) tile(t),
                    if (manual.isNotEmpty) title('Von Hand'),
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

class _StandardCard extends StatelessWidget {
  const _StandardCard();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(12, 4, 12, 0),
    child: Card(child: StandardTaskTile()),
  );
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
      .addTemplate(TasksCompanion(label: Value(name.trim())), lists: {?listId});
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
