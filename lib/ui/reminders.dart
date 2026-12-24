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

String reminderLabel(Reminder r, String today) => r.at == null
    ? '${r.anchor?.label}: ${beforeLabel(r.minutes)}'
    : whenLabel(r.at!, today);

Future<void> addReminder(BuildContext context, WidgetRef ref, Task task) =>
    showSheet<void>(
      context,
      title: 'Erinnern',
      builder: (sheet) {
        Future<void> add(RemindersCompanion r) async {
          Navigator.pop(sheet);
          await ref.read(storeProvider).write([
            r.copyWith(id: Value(newId()), taskId: Value(task.id)),
          ]);
          if (await ref.read(notificationsProvider)?.askPermission() ?? false) {
            await ref.read(publisher).run();
          }
        }

        final today = ref.read(todayProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
    );
