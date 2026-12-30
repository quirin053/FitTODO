import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/devices.dart';
import '../data/ledger.dart';
import '../data/places.dart';
import '../data/prompts.dart';
import '../data/providers.dart';
import '../data/reminders.dart';
import '../data/routines.dart';
import '../data/tracking.dart';
import 'coach.dart';
import 'geofences.dart';
import 'notifications.dart';
import 'system.dart';
import 'widgets.dart';

final publisher = Provider(Publisher.new);

/// Waits for everything that is read from here. While the app starts, all of
/// it would seem to be gone.
final loaded = Provider(
  (ref) =>
      () => Future.wait([
        ref.read(rowsProvider.future),
        ref.read(sessionsProvider.future),
        ref.read(activitiesProvider.future),
        ref.read(metricsProvider.future),
        ref.read(activityMetricsProvider.future),
        ref.read(routinesProvider.future),
        ref.read(settingsProvider.future),
        ref.read(chosenProfileProvider.future),
        ref.read(foldersProvider.future),
        ref.read(shopRowsProvider.future),
        ref.read(placesProvider.future),
        ref.read(placeTriggersProvider.future),
        ref.read(devicesProvider.future),
        ref.read(prompter).ready(),
      ]),
);

/// Asks for a value. Few answers become buttons, others are written.
Note? questionNote(Ref ref, Slot slot) {
  final ask = ref.read(prompter), measure = ask.measureOf(slot.prompt);
  if (measure == null) return null;
  final command = 'answer:${slot.key}';
  final labels = measure.answers?.labels ?? const [];
  final buttons = labels.isNotEmpty && labels.length <= 3;
  return Note(
    'ask:${slot.key}',
    Channel.question,
    ask.questionOf(slot.prompt),
    body: buttons
        ? null
        : labels.isEmpty
        ? (measure.unit.isEmpty ? null : 'In ${measure.unit}')
        : labels.join('  '),
    at: slot.at.millisecondsSinceEpoch,
    payload: 'ask:${slot.key}',
    actions: {
      if (buttons)
        for (final l in labels) '$command:$l': l
      else
        command: 'Antworten',
    },
    inputs: {if (!buttons) command: labels},
  );
}

/// Brings the present state out of the app: into notifications, alarms, widgets
/// and shortcuts.
class Publisher {
  Publisher(this.ref);
  final Ref ref;

  bool _running = false, _again = false;

  Future<void> run() async {
    final notifications = ref.read(notificationsProvider);
    if (notifications == null) return;
    _again = true;
    if (_running) return;
    _running = true;
    try {
      while (_again) {
        _again = false;
        await ref.read(loaded)();
        await notifications.init();
        final state = WidgetsBinding.instance.lifecycleState;
        await notifications.show(
          await notes(),
          late: state != AppLifecycleState.resumed,
        );
        await ref.read(coach).run();
        if (isAndroid) await ref.read(homeWidgets).run();
        await ref.read(geofences).run();
      }
    } finally {
      _running = false;
    }
  }

