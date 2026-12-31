import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/quick_tasks.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/trash.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late Harness h;

  setUp(() async {
    h = await Harness.create(today: '2026-12-31');
    h.container
      ..listen(namesProvider, (_, _) {})
      ..listen(settingsProvider, (_, _) {})
      ..listen(profileProvider, (_, _) {});
    await h.store.write([
      const ProfilesCompanion(id: Value('work'), name: Value('Arbeit')),
      const TaskListsCompanion(id: Value('in'), name: Value('Eingang')),
      const TaskListsCompanion(id: Value('x'), name: Value('Einkauf')),
      const TagsCompanion(id: Value('t'), name: Value('Neu')),
      for (final (id, profiles) in [('fit', 'main'), ('mut', 'main work')])
        AccountsCompanion(
          id: Value(id),
          name: Value(id),
          kind: const Value(AccountKind.skill),
          profiles: Value(profiles),
        ),
      const SettingsCompanion(id: Value('defaultXp'), value: Value('25')),
    ]);
    await h.settled();
  });

  Future<Task> add(String text, {String? listId, String? planned}) async {
    final added = await h.container
        .read(quickLines)
        .add(text, listId: listId, planned: planned);
    await h.settled();
    return h.task(added!.id!);
  }

  List<String> skills(Task t) => [
    for (final y in h.tree.yieldsOf(t.id)) y.account,
  ];

  Future<String> standard() async {
    final id = await h.tasks.standardOf(mainProfile);
    await h.store.write([
      withXp(7).copyWith(
        id: Value(id),
        priority: const Value(2),
        due: const Value('+3'),
      ),
      TaskActions.entry(id, 'in'),
      TaskActions.tag(id, 't'),
      Ledger.gives(id, 'fit'),
      Ledger.gives(id, 'mut'),
    ]);
    await h.add(
      'Packen',
      parent: id,
      more: const TasksCompanion(isTemplate: Value(true)),
    );
    await h.settled();
    return id;
  }

  test('starts with the experience set before', () async {
    expect((await add('Vorher')).xp, 25);
    final id = await h.tasks.standardOf(mainProfile);
    await h.settled();
    expect(h.task(id).xp, 25);
    expect(await h.tasks.standardOf(mainProfile), id, reason: 'only one');
    expect(h.tree.templates, isEmpty, reason: 'not offered');
    await h.tasks.update(h.task(id), withXp(3));
    await h.settled();
    expect((await add('Danach')).xp, 3);
    expect(h.task(await h.add('Direkt')).xp, 3);
    await h.tasks.removeStandard(mainProfile);
    await h.settled();
    expect(h.tree.byId.containsKey(id), false);
    expect((await add('Zurück')).xp, 25);
  });

  test('fills in everything, what is said goes first', () async {
    await standard();
    final t = await add('Alpha');
    expect((t.title, t.xp, t.priority, t.due), ('Alpha', 7, 2, '2027-01-03'));
    expect(t.isTemplate, false);
    expect(h.tree.tagsOn(t.id), {'t'});
    expect(skills(t), ['fit', 'mut']);
    expect(h.tree.listsOf(t), {'in'});
    expect(h.tree.childrenOf(t).single.title, 'Packen');

    final own = await add('Beta p1 !morgen #Einkauf');
    expect((own.priority, own.due), (3, '2027-01-01'));
    expect(h.tree.listsOf(own), {'x'});
    // The list on screen replaces that of the standard.
    final other = await add('Gamma', listId: 'x');
    expect(h.tree.listsOf(other), {'x'});
  });

  test('the view goes before it', () async {
    final id = await standard();
    await h.tasks.update(
      h.task(id),
      const TasksCompanion(plannedStart: Value('+1')),
    );
    await h.settled();
    expect((await add('A', planned: '2026-12-31')).plannedStart, '2026-12-31');
    expect((await add('B')).plannedStart, '2027-01-01');
  });

  test('parts keep half of the whole', () async {
    await standard();
    final t = await add('Alpha');
    final part = h.task(await h.add('Teil', parent: t.id));
    expect((part.fullXp, part.priority), (3.5, 0));
  });

  test('lists and templates begin as a copy and replace it', () async {
    await standard();
    TaskList list() => h.tree.lists.firstWhere((l) => l.id == 'x');
    final id = await h.tasks.defaultsOf(list());
    await h.settled();
    expect(h.task(id).label, 'Vorgaben: Einkauf');
    expect(h.task(id).xp, 7);
    expect(h.tree.entriesOf(h.task(id)), isEmpty);
    await h.tasks.update(h.task(id), const TasksCompanion(priority: Value(1)));
    await h.settled();
    final milk = await add('Milch', listId: 'x');
    expect((milk.priority, milk.xp), (1, 7));
    expect(h.tree.listsOf(milk), {'x'});
    expect(h.tree.childrenOf(milk), hasLength(1));

    final (shop, _) = await h.tasks.addTemplate(
      const TasksCompanion(title: Value('Lidl')),
      lists: {'x'},
    );
    await h.settled();
    final template = h.tree.templates.single;
    expect((template.id, template.name, template.priority), (shop, 'Lidl', 2));
    expect(h.tree.listsOf(template), {'x'});
  });

  test('other profiles use that of the main one until they have one', () async {
    await standard();
    await h.store.setLocal('profile', 'work');
    await h.settled();
    final t = await add('Bericht');
    expect((h.tree.profileOf(t), t.priority), ('work', 2));
    expect(skills(t), ['mut'], reason: 'the other skill is not known there');
    expect(h.tree.entriesOf(t), isEmpty);

    final id = await h.tasks.standardOf('work');
    await h.settled();
    expect(h.tree.profileOf(h.task(id)), 'work');
    expect(skills(h.task(id)), ['mut']);
    await h.tasks.update(h.task(id), const TasksCompanion(priority: Value(1)));
    await h.settled();
    expect((await add('Mail')).priority, 1);
    await h.store.setLocal('profile', 'main');
    await h.settled();
    expect((await add('Kochen')).priority, 2);

    // Goes and comes back with its profile.
    await h.tasks.deleteProfile('work');
    await h.settled();
    expect(h.tree.byId.containsKey(id), false);
    expect(h.tree.templates, isEmpty);
    final gone = (await trashOf(h.store.db))
        .firstWhere((d) => d.kind == Kind.profiles);
    await recover(h.store, gone);
    await h.settled();
    expect(h.tree.ownStandardOf('work')?.id, id);
    expect(h.tree.childrenOf(h.task(id)), hasLength(1));
  });
}
