import 'dart:convert';
import 'dart:io';

import 'package:fittodo/core/dates.dart';
import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/devices.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/places.dart';
import 'package:fittodo/data/prompts.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/routines.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/platform/background.dart';
import 'package:fittodo/platform/notifications.dart';
import 'package:fittodo/platform/publisher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('de'));

  late Harness h;
  late ProviderContainer c;
  late FakeNotifications shown;

  setUp(() async {
    h = await Harness.create(
      overrides: [
        notificationsProvider.overrideWith((ref) => FakeNotifications(h.store)),
      ],
    );
    c = h.container;
    shown = c.read(notificationsProvider)! as FakeNotifications;
    await reload(c);
  });

  Future<List<Note>> notes([String prefix = '']) async {
    await reload(c);
    return [
      for (final n in await c.read(publisher).notes())
        if (n.key.startsWith(prefix)) n,
    ];
  }

  Future<List<Tracked>> entries() =>
      watchTracked(h.store.db, h.store.db.entries.day.isNotValue('')).first;

  test('a stubborn reminder comes back until the task is closed', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await h.add('Tablette');
    await h.store.write([
      RemindersCompanion(
        id: const Value('r'),
        taskId: Value(id),
        at: Value(whenOf(DateTime.now().subtract(const Duration(minutes: 25)))),
        every: const Value(10),
      ),
    ]);
    var note = (await notes('remind:')).single;
    expect(note.at, lessThanOrEqualTo(now));
    expect(note.every, 10);

    await runAlone(c, 'snooze:r:30');
    note = (await notes('remind:')).single;
    expect(note.at, greaterThan(now + 29 * 60000));
    expect(note.every, 10);

    await runAlone(c, 'done:$id');
    expect(await notes('remind:'), isEmpty);
  });

  test('nothing seems gone while the app starts', () async {
    final id = await h.add('Tablette');
    await h.store.write([
      RemindersCompanion(
        id: const Value('r'),
        taskId: Value(id),
        at: Value(whenOf(DateTime.now().subtract(const Duration(minutes: 5)))),
      ),
    ]);
    final fresh = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(h.store),
        notificationsProvider.overrideWithValue(shown),
      ],
    );
    addTearDown(fresh.dispose);
    // As the open app does.
    for (final ProviderListenable<Object?> p in [
      treeProvider,
      profileProvider,
      sessionsProvider,
      routinesProvider,
      measuresProvider,
      activitiesProvider,
      snoozeProvider,
      answeredProvider,
      watchedPlacesProvider,
      foldersProvider,
      shopRowsProvider,
      devicesProvider,
    ]) {
      fresh.listen(p, (_, _) {});
    }
    await reload(c);
    await c.read(publisher).run();
    expect(shown.log, contains('show Tablette'));
    shown.log.clear();
    await fresh.read(publisher).run();
    expect(shown.log, isEmpty);
  });

  test('a silent device is reported in the same run', () async {
    final dir = await Directory.systemTemp.createTemp('fittodo');
    addTearDown(() => dir.delete(recursive: true));
    await Directory('${dir.path}/abcdefgh').create();
    final seen = DateTime.now().subtract(const Duration(days: 4));
    await File('${dir.path}/abcdefgh/status.json').writeAsString(
      jsonEncode({
        'at': seen.millisecondsSinceEpoch,
        'schema': h.store.db.schemaVersion,
        'files': <String, String>{},
      }),
    );
    await h.store.setLocal('syncDir', dir.path);
    const note = 'show Seit 4 Tagen nichts von „Gerät abcd“';
    await runAlone(c, 'sync');
    expect(shown.log, contains(note));
    shown.log.clear();
    await runAlone(c, 'sync');
    expect(shown.log, isNot(contains(note)));
  });

  test('showing something does not lead to showing it again', () async {
    final seen = DateTime.now().subtract(const Duration(days: 4));
    await h.store.setLocal('syncDir', '/nowhere');
    await rememberDevices(h.store, [
      (
        id: 'abcdefgh',
        seen: seen.millisecondsSinceEpoch,
        schema: h.store.db.schemaVersion,
        waiting: 0,
        behind: 0,
        odd: null,
      ),
    ], now: 0);
    await reload(c);
    var runs = 0;
    // As the open app does.
    c
      ..listen(devicesProvider, (_, _) {})
      ..listen(troublesProvider, (_, _) {
        runs++;
        if (runs < 20) c.read(publisher).run();
      });
    await h.store.setLocal('other', '1');
    await c.read(publisher).run();
    for (var i = 0; i < 10; i++) {
      await h.settled();
    }
    expect(c.read(troublesProvider), hasLength(1));
    expect(runs, lessThan(3));
  });

  test('the same local value again is no change', () async {
    final db = h.store.db;
    await h.store.setLocal('a', '1');
    var changes = 0;
    final watching = db.select(db.locals).watch().listen((_) => changes++);
    await h.settled();
    expect(changes, 1);
    await h.store.setLocal('a', '1');
    await h.store.setLocal('b', null);
    await h.settled();
    expect(changes, 1);
    await h.store.setLocal('a', null);
    await h.settled();
    expect(changes, 2);
    expect(await h.store.local('a'), isNull);
    await watching.cancel();
  });

  test('snooze buttons are chosen', () async {
    final id = await h.add('Tablette');
    await h.store.write([
      const SettingsCompanion(id: Value('snooze'), value: Value('5 1440')),
      RemindersCompanion(
        id: const Value('r'),
        taskId: Value(id),
        at: const Value('2100-01-01T08:00'),
      ),
    ]);
    expect((await notes('remind:')).single.actions, {
      'done:$id': 'Erledigt',
      'snooze:r:5': 'In 5 min',
      'snooze:r:1440': 'In 1 Tag',
    });
  });

  test('a line from the notifications becomes a task or an entry', () async {
    await h.store.setLocal('quickInput', '1');
    await h.store.write([
      const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
      const ActivityMetricsCompanion(
        id: Value('run:distance'),
        activityId: Value('run'),
        metricId: Value('distance'),
        unit: Value('km'),
      ),
    ]);
    expect((await notes('quick')).single.inputs, {'add': <String>[]});
    Future<void> onlyText(String text) => runAlone(c, 'add:$text');
    await onlyText('Anruf: Mama p1');
    final task = h.tree.tasks.single;
    expect((task.title, task.priority), ('Anruf: Mama', 3));
    expect((await notes('quick')).single.body, contains('Anruf: Mama'));

    await onlyText('Laufen 5km gestern');
    expect(h.tree.tasks, hasLength(1));
    final entry = (await entries()).single;
    expect(entry.values, {'distance': 5000});
    expect(entry.entry.day, addDays(c.read(todayProvider), -1));
  });

  group('prompts', () {
    late String day;
    setUp(() async {
      day = await c
          .read(trackingActions)
          .addActivity(
            'Befinden',
            c.read(metricsProvider).value!.where((m) => m.id == 'mood'),
          );
      // Without a clock it counts as asked since ever.
      await h.store.db
          .into(h.store.db.prompts)
          .insert(
            PromptsCompanion.insert(
              id: newId(),
              activityId: Value(day),
              metricId: const Value('mood'),
              times: const Value('00:00'),
            ),
          );
      await h.settled();
    });

    test('an answer becomes an entry without opening the app', () async {
      final all = await notes('ask:');
      expect(all, hasLength(8), reason: 'the last one and a week');
      final note = all.first;
      expect(note.title, 'Befinden: Stimmung?');
      final MapEntry(key: command, value: choices) = note.inputs.entries.single;
      expect(choices, ['😣', '🙁', '😐', '🙂', '😀']);

      await runAlone(c, '$command:super');
      expect(await entries(), isEmpty);
      expect(await notes('ask:'), hasLength(8));

      await runAlone(c, '$command:🙂');
      final entry = (await entries()).single;
      expect(entry.values, {'mood': 4});
      expect(entry.entry.startedAt, note.at);
      expect(shown.log, contains('show Befinden: Stimmung?'));
      expect(await notes('ask:'), hasLength(7));

      // A second phone answers the same question.
      await runAlone(c, '$command:5');
      expect((await entries()).single.values, {'mood': 5});

      await c.read(trackingActions).deleteEntry(entry.entry);
      expect(await notes('ask:'), hasLength(7), reason: 'not again');
    });

    test('two answers are buttons, weekdays and archive count', () async {
      final prompt = c.read(promptsProvider).value!.single;
      await h.store.write([
        const MetricsCompanion(
          id: Value('mood'),
          kind: Value(MetricKind.yesNo),
        ),
        PromptsCompanion(id: Value(prompt.id), weekdays: const Value('1 5')),
      ]);
      final all = await notes('ask:');
      expect(
        {
          for (final n in all)
            DateTime.fromMillisecondsSinceEpoch(n.at!).weekday,
        },
        {1, 5},
      );
      expect(all.last.actions.values, ['Nein', 'Ja']);
      expect(all.last.inputs, isEmpty);
      await runAlone(c, all.last.actions.keys.first);
      expect((await entries()).single.values, {'mood': 0});

      await h.store.write([
        ActivitiesCompanion(id: Value(day), archived: const Value(true)),
      ]);
      expect(await notes('ask:'), isEmpty);
    });

    test('a new time asks only from now on', () async {
      final prompt = c.read(promptsProvider).value!.single;
      await h.store.write([
        PromptsCompanion(
          id: Value(prompt.id),
          times: const Value('00:00 kaputt'),
        ),
      ]);
      final now = DateTime.now().millisecondsSinceEpoch;
      final all = await notes('ask:');
      expect(all, hasLength(7));
      expect(all.first.at, greaterThan(now));
    });
  });
}
