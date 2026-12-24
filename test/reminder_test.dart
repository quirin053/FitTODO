import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fittodo/core/dates.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/reminders.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/platform/background.dart';
import 'package:fittodo/platform/notifications.dart';
import 'package:fittodo/platform/publisher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import 'helpers.dart';

class FakeNotifications extends Notifications {
  FakeNotifications(super.store);
  final log = <String>[];

  @override
  Future<void> init([void Function(String payload)? onOpen]) async {}
  @override
  Future<void> cancel(int id) async => log.add('cancel');
  @override
  Future<void> post(Note n) async => log.add('show ${n.title}');
  @override
  Future<void> plan(Note n, int at) async => log.add('plan ${n.title}');
}

/// Keeps up to date what the app always listens to.
void follow(ProviderContainer c) => c
  ..listen(sessionsProvider, (_, _) {})
  ..listen(measuresProvider, (_, _) {})
  ..listen(activitiesProvider, (_, _) {});

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  test('reminder times', () {
    String? at(String? when, int minutes) =>
        remindAt(when, minutes, '09:00')?.toString().substring(0, 16);
    expect(at('2026-12-24T18:00', 0), '2026-12-24 18:00');
    expect(at('2026-12-24T00:05', 10), '2026-12-23 23:55');
    expect(at('2026-12-24', 0), '2026-12-24 09:00');
    expect(at('2026-12-24', 1440), '2026-12-23 09:00');
    expect(at('2027-03-28T08:00', 1440), '2027-03-27 08:00', reason: 'DST');
    expect(at('+2', 0), null, reason: 'relative dates belong to templates');
    expect(at(null, 0), null);
    expect([0, 10, 60, 90, 1440, 2880].map(beforeLabel), [
      'Zur Zeit',
      '10 min vorher',
      '1 h vorher',
      '90 min vorher',
      '1 Tag vorher',
      '2 Tage vorher',
    ]);
  });

  Future<List<String>> rings(Harness h) async => [
    for (final a in await h.container.read(alarms)())
      '${a.title} ${whenOf(DateTime.fromMillisecondsSinceEpoch(a.at))}',
  ];

  test('closing a task silences it, snoozing moves it', () async {
    final h = await Harness.create(today: '2026-12-24');
    final id = await h.add('Kochen');
    await h.tasks.update(
      h.task(id),
      const TasksCompanion(due: Value('2026-12-24T18:00')),
    );
    await h.store.write([
      RemindersCompanion(
        id: const Value('r'),
        taskId: Value(id),
        anchor: const Value(Anchor.due),
        minutes: const Value(30),
      ),
    ]);
    await h.settled();
    expect(await rings(h), ['Kochen 2026-12-24T17:30']);
    final later = DateTime(2026, 12, 24, 17, 45);
    await h.store.write([
      RemindersCompanion(
        id: const Value('r'),
        snoozed: Value(later.millisecondsSinceEpoch),
      ),
    ]);
    await h.settled();
    expect(await rings(h), ['Kochen 2026-12-24T17:45']);
    await h.tasks.close(h.task(id));
    await h.settled();
    expect(await rings(h), isEmpty);
  });

  test('instances of the next days ring before they exist', () async {
    final h = await Harness.create(today: '2026-12-24');
    final id = await h.add(
      'Tabletten',
      more: const TasksCompanion(
        isTemplate: Value(true),
        rrule: Value('FREQ=DAILY;INTERVAL=3'),
        repeatFrom: Value('2026-12-24'),
        due: Value('+0T07:00'),
      ),
    );
    await h.store.write([
      RemindersCompanion(
        id: const Value('r'),
        taskId: Value(id),
        anchor: const Value(Anchor.due),
      ),
    ]);
    await h.repeat();
    expect(await rings(h), [
      'Tabletten 2026-12-24T07:00',
      'Tabletten 2026-12-27T07:00',
      'Tabletten 2026-12-30T07:00',
    ]);
    final planned = (await h.container.read(alarms)())[1];
    await h.goTo('2026-12-27');
    final real = (await h.container.read(
      alarms,
    )()).firstWhere((a) => a.at == planned.at);
    expect(real, planned, reason: 'same ids as announced');
    expect(h.tree.byId[real.taskId]!.occurrence, '2026-12-27');
  });

  test('only differences reach the system, late ones ring once', () async {
    final store = await Store.open(Db(NativeDatabase.memory()));
    addTearDown(store.db.close);
    final now = DateTime.now().millisecondsSinceEpoch;
    Note note(String title, int at) =>
        Note('k-$title', Channel.reminder, title, at: at, payload: '');
    final a = note('A', now + 60000), late = note('B', now - 60000);
    var n = FakeNotifications(store);
    await n.show([a, late], late: true);
    expect(n.log, ['cancel', 'plan A', 'show B']);
    n.log.clear();
    await n.show([a, late], late: true);
    expect(n.log, isEmpty);

    n = FakeNotifications(store); // another isolate or after a restart
    await n.show([a, late], late: true);
    expect(n.log, ['plan A'], reason: 'B already rang');
    n.log.clear();
    await n.show([], late: true);
    expect(n.log, ['cancel', 'cancel']);
    n.log.clear();
    await n.show([late], late: false);
    expect(n.log, isEmpty, reason: 'the app is open');
  });

  test('buttons of a notification work without the app', () async {
    final h = await Harness.create();
    final c = h.container;
    final id = await h.add('Kochen');
    await h.store.write([
      const ActivitiesCompanion(id: Value('a'), name: Value('Liegestütze')),
      const ActivityMetricsCompanion(
        id: Value('a:time'),
        activityId: Value('a'),
        metricId: Value('time'),
      ),
      const ActivityMetricsCompanion(
        id: Value('a:reps'),
        activityId: Value('a'),
        metricId: Value('reps'),
        steps: Value('5 10'),
      ),
    ]);
    final s = await c
        .read(trackingActions)
        .open(const SessionsCompanion(activityId: Value('a')));
    await runAlone(c, 'done:$id');
    expect(h.task(id).status, Status.done);
    Session session() => c.read(sessionsProvider).value!.single;
    await runAlone(c, 'resume:$s');
    expect(session().running, true);
    final notes = await c.read(publisher).notes();
    expect(notes.first.actions.values, ['Pause', '+5 Wdh.', 'Speichern']);
    expect(notes.last.title, 'Läuft Liegestütze noch?');
    expect(notes.first.body, null);
    await runAlone(c, 'plus:$s');
    expect((await c.read(publisher).notes()).first.body, '5 Wdh.');
    await runAlone(c, 'pause:$s');
    expect(session().running, false);
    expect(session().values, {'reps': 5});
    await runAlone(c, 'save:$s');
    expect(c.read(sessionsProvider).value, isEmpty);
    await runAlone(c, 'done:unknown');
  });

  test('counting shows how far the target of the task is', () async {
    final h = await Harness.create(), c = h.container;
    follow(c);
    final id = await h.add('Kraftzirkel');
    await h.store.write([
      const ActivitiesCompanion(id: Value('a'), name: Value('Liegestütze')),
      const ActivityMetricsCompanion(
        id: Value('a:reps'),
        activityId: Value('a'),
        metricId: Value('reps'),
        steps: Value('15'),
      ),
      TargetsCompanion(
        id: Value('$id:a:reps'),
        taskId: Value(id),
        activityId: const Value('a'),
        metricId: const Value('reps'),
        value: const Value(45),
      ),
    ]);
    await h.settled();
    final s = await c
        .read(trackingActions)
        .open(
          SessionsCompanion(activityId: const Value('a'), taskId: Value(id)),
        );
    Future<Note> note() async {
      await h.settled();
      return (await c.read(publisher).notes()).single;
    }

    // Nothing to pause or go on with, as there is no clock.
    expect((await note()).actions.values, ['+15 Wdh.', 'Speichern']);
    expect((await note()).body, 'noch 45 Wdh.');
    await runAlone(c, 'plus:$s');
    await h.settled();
    await c
        .read(trackingActions)
        .addSet(c.read(sessionsProvider).value!.single);
    await h.settled();
    await runAlone(c, 'plus:$s');
    final half = await note();
    expect(half.body, '2 × 15 Wdh. · noch 15 Wdh.');
    expect((half.chip, half.progress, half.clock), ('30 Wdh.', 66, null));
    await runAlone(c, 'plus:$s');
    final full = await note();
    expect(full.body, '15 Wdh. / 30 Wdh. · Ziel erreicht');
    expect((full.chip, full.progress), ('45 Wdh.', 100));
    expect(full.signature, isNot(half.signature));
  });

  test('a paused clock stays visible with its time', () async {
    final h = await Harness.create(), c = h.container;
    follow(c);
    final s = await c
        .read(trackingActions)
        .open(const SessionsCompanion(collected: Value(754000)));
    await h.settled();
    Future<Note> note() async => (await c.read(publisher).notes()).first;
    expect(((await note()).chip, (await note()).clock), ('12:34', null));
    expect((await note()).body, 'Pausiert bei 12:34');
    await runAlone(c, 'resume:$s');
    await h.settled();
    // Android counts in the chip on its own.
    expect((await note()).chip, null);
    expect((await note()).clock!.down, false);
  });

  test('shared texts become tasks exactly once', () async {
    final h = await Harness.create();
    final folder = await Directory.systemTemp.createTemp('inbox');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/1.json');
    const content = '{"text":"Rezept\\nhttps://example.org/a"}';
    await file.writeAsString(content);
    await takeInbox(h.store, folder);
    await file.writeAsString(content);
    await takeInbox(h.store, folder);
    await h.settled();
    final t = h.tree.tasks.single;
    expect((t.title, t.notes), ('Rezept', 'https://example.org/a'));
    expect(folder.listSync(), isEmpty);
  });

  test('splitting shared texts', () {
    expect(splitShared('Milch kaufen', null), ('Milch kaufen', ''));
    expect(splitShared('https://a.de/x', null), (
      'Link: a.de',
      'https://a.de/x',
    ));
    expect(splitShared('https://a.de/x', 'Artikel'), (
      'Artikel',
      'https://a.de/x',
    ));
    expect(splitShared('Guck mal https://a.de/x', null), (
      'Guck mal',
      'Guck mal https://a.de/x',
    ));
  });

  test('a database of the first version gets what is missing', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    final fresh = Db(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    var store = await Store.open(fresh);
    await store.write([
      const TasksCompanion(id: Value('t'), title: Value('Alt')),
    ]);
    await fresh.close();
    raw
      ..execute('DROP TABLE reminders')
      ..execute('DROP TABLE logs')
      ..execute('ALTER TABLE tasks DROP COLUMN paused_until')
      ..execute('PRAGMA user_version = 1');
    final db = Db(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    addTearDown(db.close);
    store = await Store.open(db);
    await store.write([
      const RemindersCompanion(id: Value('r'), taskId: Value('t')),
      const TasksCompanion(id: Value('t'), pausedUntil: Value('2027-01-01')),
    ]);
    final t = await db.select(db.tasks).getSingle();
    expect((t.title, t.pausedUntil), ('Alt', '2027-01-01'));
    expect(
      raw.select(
        "SELECT name FROM sqlite_master WHERE name = 'reminders_task'",
      ),
      hasLength(1),
    );
  });
}
