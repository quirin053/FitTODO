import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/recurrence.dart';
import '../data/task_actions.dart';
import 'common.dart';
import 'task_tile.dart';

/// Templates grouped by what triggers them.
class TemplatesPage extends ConsumerWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(treeProvider).templates;
    final groups = {
      'Zeitlich': templates.where((t) => t.rrule != null),
      'Von Hand': templates.where((t) => t.rrule == null),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Vorlagen')),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Neue Vorlage',
        onPressed: () async {
          final title = await askText(context, 'Neue Vorlage');
          if (title == null || title.trim().isEmpty) return;
          final (id, _) = await ref
              .read(taskActions)
              .add(
                TasksCompanion(
                  title: Value(title.trim()),
                  isTemplate: const Value(true),
                ),
              );
          if (context.mounted) openTask(context, id);
        },
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: templates.isEmpty
              ? const EmptyHint(
                  Icons.copy_all_outlined,
                  'Vorlagen entstehen, wenn du einen Task wiederholst oder '
                  'als Vorlage speicherst.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                  children: [
                    for (final MapEntry(key: name, value: items)
                        in groups.entries)
                      if (items.isNotEmpty) ...[
                        SectionTitle(name),
                        for (final t in items)
                          Padding(
                            key: ValueKey(t.id),
                            padding: const EdgeInsets.only(bottom: 8),
                            child: TaskTile(t),
                          ),
                      ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// Creates a task from [template] right now.
Future<void> trigger(BuildContext context, WidgetRef ref, Task template) async {
  final (id, change) = await ref
      .read(recurrence)
      .create(ref.read(treeProvider), template, whenOf(DateTime.now()));
  if (!context.mounted) return;
  showUndo(context, 'Task angelegt', change);
  openTask(context, id);
}
