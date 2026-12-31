import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/store.dart';
import 'background.dart';
import 'system.dart';

/// Null in tests.
final notificationsProvider = Provider<Notifications?>((_) => null);

enum Channel {
  running('Laufende Sitzung', Importance.low, Priority.low),
  timer('Timer abgelaufen', Importance.max, Priority.max),
  reminder('Erinnerungen', Importance.high, Priority.high),
  question('Abfragen', Importance.high, Priority.high),
  people(
    'Geteilte Listen',
    Importance.defaultImportance,
    Priority.defaultPriority,
  ),
  quick('Schnelleingabe', Importance.low, Priority.low);

  const Channel(this.label, this.importance, this.priority);
  final String label;
  final Importance importance;
  final Priority priority;
}

/// Something the system shows now, or at the time [at].
class Note {
  const Note(
    this.key,
    this.channel,
    this.title, {
    this.body,
    this.at,
    required this.payload,
    this.actions = const {},
    this.clock,
    this.chip,
    this.progress,
    this.inputs = const {},
    this.every,
    this.expires,
    this.after,
    this.silent = false,
  });

  /// Unique among all notes.
  final String key;
  final Channel channel;
  final String title;
  final String? body;
  final int? at;

  /// What a tap opens, such as "task:id".
  final String payload;

  /// Commands for `runCommand` with their labels.
  final Map<String, String> actions;

  /// Android counts on its own, from or down to [when], until [end].
  final ({int when, bool down, int? end})? clock;

  /// Commands that take a text, with its suggestions. What was entered follows
  /// after a colon.
  final Map<String, List<String>> inputs;

  /// Minutes after which it rings again, over and over until it is cancelled.
  final int? every;

  /// Milliseconds after which it disappears.
  final int? expires;

  /// What it turns into at a time of its own, without the app.
  final Note? after;

  /// An answer to what somebody just did.
  final bool silent;

  /// A few characters for the status bar, where a [clock] does not count.
  final String? chip;

  /// Percent of what is to be reached.
  final int? progress;

  /// The same without a sound.
  Note withBody(String body) => Note(
    key,
    channel,
    title,
    body: body,
    payload: payload,
    actions: actions,
    inputs: inputs,
    silent: true,
  );

  /// Stays without a sound until something changes.
  bool get lasting => channel == Channel.running || channel == Channel.quick;

  /// Stays the same as long as nothing visible changes.
  String get signature =>
      '$at|$title|$body|${actions.keys}|$clock|$chip|$progress|$every|'
      '$inputs|${after?.signature}';

  /// Fowler–Noll–Vo. The hash of a Dart string may differ between isolates.
  int get id => idOf(key);
  static int idOf(String key) =>
      key.codeUnits.fold(
        0x811c9dc5,
        (h, c) => (h ^ c) * 0x01000193 & 0xffffffff,
      ) &
      0x7fffffff;
}

/// Makes the system show exactly what is wanted. Android rings and counts on
/// its own, even after the app was closed or the phone restarted.
class Notifications {
  Notifications(this.store);

  final Store store;
  final _plugin = FlutterLocalNotificationsPlugin();
  final _timers = <int, Timer>{};

  /// What this run of the app has shown.
  final _shown = <String, Note>{};
  Future<void>? _ready;

  /// Some browsers know no notifications.
  bool _works = false;

  Future<void> init([void Function(String payload)? onOpen]) =>
      _ready ??= _init(onOpen);

