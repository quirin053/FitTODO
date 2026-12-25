import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../platform/notifications.dart';
import '../platform/publisher.dart';
import 'common.dart';
import 'when_picker.dart';

String reminderLabel(Reminder r, String today) => [
  r.at == null
      ? '${r.anchor?.label}: ${beforeLabel(r.minutes)}'
      : whenLabel(r.at!, today),
  if ((r.every ?? 0) > 0) 'alle ${spanLabel(r.every!)}',
].join(', ');

/// How often a reminder comes back while the task is open.
class _Again extends StatelessWidget {
  const _Again(this.every, this.onChanged);

  final int? every;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Wieder klingeln, bis erledigt'),
      Wrap(
        spacing: 8,
        children: [
          for (final m in {null, 5, 10, 30, 60, ?every})
            ChoiceChip(
              label: Text(m == null ? 'Nie' : 'Alle ${spanLabel(m)}'),
              selected: m == every,
              onSelected: (_) => onChanged(m),
            ),
          ActionChip(
            label: const Text('Eigener Abstand …'),
            onPressed: () async {
              final text = await askText(
                context,
                'Alle wie viele Minuten?',
                keyboard: TextInputType.number,
              );
              final minutes = int.tryParse(text ?? '');
              if (minutes != null && minutes > 0) onChanged(minutes);
            },
          ),
        ],
      ),
    ],
  );
}

/// Changes how often [r] comes back.
Future<void> editReminder(BuildContext context, WidgetRef ref, Reminder r) =>
    showSheet<void>(
      context,
      title: reminderLabel(r, ref.read(todayProvider)),
      builder: (sheet) => _Again((r.every ?? 0) > 0 ? r.every : null, (every) {
        Navigator.pop(sheet);
        ref.read(storeProvider).write([
          RemindersCompanion(id: Value(r.id), every: Value(every)),
        ]);
      }),
    );

Future<void> addReminder(BuildContext context, WidgetRef ref, Task task) {
  int? every;
  return showSheet<void>(
    context,
    title: 'Erinnern',
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) {
        Future<void> add(RemindersCompanion r) async {
          Navigator.pop(sheet);
          await ref.read(storeProvider).write([
            r.copyWith(
              id: Value(newId()),
              taskId: Value(task.id),
              every: Value(every),
            ),
          ]);
          if (await ref.read(notificationsProvider)?.askPermission() ?? false) {
            await ref.read(publisher).run();
          }
        }

        final today = ref.read(todayProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Again(every, (v) => setState(() => every = v)),
            const SizedBox(height: 12),
            for (final a in Anchor.values)
              if (a.of(task) case final date?) ...[
                Text('${a.label}: ${whenLabel(date, today)}'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final minutes in [0, 10, 60, 1440])
                      ActionChip(
                        label: Text(beforeLabel(minutes)),
                        onPressed: () => add(
                          RemindersCompanion(
                            anchor: Value(a),
                            minutes: Value(minutes),
                          ),
                        ),
                      ),
                    ActionChip(
                      label: const Text('Eigener Abstand …'),
                      onPressed: () async {
                        final text = await askText(
                          context,
                          'Minuten vorher',
                          keyboard: TextInputType.number,
                        );
                        final minutes = int.tryParse(text ?? '');
                        if (minutes == null || minutes < 0) return;
                        await add(
                          RemindersCompanion(
                            anchor: Value(a),
                            minutes: Value(minutes),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ActionChip(
              avatar: const Icon(Icons.schedule, size: 18),
              label: const Text('Eigener Zeitpunkt …'),
              onPressed: () async {
                final picked = await pickWhen(
                  context,
                  title: 'Erinnern am',
                  today: today,
                  relative: task.isTemplate,
                );
                if (picked?.when case final date?) {
                  await add(RemindersCompanion(at: Value(date)));
                }
              },
            ),
          ],
        );
      },
    ),
  );
}
