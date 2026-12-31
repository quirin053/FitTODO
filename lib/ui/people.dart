import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/store.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';

/// The first letters of a name in the color of the person.
class PersonBadge extends StatelessWidget {
  const PersonBadge(this.person, {super.key, this.radius = 16});

  final Person person;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: Color(person.color),
    foregroundColor: Colors.white,
    child: Text(
      person.name.characters.take(radius < 12 ? 1 : 2).toString(),
      semanticsLabel: '',
      style: TextStyle(fontSize: radius * 0.8),
    ),
  );
}

/// "Du, Ben".
String peopleLabel(Tree tree, Iterable<String> ids) => [
  for (final p in tree.people.values)
    if (ids.contains(p.id)) tree.roles.isMe(p.id) ? 'Du' : p.name,
].join(', ');

/// Asks for any of [people].
Future<Set<String>?> pickPeople(
  BuildContext context, {
  required String title,
  required List<Person> people,
  required Set<String> initial,
}) {
  final chosen = {...initial};
  return showSheet<Set<String>>(
    context,
    title: title,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in people)
            CheckboxListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              secondary: PersonBadge(p),
              title: Text(p.name),
              value: chosen.contains(p.id),
              onChanged: (on) =>
                  setState(() => on! ? chosen.add(p.id) : chosen.remove(p.id)),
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

/// Entries for the menu of [tasks], if all of them are shared with the same
/// people. [run] carries out a change.
List<Widget> peopleActions(
  BuildContext context,
  WidgetRef ref,
  List<Task> tasks,
  Future<void> Function(String text, Future<Change> Function() step) run,
) {
  final tree = ref.read(treeProvider), actions = ref.read(taskActions);
  if (tasks.isEmpty || tasks.any((t) => t.space != tasks.first.space)) {
    return const [];
  }
  final people = tree.peopleFor(tasks.first);
  if (people.isEmpty) return const [];
  return [
    SheetAction(Icons.person_add_alt, 'Zuweisen …', () async {
      final picked = await pickPeople(
        context,
        title: 'Zuweisen',
        people: people,
        initial: tasks.map(tree.assignedTo).reduce((a, b) => a.intersection(b)),
      );
      if (picked == null) return;
      await run('Zugewiesen', () => actions.assign(tasks, picked));
    }, hint: tasks.length > 1 ? 'Ersetzt die bisherigen' : null),
    if (tasks.length == 1 && tasks.single.status == Status.done)
      SheetAction(Icons.how_to_reg_outlined, 'Erledigt von …', () async {
        final picked = await pickPeople(
          context,
          title: 'Erledigt von',
          people: people,
          initial: tree.doersOf(tasks.single),
        );
        if (picked == null) return;
        await run('Geändert', () => actions.setDoers(tasks.single, picked));
      }),
  ];
}

/// Who a shared task is up to, who did it and who gets what it brings.
class PeopleSection extends ConsumerWidget {
  const PeopleSection(this.task, {super.key});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider), people = tree.peopleFor(task);
    if (people.isEmpty) return const SizedBox();
    final actions = ref.watch(taskActions);
    final assigned = tree.assignedTo(task), doers = tree.doersOf(task);
    final inherited = assigned.isEmpty ? tree.assigneesOf(task) : <String>{};
    final standard = tree.pays[task.space] ?? Pays.doer;

    Widget row(
      Set<String> chosen,
      Future<void> Function(Set<String>) onChanged,
    ) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final p in people)
          FilterChip(
            avatar: PersonBadge(p, radius: 12),
            label: Text(p.name),
            showCheckmark: false,
            selected: chosen.contains(p.id),
            onSelected: (on) =>
                onChanged(on ? {...chosen, p.id} : ({...chosen}..remove(p.id))),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Zuständig'),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                row(assigned, (ids) => actions.assign([task], ids)),
                if (inherited.isNotEmpty)
                  Text(
                    'Vom übergeordneten Task: ${peopleLabel(tree, inherited)}',
                  ),
                if (task.status == Status.done) ...[
                  const Text('Erledigt von'),
                  row(doers, (ids) => actions.setDoers(task, ids)),
                ],
                Row(
                  spacing: 8,
                  children: [
                    const Text('Belohnung für'),
                    Expanded(
                      child: DropdownButton<Pays?>(
                        isExpanded: true,
                        itemHeight: null, // large text needs two lines
                        underline: const SizedBox(),
                        value: task.pays,
                        items: [
                          DropdownMenuItem(
                            child: Text('Wie eingestellt: ${standard.label}'),
                          ),
                          for (final p in Pays.values)
                            DropdownMenuItem(value: p, child: Text(p.label)),
                        ],
                        onChanged: (p) => actions.update(
                          task,
                          TasksCompanion(pays: Value(p)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
