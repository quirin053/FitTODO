import 'package:fittodo/core/quick_add.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/places.dart';
import 'package:fittodo/data/quick_tasks.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

const _today = '2026-12-25';
const _lidl = '6c84fb90-12c4-11e1-840d-7b25c5ee775a';

void main() {
  late Harness h;

  Future<Task> create(String text, {String? listId, String? from}) async {
    final added = await h.container
        .read(quickLines)
        .add(text, listId: listId, templateId: from);
    await h.settled();
    return h.task(added!.id!);
  }

  List<Watched> placesOf(Task t) => h.container.read(placesOfProvider(t.id));
  Set<String> listsOf(Task t) => {
    for (final e in h.tree.entriesOf(t)) e.listId,
  };

  setUpAll(() => initializeDateFormatting('de'));
  setUp(() async {
    h = await Harness.create(today: _today);
    h.container
      ..listen(watchedPlacesProvider, (_, _) {})
      ..listen(quickLines, (_, _) {});
    await h.store.write([
      const TaskListsCompanion(id: Value('buy'), name: Value('Einkauf')),
      const TaskListsCompanion(id: Value('work'), name: Value('Werkstatt')),
      const PlacesCompanion(id: Value('shop'), name: Value('Lidl')),
      const TagsCompanion(id: Value('food'), name: Value('Essen')),
      const TasksCompanion(
        id: Value(_lidl),
        label: Value('Lidl'),
        isTemplate: Value(true),
        priority: Value(2),
        due: Value('+2'),
        notes: Value('Pfand mitnehmen'),
        estimate: Value(600),
        xp: Value(5),
      ),
      TaskActions.entry(_lidl, 'buy'),
      TaskActions.tag(_lidl, 'food'),
      const TasksCompanion(
        id: Value('part'),
        title: Value('Preis prüfen'),
        parentId: Value(_lidl),
        isTemplate: Value(true),
      ),
      const PlaceTriggersCompanion(
        id: Value('p'),
        templateId: Value(_lidl),
        placeId: Value('shop'),
        passOn: Value(true),
      ),
    ]);
    await h.settled();
  });

  test('the short syntax names a template', () {
    const names = Names(templates: {'l': 'Lidl', 'b': 'Baumarkt'});
    final q = QuickAdd.parse('Milch /li p1', today: _today, names: names);
    expect((q.title, q.templateId, q.priority), ('Milch', 'l', 3));
    final path = QuickAdd.parse('/etc sichern', today: _today, names: names);
    expect((path.title, path.templateId), ('/etc sichern', null));
    expect(suggest('Milch /', names), ['/Lidl', '/Baumarkt']);
  });

  test('a template fills in everything but the title', () async {
    final t = await create('Milch', from: _lidl);
    expect(
      (t.title, t.priority, t.due, t.notes, t.estimate, t.xp),
      ('Milch', 2, '2026-12-27', 'Pfand mitnehmen', 600, 5),
    );
    expect((t.isTemplate, t.label, t.templateId), (false, '', null));
    expect(listsOf(t), {'buy'});
    expect(h.tree.tagsOn(t.id), {'food'});
    final part = h.tree.childrenOf(t).single;
    expect((part.title, part.isTemplate), ('Preis prüfen', false));
    final (trigger, place) = placesOf(t).single;
    expect((trigger.passOn, place.name), (false, 'Lidl'));
    expect(h.tree.isToday(t), isFalse, reason: 'it is only due in two days');
  });

  test('what is typed wins over the template', () async {
    final t = await create('Milch p1 !morgen ~5min #Werkstatt', from: _lidl);
    expect((t.priority, t.due, t.estimate), (3, '2026-12-26', 300));
    expect(listsOf(t), {'work'});
  });

  test('the list on screen is added to those of the template', () async {
    expect(listsOf(await create('Säge /Lidl', listId: 'work')), {
      'buy',
      'work',
    });
  });

  test('two tasks of one template in the same minute are two', () async {
    await create('Milch', from: _lidl);
    await create('Eier', from: _lidl);
    expect(h.tree.tasks.where((t) => t.parentId == null), hasLength(2));
  });

  test('nothing is created without any title', () async {
    final lines = h.container.read(quickLines);
    expect(await lines.add('/Lidl p1'), isNull);
    await h.tasks.update(
      h.task(_lidl),
      const TasksCompanion(title: Value('Wocheneinkauf')),
    );
    await h.settled();
    expect((await create('/Lidl')).title, 'Wocheneinkauf');
  });

  test('undo removes the task with all its parts', () async {
    final added = await h.container
        .read(quickLines)
        .add('Milch', templateId: _lidl);
    await added!.change.undo();
    await h.settled();
    expect(h.tree.tasks, isEmpty);
    expect(h.container.read(watchedPlacesProvider), isEmpty);
  });

  test('a repeated task from a template keeps what it passes on', () async {
    final t = await create('Milch *mo', from: _lidl);
    expect((t.isTemplate, t.due, t.label), (true, '+2', ''));
    expect(h.tree.childrenOf(t).single.isTemplate, isTrue);
    expect(placesOf(t).single.$1.passOn, isTrue);
  });

  test('started by itself the name becomes the title', () async {
    final (id, _) = await h.container
        .read(recurrence)
        .create(h.tree, h.task(_lidl), _today);
    await h.settled();
    expect(h.task(id).title, 'Lidl');
    expect(placesOf(h.task(id)).single.$1.passOn, isFalse);
    // Without a change of the template nothing is offered for its tasks.
    final outdated = h.container.read(recurrence);
    expect(await outdated.outdated(h.tree, h.task(_lidl)), isEmpty);

    await h.store.write([
      const PlaceTriggersCompanion(id: Value('p'), event: Value(Crossing.exit)),
      const PlaceTriggersCompanion(
        id: Value('start'),
        templateId: Value(_lidl),
        placeId: Value('shop'),
      ),
    ]);
    await h.settled();
    await h.store.writeRows(await outdated.outdated(h.tree, h.task(_lidl)));
    await h.settled();
    final (trigger, _) = placesOf(h.task(id)).single;
    expect((trigger.event, trigger.passOn), (Crossing.exit, false));
  });

  test('saving as a template and duplicating keep the place', () async {
    final task = await create('Milch', from: _lidl);
    final (saved, _) = await h.container
        .read(recurrence)
        .fromTask(h.tree, task);
    await h.settled();
    expect(placesOf(h.task(saved)).single.$1.passOn, isTrue);

    final (copy, _) = await h.tasks.duplicate(h.task(_lidl));
    await h.settled();
    expect(h.task(copy).name, 'Lidl');
    expect(placesOf(h.task(copy)).single.$1.passOn, isTrue);
  });

  test('templates are ordered within their list', () async {
    await h.store.write([
      const TasksCompanion(
        id: Value('obi'),
        label: Value('Baumarkt'),
        isTemplate: Value(true),
      ),
      TaskActions.entry('obi', 'buy', sort: 5),
    ]);
    await h.settled();
    List<String> names(String? list) => [
      for (final t in h.tree.templatesIn(list)) t.name,
    ];
    expect(names('buy'), ['Lidl', 'Baumarkt']);
    await h.tasks.reorder(h.task('obi'), before: null, after: 0, listId: 'buy');
    await h.settled();
    expect(names('buy'), ['Baumarkt', 'Lidl']);
    expect(names(null), isEmpty);
    expect(names('work'), isEmpty);
  });
}
