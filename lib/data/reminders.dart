import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import 'db.dart';
import 'providers.dart';
import 'recurrence.dart';

/// A reminder with the time it rings at (UTC milliseconds), and the minutes
/// after which it rings again.
typedef Alarm = ({
  String id,
  String taskId,
  String title,
  String body,
  int at,
  int? every,
});

/// When [a] rings again: the last time before [now] and up to [ahead] later
/// ones. Android rings on its own only for as long as it knows them.
Iterable<int> repeatsOf(Alarm a, int now, {int ahead = 40}) sync* {
  final step = (a.every ?? 0) * 60000;
  if (step <= 0) return;
  final last = max(0, (now - a.at) ~/ step);
  for (var i = max(1, last); i <= last + ahead; i++) {
    yield a.at + i * step;
  }
}

/// Reminders of open tasks, also those that already rang. Instances of the
/// next week are included, although they do not exist yet: nothing may run on
/// the phone between midnight and an early reminder.
final alarms = Provider(
  (ref) =>
      () => _alarms(ref),
);

Future<List<Alarm>> _alarms(Ref ref) async {
  final tree = ref.read(treeProvider);
  final time = ref.read(reminderTimeProvider);

  Iterable<Alarm> of(Task t, {Task? template, String? day}) sync* {
    String? resolve(String? w) => day == null ? w : resolveWhen(w, day);
    for (final r in tree.remindersOf(t)) {
      final rings = remindAt(
        resolve(r.at ?? r.anchor?.of(t)),
        r.at == null ? r.minutes : 0,
        time,
      );
      if (rings == null) continue;
      final taskId = day == null ? t.id : Recurrence.idIn(template!, day, t);
      yield (
        id: day == null ? r.id : Recurrence.reminderIn(taskId, r),
        taskId: taskId,
        title: t.title,
        body: [
          for (final a in [Anchor.plannedStart, Anchor.due])
            if (resolve(a.of(t)) case final w?)
              '${a == Anchor.due ? 'Fällig' : 'Geplant'}: '
                  '${whenLabel(w, dayOf(rings))}',
        ].join(' · '),
        at: max(rings.millisecondsSinceEpoch, r.snoozed ?? 0),
        every: r.every,
      );
    }
  }

  final result = [
    for (final t in tree.tasks)
      if (t.status == Status.open) ...of(t),
  ];
  final end = addDays(tree.today, 7);
  for (final template in tree.templates) {
    final parts = [
      for (final t in tree.subtreeOf(template))
        if (tree.remindersOf(t).isNotEmpty) t,
    ];
    if (parts.isEmpty) continue;
    final days = (await ref.read(recurrence).ahead(template))
        .takeWhile((d) => d.compareTo(end) <= 0);
    for (final day in days) {
      for (final t in parts) {
        result.addAll(of(t, template: template, day: day));
      }
    }
  }
  return result;
}