  Future<void> _init(void Function(String payload)? onOpen) async {
    String? opened;
    _works =
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_notification'),
            windows: WindowsInitializationSettings(
              appName: 'FitTODO',
              appUserModelId: 'app.fittodo',
              guid: '5b0f3c1e-7a56-4c8e-9a51-1f0f5b1c7d42',
            ),
          ),
          onDidReceiveNotificationResponse: (r) => r.actionId == null
              ? onOpen?.call(opened = r.payload ?? '')
              : onNotificationAction(r),
          onDidReceiveBackgroundNotificationResponse: onNotificationAction,
        ) ??
        false;
    if (onOpen == null) return;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final payload = launch!.notificationResponse?.payload ?? '';
      // Android brings back an app it has ended and reports the tap as well.
      if (payload != opened) onOpen(payload);
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  WebFlutterLocalNotificationsPlugin? get _web => _plugin
      .resolvePlatformSpecificImplementation<
        WebFlutterLocalNotificationsPlugin
      >();
  bool get _webAllowed =>
      _web?.permissionStatus == WebNotificationPermission.granted;

  /// Asks if needed. True if notes that could not be shown before now can.
  Future<bool> askPermission() async {
    if (kIsWeb) {
      if (!_works || _webAllowed) return false;
      final granted = await _web!.requestNotificationsPermission() ?? false;
      if (granted) _shown.clear();
      return granted;
    }
    final android = _android;
    if (android == null || (await android.areNotificationsEnabled() ?? true)) {
      return false;
    }
    final granted = await android.requestNotificationsPermission() ?? false;
    if (granted) _shown.clear();
    return granted;
  }

  /// Whether a session may show up as a Live Update. False before Android 16,
  /// null on other systems.
  Future<bool?> live() async => await _android?.canPostPromotedNotifications();

  Future<List<PendingNotificationRequest>> pending() =>
      _plugin.pendingNotificationRequests();

  /// Replaces everything shown and planned so far by [wanted]. Notes whose
  /// time has passed without this device knowing them ring at once if [late],
  /// otherwise they count as seen.
  Future<void> show(List<Note> wanted, {required bool late}) async {
    final old = (jsonDecode(await store.local('notes') ?? '{}') as Map)
        .cast<String, String>();
    final now = DateTime.now().millisecondsSinceEpoch;
    final keys = {for (final n in wanted) n.key};
    for (final key in old.keys) {
      if (keys.contains(key)) continue;
      _shown.remove(key);
      if (leaving.remove(key)) continue;
      await cancel(Note.idOf(key));
    }
    // Since Android 14 they can be swiped away.
    if (isAndroid && wanted.any((n) => n.lasting && _shown[n.key] != null)) {
      final there = {
        for (final n in await _plugin.getActiveNotifications()) n.id,
      };
      for (final n in wanted) {
        if (n.lasting && !there.contains(n.id)) _shown.remove(n.key);
      }
    }
    for (final n in wanted) {
      final before = old[n.key], at = n.at;
      if (_shown[n.key]?.signature == n.signature) continue;
      _shown[n.key] = n;
      final fresh = before == null || !before.startsWith('$at|');
      if (at == null) {
        await post(n);
        if (isAndroid && n.channel == Channel.running) await _follow(n);
      } else if (at > now || n.every != null) {
        // Planned again once per run, the system may have dropped it.
        if (before != n.signature) await cancel(n.id);
        await plan(n, at);
      }
      if (at != null && at <= now && fresh && late) await post(n);
    }
    await store.setLocal(
      'notes',
      jsonEncode({for (final n in wanted) n.key: n.signature}),
    );
  }

  Future<void> _follow(Note n) async => n.after == null
      // The tag spares the one that is shown.
      ? await _android?.cancel(id: n.id, tag: 'after')
      : await plan(n.after!, n.after!.at!);

  /// Waits until Android has the latest version of a note. Whoever changes it
  /// before that brings back the old one.
  Future<void> settled(int id) async {
    final n = _shown.values.where((n) => n.id == id).firstOrNull;
    if (n == null || await _android?.areNotificationsEnabled() != true) return;
    for (var i = 0; i < 20; i++) {
      final there = await _plugin.getActiveNotifications();
      if (there.any(
        (a) =>
            a.id == n.id &&
            a.title == n.title &&
            (a.body ?? '') == (n.body ?? ''),
      )) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Notes that are not wanted any more but disappear on their own.
  final leaving = <String>{};

  /// Shows it again although nothing changed. Android waits for that after an
  /// answer.
  void forget(String key) => _shown.remove(key);

  Future<void> cancel(int id) async {
    _timers.remove(id)?.cancel();
    await _plugin.cancel(id: id);
  }

  Future<void> post(Note n) async {
    if (n.lasting && !isAndroid) return;
    if (kIsWeb && !(_works && _webAllowed)) return;
    await _plugin.show(
      id: n.id,
      title: n.title,
      body: n.body,
      payload: n.payload,
      notificationDetails: _details(n),
    );
  }

  Future<void> plan(Note n, int at) async {
    if (!isAndroid) {
      // Windows cannot take back planned notes of an unpackaged app, browsers
      // cannot plan any.
      final now = DateTime.now().millisecondsSinceEpoch, every = n.every;
      final next = every == null || at > now
          ? at
          : at + ((now - at) ~/ (every * 60000) + 1) * every * 60000;
      _timers[n.id] = Timer(Duration(milliseconds: next - now), () {
        post(n);
        if (every != null) plan(n, at);
      });
      return;
    }
    if (n.every case final every?) {
      // Rings at [at] and then in steps from there. Times that pass while the
      // phone is off are left out.
      await withClock(
        Clock.fixed(DateTime.fromMillisecondsSinceEpoch(at)),
        () => _plugin.periodicallyShowWithDuration(
          id: n.id,
          title: n.title,
          body: n.body,
          payload: n.payload,
          repeatDurationInterval: Duration(minutes: every),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          notificationDetails: _details(n),
        ),
      );
      return;
    }
    await _plugin.zonedSchedule(
      id: n.id,
      title: n.title,
      body: n.body,
      payload: n.payload,
      scheduledDate: tz.TZDateTime.fromMillisecondsSinceEpoch(tz.UTC, at),
      androidScheduleMode: n.channel == Channel.timer
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.exactAllowWhileIdle,
      notificationDetails: _details(n),
    );
  }

  NotificationDetails _details(Note n) {
    final running = n.channel == Channel.running, clock = n.clock;
    return NotificationDetails(
      web: WebNotificationDetails(
        requireInteraction: n.channel == Channel.timer,
        actions: [
          for (final MapEntry(key: command, value: label) in n.actions.entries)
            WebNotificationAction(action: command, title: label),
        ],
      ),
      android: AndroidNotificationDetails(
        n.channel.name,
        n.channel.label,
        importance: n.channel.importance,
        priority: n.channel.priority,
        // Otherwise Android bundles them, and a tap on the bundle opens the
        // app but not the task.
        groupKey: n.key,
        styleInformation: BigTextStyleInformation(n.body ?? ''),
        ongoing: n.lasting,
        autoCancel: !n.lasting,
        // A Live Update from Android 16 on: a chip in the status bar, on top
        // of the lock screen and open in the shade.
        requestPromotedOngoing: running,
        shortCriticalText: n.chip,
        showProgress: n.progress != null,
        maxProgress: 100,
        progress: n.progress ?? 0,
        onlyAlertOnce: n.lasting,
        silent: n.silent,
        showWhen: clock != null || !n.lasting,
        usesChronometer: clock != null,
        chronometerCountDown: clock?.down ?? false,
        when: clock?.when ?? (n.every == null ? n.at : null),
        timeoutAfter: clock?.end == null
            ? n.expires
            : clock!.end! - (n.at ?? DateTime.now().millisecondsSinceEpoch),
        category: switch (n.channel) {
          Channel.running => AndroidNotificationCategory.stopwatch,
          Channel.timer => AndroidNotificationCategory.alarm,
          Channel.reminder ||
          Channel.question => AndroidNotificationCategory.reminder,
          Channel.people => AndroidNotificationCategory.social,
          Channel.quick => AndroidNotificationCategory.status,
        },
        audioAttributesUsage: n.channel == Channel.timer
            ? AudioAttributesUsage.alarm
            : AudioAttributesUsage.notification,
        actions: [
          for (final MapEntry(key: command, value: label) in n.actions.entries)
            AndroidNotificationAction(
              command,
              label,
              cancelNotification: !n.lasting,
              inputs: [
                if (n.inputs[command] case final choices?)
                  AndroidNotificationActionInput(
                    label: label,
                    choices: choices,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
