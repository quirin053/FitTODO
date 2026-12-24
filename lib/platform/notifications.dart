import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/db.dart';
import '../data/tracking.dart';

/// Shows running sessions and rings when a timer ends. Android keeps counting
/// and rings on its own, even after the app was closed.
class Notifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _shown = <int, String>{};
  Future<void> Function()? _repeat;

  Future<void> init(void Function(String sessionId) onOpen) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        windows: WindowsInitializationSettings(
          appName: 'FitTODO',
          appUserModelId: 'app.fittodo',
          guid: '5b0f3c1e-7a56-4c8e-9a51-1f0f5b1c7d42',
        ),
      ),
      onDidReceiveNotificationResponse: (r) => onOpen(r.payload ?? ''),
    );
    await _plugin.cancelAll();
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      onOpen(launch!.notificationResponse?.payload ?? '');
    }
  }

  /// Asks once needed, then shows what could not be shown before.
  Future<void> askPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null || (await android.areNotificationsEnabled() ?? true)) {
      return;
    }
    if (await android.requestNotificationsPermission() ?? false) {
      _shown.clear();
      await _repeat?.call();
    }
  }

  /// Makes the system show exactly what [sessions] need.
  Future<void> update(
    List<Session> sessions,
    String Function(Session) title,
  ) async {
    _repeat = () => update(sessions, title);
    final wanted = {
      for (final s in sessions)
        if (s.running) s.id.hashCode & 0x3fffffff: s,
    };
    for (final id in _shown.keys.toSet().difference(wanted.keys.toSet())) {
      _shown.remove(id);
      await _plugin.cancel(id: id * 2);
      await _plugin.cancel(id: id * 2 + 1);
    }
    for (final MapEntry(key: id, value: s) in wanted.entries) {
      final name = title(s);
      final state = [
        name, s.runningSince, s.collected, s.target, s.mode, s.overflow, //
      ].join('|');
      if (_shown[id] == state) continue;
      _shown[id] = state;
      await _plugin.cancel(id: id * 2 + 1);
      final zero = s.runningSince! - s.collected;
      final end = s.mode == TimeMode.timer && s.target != null
          ? zero + (s.target! * 1000).round()
          : null;
      final left = end == null
          ? 0
          : end - DateTime.now().millisecondsSinceEpoch;
      if (Platform.isAndroid && (end == null || s.overflow || left > 0)) {
        await _plugin.show(
          id: id * 2,
          title: name,
          payload: s.id,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'running',
              'Laufende Sitzung',
              importance: Importance.low,
              priority: Priority.low,
              ongoing: true,
              autoCancel: false,
              onlyAlertOnce: true,
              usesChronometer: true,
              chronometerCountDown: end != null,
              when: end ?? zero,
              category: AndroidNotificationCategory.stopwatch,
              // Without overflow the clock disappears when the timer ends.
              timeoutAfter: end != null && !s.overflow ? left : null,
            ),
          ),
        );
      }
      if (left > 0) {
        await _plugin.zonedSchedule(
          id: id * 2 + 1,
          title: 'Zeit ist um',
          body: name,
          payload: s.id,
          scheduledDate: tz.TZDateTime.fromMillisecondsSinceEpoch(tz.UTC, end!),
          androidScheduleMode: AndroidScheduleMode.alarmClock,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'timer',
              'Timer abgelaufen',
              importance: Importance.max,
              priority: Priority.max,
              category: AndroidNotificationCategory.alarm,
              audioAttributesUsage: AudioAttributesUsage.alarm,
            ),
          ),
        );
      }
    }
  }
}