  Future<List<Note>> notes() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final all = await ref.read(alarms)();
    // Android allows 500 alarms per app.
    final next = all.where((a) => a.at > now).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final actions = <String, Map<String, String>>{
      for (final a in all)
        a.id: {
          'done:${a.taskId}': 'Erledigt',
          for (final m in ref.read(snoozeProvider).take(2))
            'snooze:${a.id}:$m': 'In ${spanLabel(m)}',
        },
    };
    return [
      for (final s in ref.read(sessionsProvider).value ?? <Session>[])
        ..._session(s, now),
      for (final a in [...all.where((a) => a.at <= now), ...next.take(100)])
        Note(
          'remind:${a.id}',
          Channel.reminder,
          a.title,
          body: a.body.isEmpty ? null : a.body,
          at: a.at,
          every: (a.every ?? 0) > 0 ? a.every : null,
          payload: 'task:${a.taskId}',
          actions: actions[a.id]!,
        ),
      for (final s in ref.read(prompter).open().take(50)) ?questionNote(ref, s),
      ?await _quickInput(now),
      for (final t in ref.read(troublesProvider))
        Note(
          'device:${t.device.id}',
          Channel.reminder,
          t.title,
          body: t.hint,
          at: t.at,
          payload: 'devices',
        ),
    ];
  }

  Future<Note?> _quickInput(int now) async {
    final store = ref.read(storeProvider);
    if (await store.local('quickInput') == null) return null;
    final [at, ...last] = (await store.local('quickInput.last') ?? '0').split(
      ' ',
    );
    final label = last.join(' ');
    return Note(
      'quick',
      Channel.quick,
      'Neuer Task oder Eintrag',
      body: label.isNotEmpty && now - int.parse(at) < 10 * 60000
          ? 'Gespeichert: $label'
          : 'Milch @morgen  ·  Laufen 5km gestern',
      payload: 'add',
      actions: {'add': 'Eingeben'},
      inputs: {'add': []},
    );
  }

  /// Only the present phase. Coach.kt moves it on.
  Iterable<Note> _routine(Session s, int now) sync* {
    final here = s.positionAt(now), over = here.index >= s.phases.length;
    final name = ref.read(routineActions).nameOf(s.routineId!);
    final save = {'save:${s.id}': 'Speichern'};
    final payload = 'session:${s.id}';
    final stage = over
        ? null
        : ref
              .read(coach)
              .stageOf(s, here.index, now - (here.since * 1000).round());
    if (stage == null || !s.running) {
      yield Note(
        'run:${s.id}',
        Channel.running,
        stage?.title ?? name,
        body: stage == null ? 'Fertig' : 'Pausiert · ${stage.text}',
        payload: payload,
        actions: {if (stage != null) 'resume:${s.id}': 'Fortsetzen', ...save},
      );
      return;
    }
    yield Note(
      'run:${s.id}',
      Channel.running,
      stage.title,
      body: stage.text,
      payload: payload,
      clock: (when: stage.when, down: stage.down, end: null),
      actions: {'pause:${s.id}': 'Pause', 'next:${s.id}': 'Weiter'},
    );
    if (!stage.down) {
      yield _forgotten(s, name, stage.when);
    }
  }

  Note _forgotten(Session s, String title, int since) {
    final hours = ref.read(longSessionProvider);
    return Note(
      'long:${s.id}',
      Channel.reminder,
      'Läuft $title noch?',
      body: 'Seit $hours Stunden',
      at: since + hours * 3600000,
      payload: 'session:${s.id}',
      actions: {'pause:${s.id}': 'Pause', 'save:${s.id}': 'Speichern'},
    );
  }

  Iterable<Note> _session(Session s, int now) sync* {
    if (s.routineId != null) {
      yield* _routine(s, now);
      return;
    }
    final tracking = ref.read(trackingActions);
    final title = tracking.titleOf(s);
    final counted = describeSets([
      ...s.doneSets,
      if (s.doneSets.isEmpty || tracking.hasOpenSet(s)) s.values,
    ], ref.read(measuresProvider)[s.activityId] ?? []);
    final payload = 'session:${s.id}';
    final save = {
      'save:${s.id}': s.rewardId != null && s.activityId == null
          ? 'Beenden'
          : 'Speichern',
    };
    final counter = tracking.counterOf(s);
    final plus = {
      if (counter != null)
        'plus:${s.id}': '+${formatNumber(counter.steps.first)} ${counter.unit}',
    };
    final reached = counter == null ? null : tracking.reachedOf(s, counter);
    final progress = reached == null
        ? null
        : (reached.done / reached.of * 100).floor().clamp(0, 100);
    final resting = s.resting(now);
    final next = {
      if (usesSets(
            tracking.activityOf(s),
            ref.read(measuresProvider)[s.activityId] ?? const [],
          ) &&
          tracking.hasOpenSet(s))
        'set:${s.id}': 'Satz fertig',
    };
    if (resting) {
      yield Note(
        'rest:${s.id}',
        Channel.timer,
        'Pause vorbei',
        body: '$title · Satz ${s.doneSets.length + 1}',
        at: s.restUntil,
        payload: payload,
      );
    }
    final timed = tracking.isTimed(s) || s.collected > 0;
    final time = formatDuration(s.counted(now));
    final zero = s.running ? s.runningSince! - s.collected : null;
    final end = zero != null && s.mode == TimeMode.timer && s.target != null
        ? zero + (s.target! * 1000).round()
        : null;

    /// Null once a timer without overflow has ended.
    Note? state({required bool resting, int? at}) {
      if (end != null && !s.overflow && end <= (at ?? now)) return null;
      final body = [
        if (timed && zero == null) 'Pausiert bei $time',
        if (resting) 'Satzpause',
        if (counted.isNotEmpty) counted,
        if (reached != null)
          reached.done < reached.of
              ? 'noch ${counter!.format(reached.of - reached.done)}'
              : 'Ziel erreicht',
      ].join(' · ');
      // Android goes on with that by itself, the app may be closed by then.
      final after = resting ? state(resting: false, at: s.restUntil) : null;
      return Note(
        'run:${s.id}',
        Channel.running,
        title,
        body: body.isEmpty ? null : body,
        at: at,
        after: after,
        payload: payload,
        chip: resting || zero != null
            ? null
            : timed || counter == null
            ? time
            : counter.format(tracking.totalOf(s, counter)),
        clock: resting
            ? (
                when: s.restUntil!,
                down: true,
                end: after == null ? s.restUntil : null,
              )
            : zero == null
            ? null
            : (
                when: end ?? zero,
                down: end != null,
                // Without overflow the clock disappears when the timer ends.
                end: s.overflow ? null : end,
              ),
        progress: progress,
        // Android shows three of them.
        actions: Map.fromEntries(
          {
            if (zero != null)
              'pause:${s.id}': 'Pause'
            else if (timed)
              'resume:${s.id}': 'Weiter',
            ...plus,
            ...next,
            ...save,
          }.entries.take(3),
        ),
      );
    }

    if (state(resting: resting) case final note?) yield note;
    if (zero == null) return;
    if (end != null) {
      yield Note(
        'end:${s.id}',
        Channel.timer,
        'Zeit ist um',
        body: title,
        at: end,
        payload: payload,
        actions: save,
      );
    }
    if (end == null || s.overflow) {
      yield _forgotten(s, title, end ?? zero);
    }
  }
}
