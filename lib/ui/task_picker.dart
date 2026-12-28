import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';

/// Existing tasks become subtasks of [parent].
Future<void> addExistingParts(
  BuildContext context,
  WidgetRef ref,
  Task parent,
) async {
  final tree = ref.read(hereProvider), actions = ref.read(taskActions);
  final picked = await _pickTasks(
    context,
    title: 'Subtasks von „${parent.name}“',
    tasks: [
      for (final t in tree.tasks)
        if (t.status == Status.open &&
            !tree.parentsOf(t).any((p) => p.id == parent.id) &&
            actions.canMove(t, parent))
          t,
    ],
    buttons: {'Hinzufügen': true},
  );
  if (picked == null) return;
  final change = await actions.addParts(parent, picked.tasks);
  if (context.mounted) {
    showUndo(context, 'Als Subtasks ergänzt: ${picked.tasks.length}', change);
  }
}

/// Puts existing tasks into [list], and out of their other lists if wanted.
Future<void> addExistingTo(
  BuildContext context,
  WidgetRef ref,
  TaskList list,
) async {
  final tree = ref.read(hereProvider);
  final picked = await _pickTasks(
    context,
    title: 'Zu „${list.name}“ hinzufügen',
    tasks: [
      for (final t in tree.tasks)
        if (t.status == Status.open && !tree.listsOf(t).contains(list.id)) t,
    ],
    buttons: {'Verschieben': true, 'Zusätzlich': false},
  );
  if (picked == null) return;
  final change = await ref
      .read(taskActions)
      .addToList(list.id, picked.tasks, move: picked.choice);
  if (context.mounted) {
    showUndo(
      context,
      '${picked.choice ? 'Verschoben' : 'Hinzugefügt'}: '
      '${picked.tasks.length}',
      change,
    );
  }
}

typedef _Picked = ({List<Task> tasks, bool choice});

/// Lets the user choose from [tasks], each of the [buttons] ends that.
Future<_Picked?> _pickTasks(
  BuildContext context, {
  required String title,
  required List<Task> tasks,
  required Map<String, bool> buttons,
}) => Navigator.push(
  context,
  MaterialPageRoute<_Picked>(
    builder: (_) => _TaskPicker(title, tasks, buttons),
  ),
);

class _TaskPicker extends ConsumerStatefulWidget {
  const _TaskPicker(this.title, this.tasks, this.buttons);

  final String title;
  final List<Task> tasks;
  final Map<String, bool> buttons;

  @override
  ConsumerState<_TaskPicker> createState() => _TaskPickerState();
}

class _TaskPickerState extends ConsumerState<_TaskPicker> {
  final _chosen = <String>{};
  var _filter = '';

  @override
  Widget build(BuildContext context) {
    final tree = ref.watch(hereProvider);
    final found = [
      for (final t in widget.tasks)
        if (t.name.toLowerCase().contains(_filter)) t,
    ];
    final groups = [
      for (final (list, depth) in flattenLists(tree.lists))
        (
          list: list,
          depth: depth,
          tasks: [
            for (final t in found)
              if (tree.listsOf(t).contains(list.id)) t,
          ]..sort(tree.comparator(SortMode.manual, list.id)),
        ),
      (
        list: null,
        depth: 0,
        tasks: [
          for (final t in found)
            if (tree.listsOf(t).isEmpty) t,
        ]..sort(tree.comparator(SortMode.manual, null)),
      ),
    ];
    void choose(Iterable<Task> tasks, bool on) => setState(() {
      final ids = tasks.map((t) => t.id);
      on ? _chosen.addAll(ids) : _chosen.removeAll(ids.toList());
    });

    /// Subtasks without a list of their own come along with their parent.
    List<Task> whole(TaskList? list, List<Task> tasks) => [
      for (final t in tasks)
        if (list == null
            ? tree.parentOf(t) == null
            : tree.entriesOf(t).isNotEmpty)
          t,
    ];

    final rows = <Widget Function()>[
      for (final (:list, :depth, :tasks) in groups)
        if (tasks.isNotEmpty) ...[
          () {
            final all = whole(list, tasks);
            final count = all.where((t) => _chosen.contains(t.id)).length;
            return CheckboxListTile(
              key: ValueKey('group-${list?.id}'),
              contentPadding: EdgeInsets.only(left: 16 + depth * 20, right: 16),
              secondary: Icon(
                Icons.circle,
                size: 14,
                color: list == null ? null : Color(list.color),
              ),
              title: Text(
                list?.name ?? 'Ohne Liste',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              tristate: true,
              value: count == 0
                  ? false
                  : count == all.length
                  ? true
                  : null,
              onChanged: all.isEmpty
                  ? null
                  : (_) => choose(all, count < all.length),
            );
          },
          for (final t in tasks)
            () => CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.only(left: 40 + depth * 20, right: 16),
              title: Text(t.name),
              subtitle: tree.parentOf(t) == null
                  ? null
                  : Text(tree.parentsOf(t).map((p) => p.name).join(', ')),
              value: _chosen.contains(t.id),
              onChanged: (on) => choose([t], on!),
            ),
        ],
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Suchen',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _filter = v.toLowerCase()),
                ),
              ),
              Expanded(
                child: rows.isEmpty
                    ? const EmptyHint(
                        Icons.search_off,
                        'Hier gibt es nichts zum Auswählen.',
                      )
                    : ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (_, i) => rows[i](),
                      ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text('${_chosen.length} ausgewählt'),
                      for (final MapEntry(:key, :value)
                          in widget.buttons.entries)
                        FilledButton.tonal(
                          onPressed: _chosen.isEmpty
                              ? null
                              : () => Navigator.pop(context, (
                                  tasks:
                                      [
                                        for (final t in widget.tasks)
                                          if (_chosen.contains(t.id)) t,
                                      ]..sort(
                                        tree.comparator(SortMode.manual, null),
                                      ),
                                  choice: value,
                                )),
                          child: Text(key),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
