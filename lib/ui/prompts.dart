import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/repeat.dart';
import '../data/db.dart';
import '../data/prompts.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../platform/notifications.dart';
import '../platform/publisher.dart';
import 'common.dart';

/// Section of the activity page. Tap to change, swipe to delete.
class PromptSection extends ConsumerWidget {
  const PromptSection(this.activityId, this.measures, {super.key});

  final String activityId;
  final List<Measure> measures;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prompts = [
      for (final p in ref.watch(promptsProvider).value ?? <Prompt>[])
        if (p.activityId == activityId) p,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Abfragen',
          trailing: TextButton.icon(
            onPressed: measures.isEmpty ? null : () => _edit(context, ref),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Abfrage'),
          ),
        ),
        for (final p in prompts)
          if (measures.where((m) => m.id == p.metricId).firstOrNull
              case final m?)
            Dismissible(
              key: ValueKey(p.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete_outline),
              ),
              confirmDismiss: (_) async {
                final change = await ref.read(storeProvider).write([
                  PromptsCompanion(id: Value(p.id), deleted: const Value(true)),
                ]);
                if (context.mounted) {
                  showUndo(context, 'Abfrage gelöscht', change);
                }
                return false;
              },
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.contact_support_outlined),
                  title: Text(m.name),
                  subtitle: Text(p.label),
                  onTap: () => _edit(context, ref, p),
                ),
              ),
            ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, [Prompt? old]) {
    var metric =
        old?.metricId ??
        // Whatever is no amount is hardly tracked otherwise.
        (measures.where((m) => m.answers != null).firstOrNull ?? measures.first)
            .id;
    final times = {
      ...old?.clocks ?? ['21:00'],
    };
    final days = {...?old?.days};
    return showSheet<void>(
      context,
      title: old == null ? 'Neue Abfrage' : 'Abfrage ändern',
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const Text(
              'Eine Benachrichtigung fragt nach dem Wert. Deine Antwort darin '
              'wird ein Eintrag.',
            ),
            if (measures.length > 1)
              Wrap(
                spacing: 8,
                children: [
                  for (final m in measures)
                    ChoiceChip(
                      label: Text(m.name),
                      selected: m.id == metric,
                      onSelected: (_) => setState(() => metric = m.id),
                    ),
                ],
              ),
            Wrap(
              spacing: 8,
              children: [
                for (final t in times.toList()..sort())
                  InputChip(
                    label: Text(t),
                    onDeleted: times.length < 2
                        ? null
                        : () => setState(() => times.remove(t)),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Uhrzeit'),
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 8, minute: 0),
                    );
                    if (t == null) return;
                    String two(int n) => n.toString().padLeft(2, '0');
                    setState(
                      () => times.add('${two(t.hour)}:${two(t.minute)}'),
                    );
                  },
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final (i, name) in weekdayNames.indexed)
                  FilterChip(
                    label: Text(name.substring(0, 2)),
                    selected: days.isEmpty || days.contains(i + 1),
                    onSelected: (on) => setState(() {
                      if (days.isEmpty) days.addAll([1, 2, 3, 4, 5, 6, 7]);
                      on ? days.add(i + 1) : days.remove(i + 1);
                      if (days.length == 7) days.clear();
                    }),
                  ),
              ],
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(sheet);
                final clocks = (times.toList()..sort()).join(' ');
                await ref.read(storeProvider).write([
                  PromptsCompanion(
                    id: Value(old?.id ?? newId()),
                    activityId: Value(activityId),
                    metricId: Value(metric),
                    // Only a new time starts over.
                    times: old?.times == clocks
                        ? const Value.absent()
                        : Value(clocks),
                    weekdays: Value((days.toList()..sort()).join(' ')),
                  ),
                ]);
                final notifications = ref.read(notificationsProvider);
                if (await notifications?.askPermission() ?? false) {
                  await ref.read(publisher).run();
                }
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }
}
