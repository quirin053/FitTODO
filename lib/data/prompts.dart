import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/dates.dart';
import '../core/repeat.dart';
import 'db.dart';
import 'providers.dart';
import 'store.dart';
import 'task_actions.dart';
import 'tracking.dart';

final promptsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.prompts)..where((p) => p.deleted.not())).watch();
});

extension Schedule on Prompt {
  List<String> get clocks => [
    for (final t in times.split(' '))
      if (RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(t)) t,
  ];
  Set<int> get days => {for (final d in weekdays.split(' ')) ?int.tryParse(d)};

  /// "Täglich 21:00", "Mo, Mi 08:00, 21:00".
  String get label => [
    days.isEmpty
        ? 'Täglich'
        : (days.toList()..sort())
              .map((d) => weekdayNames[d - 1].substring(0, 2))
              .join(', '),
    clocks.join(', '),
  ].join(' ');

  Iterable<Slot> on(String day) => [
    if (days.isEmpty || days.contains(DateTime.parse(day).weekday))
      for (final t in clocks) Slot(this, DateTime.parse('${day}T$t')),
  ];
}

/// One time a prompt asks at.
class Slot {
  Slot(this.prompt, this.at);

  final Prompt prompt;
  final DateTime at;

  /// Survives the way through a notification, see [Prompter.find].
  String get key => '${prompt.id}/${whenOf(at).replaceAll(':', '')}';

  /// Two phones that both answer give one entry.
  String get entryId => TaskActions.copyId(prompt.id, whenOf(at));
}

/// Entries that answer what was asked lately. A deleted one is an answer too.
final answeredProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db, today = ref.watch(todayProvider);
  final asked = [
    for (final p in ref.watch(promptsProvider).value ?? <Prompt>[])
      for (var i = -Prompter.past; i <= 1; i++)
        for (final s in p.on(addDays(today, i))) s.entryId,
  ];
  return (db.select(db.entries)..where((e) => e.id.isIn(asked))).watch().map(
    (all) => {for (final e in all) e.id},
  );
});

final prompter = Provider(Prompter.new);

class Prompter {
  Prompter(this.ref);
  final Ref ref;

  /// Days an open question stays, a weekly one until the next.
  static const past = 7;

  /// Waits until everything is loaded.
  Future<void> ready() async {
    await ref.read(promptsProvider.future);
    await ref.read(answeredProvider.future);
  }

  /// What should be asked, per prompt the last slot without an answer and those
  /// of the next week.
  List<Slot> open() {
    final now = DateTime.now(), today = ref.read(todayProvider);
    final answered = ref.read(answeredProvider).value ?? const {};
    final activities = {
      for (final a in ref.read(activitiesProvider).value ?? <Activity>[])
        if (!a.archived) a.id,
    };
    final result = <Slot>[];
    for (final p in ref.read(promptsProvider).value ?? <Prompt>[]) {
      if (!activities.contains(p.activityId) || measureOf(p) == null) continue;
      // Nobody was asked at a time that was only added later.
      final since = Clock.timeOf(Store.stampIn(p.meta, 'times'));
      final slots = [
        for (var i = -past; i <= 7; i++)
          for (final s in p.on(addDays(today, i)))
            if (s.at.millisecondsSinceEpoch >= since) s,
      ]..sortBy((s) => s.at);
      final last = slots.lastWhereOrNull((s) => !s.at.isAfter(now));
      result.addAll(
        [
          ?last,
          ...slots.where((s) => s.at.isAfter(now)),
        ].where((s) => !answered.contains(s.entryId)),
      );
    }
    return result..sortBy((s) => s.at);
  }

  Slot? find(String key) {
    final [id, at] = key.split('/');
    final prompt = (ref.read(promptsProvider).value ?? <Prompt>[])
        .firstWhereOrNull((p) => p.id == id);
    return prompt == null ? null : Slot(prompt, DateTime.parse(at));
  }

  Measure? measureOf(Prompt p) =>
      (ref.read(measuresProvider)[p.activityId] ?? const []).firstWhereOrNull(
        (m) => m.id == p.metricId,
      );

  /// "Stimmung?", with the activity unless both are called the same.
  String questionOf(Prompt p) {
    final activity = (ref.read(activitiesProvider).value ?? <Activity>[])
        .firstWhereOrNull((a) => a.id == p.activityId)
        ?.name;
    final metric = measureOf(p)?.name ?? '';
    return activity == null || activity == metric
        ? '$metric?'
        : '$activity: $metric?';
  }

  /// Saves the answer at the time of the question. Null if [text] is none.
  Future<String?> answer(Slot slot, String text) async {
    final p = slot.prompt, measure = measureOf(p), value = measure?.parse(text);
    if (value == null || value < 0) return null;
    await ref
        .read(trackingActions)
        .saveEntry(
          id: slot.entryId,
          activityId: p.activityId,
          at: slot.at,
          sets: [
            {p.metricId: value},
          ],
        );
    return measure!.show(value);
  }
}
