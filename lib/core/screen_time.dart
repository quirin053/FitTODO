import 'dart:math';

import 'dates.dart';

/// What Android reports about an activity or the screen, at UTC milliseconds.
typedef UsageEvent = ({int type, int at, String app, String screen});

// UsageEvents.Event of Android
const _resumed = 1, _paused = 2, _stopped = 23;
const _touched = 7, _screenOff = 16, _shutdown = 26, _startup = 27;

/// Stands for any app, two next to each other count once.
const allApps = '';

/// Seconds per app in front by day, [allApps] included. Nights belong to the
/// day before until [startHour]. What is still open counts until [now].
Map<String, Map<String, double>> screenTime(
  List<UsageEvent> events, {
  required int now,
  int startHour = 0,
}) {
  final result = <String, Map<String, double>>{};
  void count(String app, int from, int to) {
    while (from < to) {
      final day = todayAt(DateTime.fromMillisecondsSinceEpoch(from), startHour);
      final end = min(to, startOf(addDays(day, 1), startHour));
      final apps = result[day] ??= {};
      apps[app] = (apps[app] ?? 0) + (end - from) / 1000;
      from = end;
    }
  }

  // An app stays in front while one of its screens gives way to the next.
  final open = <String, Set<String>>{}, since = <String, int>{};
  void close(String app, int at) {
    count(app, since.remove(app)!, at);
    if (since.keys.every((a) => a == allApps) && since.containsKey(allApps)) {
      count(allApps, since.remove(allApps)!, at);
    }
  }

  void closeAll(int at) {
    for (final app in open.keys.toList()) {
      close(app, at);
    }
    open.clear();
  }

  // Of what was in front. A phone reports other things before it has started.
  var last = 0;
  for (final e in events) {
    switch (e.type) {
      // Without a shutdown before, the battery was empty. The home screen that
      // waits for the first unlock can come before the startup, or without it.
      case _startup:
      case _resumed when e.screen.endsWith('.FallbackHome'):
        closeAll(last);
      case _resumed:
        since[allApps] ??= e.at;
        since[e.app] ??= e.at;
        (open[e.app] ??= {}).add(e.screen);
      case _paused || _stopped when open[e.app]?.remove(e.screen) ?? false:
        if (open[e.app]!.isEmpty) {
          open.remove(e.app);
          close(e.app, e.at);
        }
      case _screenOff || _shutdown:
        closeAll(e.at);
    }
    if (const {
      _resumed,
      _paused,
      _stopped,
      _touched,
      _screenOff,
      _shutdown,
    }.contains(e.type)) {
      last = e.at;
    }
  }
  closeAll(now);
  return result;
}

/// When [day] begins, in UTC milliseconds.
int startOf(String day, int startHour) =>
    DateTime.parse(day).copyWith(hour: startHour).millisecondsSinceEpoch;
