import 'package:drift/drift.dart' hide isNull;
import 'package:fittodo/core/quick_add.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/filter.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart' hide Value;

void main() {
  late Harness h;
  late String maths, german;
  TrackingActions track() => h.container.read(trackingActions);

  setUp(() async {
    h = await Harness.create(today: '2026-12-24');
    h.container
      ..listen(sessionsProvider, (_, _) {})
      ..listen(measuresProvider, (_, _) {})
      ..listen(activitiesProvider, (_, _) {});
    maths = await h.tasks.tagNamed('Mathe', colors: [1, 2]);
    await h.settled();
    german = await h.tasks.tagNamed('Deutsch', colors: [1, 2]);
    await h.settled();
  });

  Future<List<Tracked>> entries() =>
      watchTracked(h.store.db, h.store.db.entries.deleted.not()).first;

  test('names are unique, colours differ', () async {
    expect(await h.tasks.tagNamed('mathe', colors: [1, 2]), maths);
    expect(h.tree.tags.values.map((t) => (t.name, t.color)), [
      ('Deutsch', 2),
      ('Mathe', 1),
    ]);
  });

  test('subtasks, copies and instances keep the tags', () async {
    final id = await h.add('Blatt 3');
    final part = await h.add('Aufgabe 1', parent: id);
    await h.tasks.setTags(id, {maths});
    await h.tasks.setTags(part, {german});
    await h.settled();
    expect(h.tree.tagsOf(h.task(part)), {maths, german});
    expect(h.tree.tagsOf(h.task(id)), {maths});

    final (copy, _) = await h.tasks.duplicate(h.task(id));
    await h.settled();
    expect(h.tree.tagsOn(copy), {maths});

    final trees = h.container.read(recurrence);
    final (template, _) = await trees.fromTask(h.tree, h.task(id));
    await h.settled();
    expect(h.tree.tagsOn(template), {maths});
    final (instance, _) = await trees.create(
      h.tree,
      h.task(template),
      '2026-12-24T10:00',
    );
    await h.settled();
    expect(h.tree.tagsOn(instance), {maths});

    // A later change of the template can be passed on.
    await h.tasks.setTags(template, {german});
    await h.settled();
    final outdated = await trees.outdated(h.tree, h.task(template));
    await h.store.writeRows(outdated);
    await h.settled();
    expect(h.tree.tagsOn(instance), {german});
  });

  test('the filter finds any of the tags, also inherited ones', () async {
    final id = await h.add('Blatt 3');
    final part = await h.add('Aufgabe 1', parent: id);
    final other = await h.add('Aufsatz');
    await h.tasks.setTags(id, {maths});
    await h.tasks.setTags(other, {german});
    await h.settled();
    Set<String> found(Set<String> tags) {
      final f = Filter.decode(Filter(tags: tags).encode());
      return {
        for (final t in h.tree.tasks)
          if (f.matches(h.tree, t)) t.id,
      };
    }

    expect(found({maths}), {id, part});
    expect(found({maths, german}), {id, part, other});
    expect(found({}), {id, part, other});
  });

  test('a session passes its tags on to the entry', () async {
    final learn = await track().addActivity('Lernen', const []);
    await h.settled();
    final id = await track().open(
      SessionsCompanion(activityId: Value(learn), collected: const Value(6000)),
      tags: {maths},
    );
    await h.settled();
    final session = h.container.read(sessionsProvider).value!.single;
    expect(track().titleOf(session), 'Lernen · Mathe');
    await h.tasks.setTags(id, {german});
    await h.settled();
    expect(track().titleOf(session), 'Lernen · Deutsch');
    await track().finish(session);
    await h.settled();
    expect((await entries()).single.tags, {german});

    // Corrections change only what they are given.
    final at = DateTime(2026, 12, 24, 10);
    await track().saveEntry(old: (await entries()).single, at: at, sets: [{}]);
    expect((await entries()).single.tags, {german});
    final change = await track().saveEntry(
      old: (await entries()).single,
      at: at,
      sets: [{}],
      tags: {maths},
    );
    expect((await entries()).single.tags, {maths});
    await change.undo();
    expect((await entries()).single.tags, {german});
  });

  test('a deleted tag disappears everywhere and can come back', () async {
    final id = await h.add('Blatt 3');
    await h.tasks.setTags(id, {maths, german});
    final change = await h.store.write([
      TagsCompanion(id: Value(maths), deleted: const Value(true)),
    ]);
    await h.settled();
    expect(h.tree.tagsOn(id), {german});
    await change.undo();
    await h.settled();
    expect(h.tree.tagsOn(id), {maths, german});
  });

  test('two devices tag the same task', () async {
    final other = await Harness.create(today: '2026-12-24');
    Future<void> exchange() async {
      await other.store.apply(await h.store.snapshot());
      await h.store.apply(await other.store.snapshot());
      await h.settled();
      await other.settled();
    }

    final id = await h.add('Blatt 3');
    await exchange();
    await h.tasks.setTags(id, {maths});
    await other.tasks.setTags(id, {german});
    await exchange();
    expect(h.tree.tagsOn(id), {maths, german});
    expect(other.tree.tagsOn(id), {maths, german});
  });

  test('short syntax', () {
    QuickAdd parse(String s) => QuickAdd.parse(
      s,
      today: '2026-12-24',
      names: const Names(
        lists: {'m': 'Matheclub', 'h': 'Haushalt'},
        tags: {'t1': 'Mathe', 't2': 'Deutsch', 't3': 'Haushalt'},
      ),
    );
    final both = parse('Blatt 3 #Haushalt #Mathe #deutsch');
    expect((both.title, both.listId), ('Blatt 3', 'h'));
    expect(both.tags, {'t1', 't2'});
    expect(parse('x #Mathe').listId, null, reason: 'the tag fits exactly');
    expect(parse('x #Mat').listId, 'm', reason: 'lists come first');
    final twice = parse('x #Haus #Haus');
    expect(twice.listId, 'h');
    expect(twice.tags, {'t3'});
  });
}
