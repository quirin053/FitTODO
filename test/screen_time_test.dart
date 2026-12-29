import 'package:fittodo/core/dates.dart';
import 'package:fittodo/core/period.dart';
import 'package:fittodo/core/readings.dart';
import 'package:fittodo/core/screen_time.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/goals.dart';
import 'package:fittodo/data/importer.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/platform/connectors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  int at(String time, {int day = 4}) {
    final [h, m] = time.split(':').map(int.parse).toList();
    return DateTime(2027, 1, day, h, m).millisecondsSinceEpoch;
  }

  UsageEvent e(int type, int at, [String app = 'chat', String screen = 'a']) =>
      (type: type, at: at, app: app, screen: screen);

  test('an app counts from its first to its last screen', () {
    final used = screenTime([
      e(1, at('10:00')),
      e(2, at('10:05')), // the next screen opens before this one stops
      e(1, at('10:05'), 'chat', 'b'),
      e(23, at('10:05')),
      e(2, at('10:20'), 'chat', 'b'),
      e(1, at('10:20'), 'maps'),
      e(2, at('10:30'), 'maps'),
    ], now: at('12:00'));
    expect(used, {
      '2027-01-04': {'chat': 1200, 'maps': 600, allApps: 1800},
    });
  });

  test('two apps next to each other are one screen', () {
    final used = screenTime([
      e(1, at('10:00')),
      e(1, at('10:10'), 'maps'),
      e(2, at('10:20')),
      e(2, at('10:30'), 'maps'),
    ], now: at('12:00'));
    expect(used.values.single, {'chat': 1200, 'maps': 1200, allApps: 1800});
  });

  test('the screen, an empty battery and the present end it', () {
    expect(
      screenTime([
        e(1, at('10:00')),
        e(16, at('10:10'), '', ''),
        e(2, at('10:11')),
        e(1, at('11:00')),
        e(7, at('11:05')),
        e(27, at('13:00'), '', ''),
        e(1, at('14:00')),
      ], now: at('14:02')).values.single['chat'],
      (10 + 5 + 2) * 60,
    );
  });

  test('hours without power do not count', () {
    expect(
      screenTime([
        e(1, at('02:30')),
        e(7, at('02:39')),
        e(15, at('16:27'), '', ''),
        e(5, at('16:27'), '', ''),
        e(1, at('16:28'), 'com.android.settings', 'x.FallbackHome'),
        e(27, at('16:29'), '', ''),
        e(2, at('16:29'), 'com.android.settings', 'x.FallbackHome'),
        e(1, at('16:30')),
      ], now: at('16:31')).values.single,
      {'chat': 600, allApps: 600},
    );
  });

  test('nights belong to the day before', () {
    final events = [e(1, at('23:50')), e(2, at('04:10', day: 5))];
    final now = at('12:00', day: 5);
    expect(screenTime(events, now: now).map((d, a) => MapEntry(d, a['chat'])), {
      '2027-01-04': 600,
      '2027-01-05': 15000,
    });
    expect(
      screenTime(
        events,
        now: now,
        startHour: 4,
      ).map((d, a) => MapEntry(d, a['chat'])),
      {'2027-01-04': 15000, '2027-01-05': 600},
    );
  });

  test('days that are over stay as they were read', () async {
    final h = await Harness.create();
    final today = dayOf(DateTime.now());
    int on(int ago, int hour) =>
        startOf(addDays(today, -ago), 0) + hour * 3600000;
    var events = [
      for (final ago in [4, 3, 2]) ...[
        e(1, on(ago, 10), 'com.chat'),
        e(2, on(ago, 11), 'com.chat'),
      ],
      e(1, on(2, 12), 'com.big.launcher'),
      e(2, on(2, 13), 'com.big.launcher'),
    ];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('usage_stats'),
      (call) async => switch (call.method) {
        'isUsagePermission' => true,
        'getAppInfo' => {'packageName': 'com.chat', 'appName': 'Chat'},
        'queryEvents' => [
          for (final e in events)
            if (e.at >= ((call.arguments as Map)['start'] as int))
              {
                'eventType': '${e.type}',
                'timeStamp': '${e.at}',
                'packageName': e.app,
                'className': e.screen,
              },
        ],
        _ => null,
      },
    );
    final screen = ScreenTime(h.store);
    Future<Map<String, double>> read() async => {
      for (final r in await screen.read(addDays(today, -30), today))
        if (r.kind != Reading.dayKind) r.day!: r.values[Stat.time]!,
    };
    // Of the first day something may be missing.
    final whole = {addDays(today, -3): 3600.0, addDays(today, -2): 3600.0};
    expect(await read(), whole);
    // Android forgets.
    events = [];
    expect(await read(), whole);
    final all = await screen.read(addDays(today, -2), today);
    expect(all.map((r) => (r.kind, r.note)), contains(('com-chat', 'Chat')));
    expect(all.map((r) => r.kind), isNot(contains('com-big-launcher')));
    expect(
      all.singleWhere((r) => r.kind == Reading.dayKind).values[Stat.screen],
      3600,
      reason: 'not the home screen',
    );
  });

  test('two phones add up to one limit, none twice', () async {
    final h = await Harness.create(today: '2027-01-04'), c = h.container;
    c
      ..listen(measuresProvider, (_, _) {})
      ..listen(activitiesProvider, (_, _) {});
    final activity = await c.read(trackingActions).addActivity('Social', [
      for (final m in await h.store.db.select(h.store.db.metrics).get())
        if (m.id == 'time') m,
    ]);
    await h.store.write([
      for (final app in ['chat', 'video'])
        LinksCompanion(
          id: Value('screen:$app.time'),
          activityId: Value(activity),
          metricId: const Value('time'),
        ),
      GoalsCompanion(
        id: const Value('g'),
        activityId: Value(activity),
        metricId: const Value('time'),
        most: const Value(3600),
        period: const Value(Period.day),
      ),
    ]);
    await h.settled();
    Reading used(String phone, String app, double seconds) => Reading(
      '2027-01-04/$phone/$app',
      app,
      0,
      0,
      {Stat.time: seconds},
      day: '2027-01-04',
      note: app,
    );
    final goal = await h.store.db.select(h.store.db.goals).getSingle();
    c.listen(progressProvider(goal), (_, _) {});
    Future<double> total() async {
      await h.settled();
      return c.read(progressProvider(goal)).value;
    }

    final import = c.read(importer);
    await import.take('screen', [
      used('a', 'chat', 600),
      used('b', 'chat', 900),
    ]);
    expect(await total(), 1500);
    await import.take('screen', [used('a', 'chat', 600)]);
    expect(await total(), 1500);
    // The day goes on.
    await import.take('screen', [
      used('a', 'chat', 2000),
      used('a', 'video', 1000),
    ]);
    expect(await total(), 3900);
    expect(goal.bounds.exceeded(await total()), isTrue);
    final entries = await h.store.db.select(h.store.db.entries).get();
    expect(entries, hasLength(3));
    expect(entries.map((e) => e.note), containsAll(['chat', 'video']));
  });
}
