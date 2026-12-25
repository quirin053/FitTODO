import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme;

import '../core/dates.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/prompts.dart';
import '../data/providers.dart';
import '../data/reminders.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import '../ui/theme.dart';
import 'geofences.dart';
import 'notifications.dart';
import 'system.dart';

final publisher = Provider(Publisher.new);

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

/// Brings the present state out of the app: into notifications, alarms and the
/// home screen widget.
class Publisher {
  Publisher(this.ref);
  final Ref ref;

  bool _running = false, _again = false;
  String? _widget;

  Future<void> run() async {
    final notifications = ref.read(notificationsProvider);
    if (notifications == null) return;
    _again = true;
    if (_running) return;
    _running = true;
    try {
      while (_again) {
        _again = false;
        await notifications.init();
        final state = WidgetsBinding.instance.lifecycleState;
        await notifications.show(
          await notes(),
          late: state != AppLifecycleState.resumed,
        );
        if (isAndroid) await _updateWidget();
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
    Note reminder(Alarm a, int at, {bool again = false, bool last = true}) =>
        Note(
          again ? 'remind:${a.id}:$at' : 'remind:${a.id}',
          Channel.reminder,
          a.title,
          body: a.body.isEmpty ? null : a.body,
          at: at,
          payload: 'task:${a.taskId}',
          actions: actions[a.id]!,
          // The next one takes its place.
          expires: last ? null : a.every! * 60000,
        );
    final again = [
      for (final a in all)
        if (repeatsOf(a, now).toList() case final times)
          for (final at in times)
            (
              at: at,
              note: reminder(a, at, again: true, last: at == times.last),
            ),
    ]..sort((a, b) => a.at.compareTo(b.at));
    return [
      for (final s in ref.read(sessionsProvider).value ?? <Session>[])
        ..._session(s, now),
      for (final a in [...all.where((a) => a.at <= now), ...next.take(100)])
        // Once it rang again, the first one is gone.
        if ((a.every ?? 0) <= 0 || now - a.at < a.every! * 60000)
          reminder(a, a.at, last: (a.every ?? 0) <= 0),
      for (final r in again.take(150)) r.note,
      for (final s in ref.read(prompter).open().take(50)) ?questionNote(ref, s),
      ?await _quickInput(now),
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

  Iterable<Note> _session(Session s, int now) sync* {
    final tracking = ref.read(trackingActions);
    final title = tracking.titleOf(s);
    final counted = describeSets([
      ...s.doneSets,
      if (s.doneSets.isEmpty || tracking.hasOpenSet(s)) s.values,
    ], ref.read(measuresProvider)[s.activityId] ?? []);
    final payload = 'session:${s.id}';
    final save = {'save:${s.id}': 'Speichern'};
    final counter = tracking.counterOf(s);
    final plus = {
      if (counter != null)
        'plus:${s.id}': '+${formatNumber(counter.steps.first)} ${counter.unit}',
    };
    final reached = counter == null ? null : tracking.reachedOf(s, counter);
    final progress = reached == null
        ? null
        : (reached.done / reached.of * 100).floor().clamp(0, 100);
    final values = [
      if (counted.isNotEmpty) counted,
      if (reached != null)
        reached.done < reached.of
            ? 'noch ${counter!.format(reached.of - reached.done)}'
            : 'Ziel erreicht',
    ];
    if (!s.running) {
      final timed = tracking.isTimed(s) || s.collected > 0;
      final time = formatDuration(s.counted(now));
      final body = [if (timed) 'Pausiert bei $time', ...values].join(' · ');
      yield Note(
        'run:${s.id}',
        Channel.running,
        title,
        body: body.isEmpty ? null : body,
        payload: payload,
        chip: timed || counter == null
            ? time
            : counter.format(tracking.totalOf(s, counter)),
        progress: progress,
        actions: {if (timed) 'resume:${s.id}': 'Weiter', ...plus, ...save},
      );
      return;
    }
    final zero = s.runningSince! - s.collected;
    final end = s.mode == TimeMode.timer && s.target != null
        ? zero + (s.target! * 1000).round()
        : null;
    if (end == null || s.overflow || end > now) {
      yield Note(
        'run:${s.id}',
        Channel.running,
        title,
        body: values.isEmpty ? null : values.join(' · '),
        payload: payload,
        progress: progress,
        clock: (
          when: end ?? zero,
          down: end != null,
          // Without overflow the clock disappears when the timer ends.
          end: end != null && !s.overflow ? end : null,
        ),
        actions: {'pause:${s.id}': 'Pause', ...plus, ...save},
      );
    }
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
      final hours = ref.read(longSessionProvider);
      yield Note(
        'long:${s.id}',
        Channel.reminder,
        'Läuft $title noch?',
        body: 'Seit $hours Stunden',
        at: (end ?? zero) + hours * 3600000,
        payload: payload,
        actions: {'pause:${s.id}': 'Pause', ...save},
      );
    }
  }

  Future<void> _updateWidget() async {
    final tree = ref.read(hereProvider);
    final tasks = [
      for (final t in tree.tasks)
        if (tree.isToday(t) && (t.inToday || tree.parentOf(t) == null)) t,
    ]..sort(tree.comparator(SortMode.urgency));
    const scheme = ColorScheme.light();
    final data = jsonEncode([
      for (final t in tasks.take(50))
        {
          'id': t.id,
          'title': t.title,
          'color': urgencyColor(tree.urgencyOf(t), scheme).toARGB32(),
        },
    ]);
    if (data == _widget) return;
    _widget = data;
    await HomeWidget.saveWidgetData('today', data);
    await HomeWidget.updateWidget(
      qualifiedAndroidName: 'app.fittodo.TodayWidget',
    );
  }
}
