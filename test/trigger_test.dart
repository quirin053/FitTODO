import 'dart:convert';

import 'package:fittodo/core/rep_counter.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/places.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/platform/background.dart';
import 'package:fittodo/ui/nfc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late Harness h;
  late String template;

  Future<void> place(Crossing event) => h.store.write([
    const PlacesCompanion(
      id: Value('home'),
      name: Value('Zuhause'),
      latitude: Value(48.1),
      longitude: Value(11.5),
    ),
    PlaceTriggersCompanion(
      id: Value(event.name),
      templateId: Value(template),
      placeId: const Value('home'),
      event: Value(event),
    ),
  ]);

  Future<List<TriggerLog>> log() =>
      h.store.db.select(h.store.db.triggers).get();

  setUp(() async {
    h = await Harness.create();
    h.container.listen(watchedPlacesProvider, (_, _) {});
    final task = await h.add('Müll rausbringen');
    await h.add('Tonne holen', parent: task);
    await h.settled();
    (template, _) = await h.container
        .read(recurrence)
        .fromTask(h.tree, h.task(task));
    await h.tasks.close(h.task(task));
    await h.settled();
  });

  List<Task> open() => [
    for (final t in h.tree.tasks)
      if (t.status == Status.open && t.templateId == template) t,
  ];

  test('arriving at a place starts a template once', () async {
    await place(Crossing.enter);
    await runAlone(h.container, 'place:enter');
    expect(open().single.title, 'Müll rausbringen');
    expect(h.tree.childrenOf(open().single).single.title, 'Tonne holen');
    expect((await log()).single.source, Source.place);

    await runAlone(h.container, 'place:enter');
    expect(open().length, 1, reason: 'still open');
    await h.tasks.close(open().single);
    await runAlone(h.container, 'place:enter');
    expect(open(), isEmpty, reason: 'the border was crossed again');

    final later = DateTime.now().add(const Duration(minutes: 16));
    final task = await h.container
        .read(recurrence)
        .fire(h.task(template), Source.place, later);
    expect(task?.created, true);
    await h.settled();
    expect(open().length, 1);
  });

  test('two phones that arrive together make one task', () async {
    await place(Crossing.enter);
    final other = await Harness.create();
    await other.store.apply(await h.store.snapshot());
    await other.settled();
    Future<void> arrive(Harness h, int minute) => h.container
        .read(recurrence)
        .fire(
          h.task(template),
          Source.place,
          DateTime(2026, 12, 24, 10, minute),
        );

    await arrive(h, 1);
    await h.settled();
    await h.tasks.close(open().single);
    await arrive(other, 9);
    await other.store.apply(await h.store.snapshot());
    await h.store.apply(await other.store.snapshot());
    await h.settled();
    await other.settled();
    for (final device in [h, other]) {
      final made = device.tree.tasks.where((t) => t.templateId == template);
      expect(
        made.where((t) => t.occurrence == '2026-12-24T10:00').single.status,
        Status.done,
        reason: 'the later arrival must not open it again',
      );
    }
  });

  test('a tag starts a template at once, or finds the open one', () async {
    await runAlone(h.container, 'tag:$template');
    final first = open().single;
    expect((await log()).single.source, Source.tag);
    final again = await h.container
        .read(recurrence)
        .fire(h.task(template), Source.tag, DateTime.now());
    expect(again, (id: first.id, created: false));
    await runAlone(h.container, 'tag:unknown');
    await runAlone(h.container, 'tag:${first.id}');
    expect(open().length, 1, reason: 'only templates can be started');
  });

  test('only places of existing templates are watched', () async {
    await place(Crossing.dwell);
    await h.settled();
    final (trigger, home) = h.container.read(watchedPlacesProvider).single;
    expect(trigger.describe(home), '10 min bei Zuhause');
    await h.store.write([
      TasksCompanion(id: Value(template), deleted: const Value(true)),
    ]);
    await h.settled();
    expect(h.container.read(watchedPlacesProvider), isEmpty);
  });

  test('a tag holds a plain address', () {
    final record = tagMessage('fittodo://start/1').records.single;
    expect(record.type, [0x55]);
    expect(record.payload.first, 0);
    expect(utf8.decode(record.payload.sublist(1)), 'fittodo://start/1');
  });

  test('the sensor counts approaches and ignores flicker', () {
    int count(List<(bool, int)> readings) {
      final counter = RepCounter();
      return readings.where((r) => counter.add(near: r.$1, at: r.$2)).length;
    }

    expect(count([(false, 0), (true, 1000), (false, 1500), (true, 2500)]), 2);
    expect(count([(true, 1000), (false, 1500), (true, 2500)]), 1);
    expect(count([(false, 0), (true, 1000), (true, 3000)]), 1);
    expect(count([(false, 0), (true, 1000), (false, 1050), (true, 1100)]), 1);
  });
}
