import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme;

import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/reminders.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import '../ui/theme.dart';
import 'geofences.dart';
import 'notifications.dart';
import 'system.dart';

final publisher = Provider(Publisher.new);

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
          payload: 'task:${a.taskId}',
          actions: {
            'done:${a.taskId}': 'Erledigt',
            'snooze:${a.id}:10': 'In 10 min',
            'snooze:${a.id}:60': 'In 1 h',
          },
        ),
    ];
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
