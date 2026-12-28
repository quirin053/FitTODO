import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/filter.dart';
import 'package:fittodo/data/packs.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart' hide Value;

const today = '2026-12-24';

/// Instances need the id of their template to be a UUID.
const daily = '01a2aa6f-7558-72de-8805-8ecc02831596';

/// A profile with a bit of everything.
Future<void> fill(Harness h) async {
  await h.store.write([
    const MetricsCompanion(
      id: Value('own-metric'),
      name: Value('Aufgaben'),
      dimension: Value(Dimension.count),
    ),
    const TagsCompanion(id: Value('maths'), name: Value('Mathe')),
    const AccountsCompanion(
      id: Value('skill'),
      name: Value('Wissen'),
      kind: Value(AccountKind.skill),
    ),
    const ActivitiesCompanion(id: Value('learn'), name: Value('Lernen')),
    for (final m in ['time', 'own-metric'])
      ActivityMetricsCompanion(
        id: Value('learn:$m'),
        activityId: const Value('learn'),
        metricId: Value(m),
      ),
    const YieldsCompanion(
      id: Value('learn:skill:time'),
      owner: Value('learn'),
      account: Value('skill'),
      metricId: Value('time'),
      amount: Value(1),
    ),
    const TaggingsCompanion(
      id: Value('learn:maths'),
      owner: Value('learn'),
      tagId: Value('maths'),
    ),
    const TaskListsCompanion(id: Value('top'), name: Value('Schule')),
    const TaskListsCompanion(
      id: Value('sub'),
      name: Value('Klausuren'),
      parentId: Value('top'),
    ),
    ViewsCompanion(
      id: const Value('view'),
      name: const Value('Mathe offen'),
      filter: Value(
        const Filter().copyWith(lists: {'top'}, tags: {'maths'}).encode(),
      ),
    ),
    const TasksCompanion(
      id: Value(daily),
      title: Value('Üben'),
      isTemplate: Value(true),
      rrule: Value('FREQ=DAILY'),
      repeatFrom: Value('2026-12-01'),
      xp: Value(7),
    ),
    const TasksCompanion(
      id: Value('part'),
      title: Value('Aufgabe rechnen'),
      isTemplate: Value(true),
      parentId: Value(daily),
    ),
    const ListEntriesCompanion(
      id: Value('$daily:sub'),
      taskId: Value(daily),
      listId: Value('sub'),
    ),
    const TargetsCompanion(
      id: Value('part:learn:time'),
      taskId: Value('part'),
      activityId: Value('learn'),
      metricId: Value('time'),
      value: Value(600),
    ),
    const TasksCompanion(
      id: Value('plain'),
      title: Value('Buch kaufen'),
      due: Value('2026-12-30'),
    ),
    const TasksCompanion(
      id: Value('closed'),
      title: Value('Schon fertig'),
      status: Value(Status.done),
    ),
  ]);
  await h.settled();
}

void main() {
  Future<Harness> harness() => Harness.create(today: today);
  PackActions packs(Harness h) => h.container.read(packActions);
  Future<int> count(Harness h, String table) async =>
      (await h.store.db
              .customSelect('SELECT 1 FROM $table WHERE deleted = 0')
              .get())
          .length;

  Future<Change> bring(
    Harness h,
    Pack pack, {
    String profile = mainProfile,
    String? newName,
  }) async {
    final change = await packs(h).import(pack, profile, newName: newName);
    await h.repeat();
    return change;
  }

  test('offers what the profile has, without state', () async {
    final h = await harness();
    await fill(h);
    await h.repeat();
    final pack = await packs(h).present(mainProfile);
    expect(
      {for (final i in pack.items.values) i.name},
      {
        'Aufgaben', 'Mathe', 'Wissen', 'Lernen', 'Schule', 'Klausuren', //
        'Mathe offen', 'Üben', 'Buch kaufen',
      },
    );
    expect(pack.items['plain']!.row, isNot(contains('due')));
    final text = pack.encode();
    for (final word in ['meta', 'status', 'closed_at', 'Schon fertig']) {
      expect(text, isNot(contains(word)));
    }
  });

  test('a choice brings along what it needs, and no more', () async {
    final h = await harness();
    await fill(h);
    final all = await packs(h).present(mainProfile);
    expect(all.withNeeds({daily}), {
      daily, 'learn', 'own-metric', 'skill', 'maths', //
    });
    expect(all.withNeeds({'view'}), {'view', 'top', 'maths'});

    final chosen = all.only({daily});
    expect([for (final t in chosen.rows['tasks']!) t['id']], [daily, 'part']);
    // The list was not chosen, so the template is in none.
    expect(chosen.rows, isNot(contains('list_entries')));
    expect(chosen.rows, isNot(contains('task_lists')));
    expect(chosen.rows, isNot(contains('views')));

    // A list whose parent stays behind moves to the top.
    final list = all.only({daily, 'sub'});
    expect(list.rows['task_lists']!.single, isNot(contains('parent_id')));
    expect(list.rows['list_entries'], hasLength(1));
  });

  test('arrives complete on another device', () async {
    final a = await harness();
    await fill(a);
    final text = (await packs(a).present(mainProfile))
        .only({daily, 'sub', 'top', 'view', 'plain'}, name: 'Schule')
        .encode();

    final b = await harness();
    final change = await bring(b, Pack.decode(text));
    final template = b.tree.templates.single;
    expect(
      (template.title, template.xp, template.rrule),
      ('Üben', 7, 'FREQ=DAILY'),
    );
    // Only today, nothing for the days since the first of the month.
    final instance = b.tree.byId.values.singleWhere(
      (t) => t.templateId == template.id,
    );
    expect(instance.occurrence, today);
    final part = b.tree.childrenOf(instance).single;
    expect(b.tree.targetsOf(part).single.value, 600);

    final lists = {for (final l in b.tree.lists) l.name: l};
    expect(lists['Klausuren']!.parentId, lists['Schule']!.id);
    final view = (await b.store.db.select(b.store.db.views).get()).singleWhere(
      (v) => v.name == 'Mathe offen',
    );
    final filter = Filter.decode(view.filter);
    expect(filter.lists, {lists['Schule']!.id});
    expect(filter.tags, {b.tree.tags.keys.single});

    // One step back, with the instance.
    await packs(b).undo(change);
    await b.repeat();
    expect(b.tree.byId, isEmpty);
    expect(b.tree.lists, isEmpty);
    expect(await count(b, 'activities'), 0);
  });

  test('takes further parents, defaults and rewards of goals along', () async {
    final a = await harness();
    await fill(a);
    await a.store.write([
      const TasksCompanion(id: Value('fest'), title: Value('Fest')),
      const TasksCompanion(
        id: Value('plain'),
        parentId: Value('party'),
        listed: Value(true),
      ),
      const TasksCompanion(id: Value('party'), title: Value('Party')),
      TaskActions.parent('plain', 'fest'),
      const TaskListsCompanion(id: Value('sub'), defaultsId: Value('preset')),
      const TasksCompanion(
        id: Value('preset'),
        label: Value('Vorgaben: Klausuren'),
        isTemplate: Value(true),
        priority: Value(3),
      ),
      const GoalsCompanion(
        id: Value('goal'),
        activityId: Value('learn'),
        metricId: Value('time'),
        value: Value(3600),
        xp: Value(9),
        rewardFrom: Value('2025-01-01'),
      ),
      const YieldsCompanion(
        id: Value('goal:skill:'),
        owner: Value('goal'),
        account: Value('skill'),
      ),
    ]);
    await a.settled();
    final all = await packs(a).present(mainProfile);
    expect(all.items.keys, isNot(contains('goal')));
    final chosen = all.only({'party', 'learn', 'sub'});
    expect(chosen.rows, isNot(contains('task_parents')));
    expect(chosen.items.keys, containsAll(['preset', 'skill']));

    final b = await harness();
    await bring(b, Pack.decode(all.encode()));
    final plain = b.tree.tasks.singleWhere((t) => t.title == 'Buch kaufen');
    expect(b.tree.parentsOf(plain).map((p) => p.title), ['Party', 'Fest']);
    expect(plain.listed, true);
    final list = b.tree.lists.singleWhere((l) => l.name == 'Klausuren');
    expect(b.tree.defaultsOf(list.id)!.priority, 3);
    final goal = await b.store.db.select(b.store.db.goals).getSingle();
    expect((goal.xp, goal.rewardFrom), (9.0, today));
    expect(b.tree.yieldsOf(goal.id), hasLength(1));
  });

  test('a second import adds nothing, one after deleting does', () async {
    final h = await harness();
    final pack = Pack.decode(
      File('assets/packs/2_lernen.json').readAsStringSync(),
    );
    await bring(h, pack);
    final tasks = await count(h, 'tasks'), yields = await count(h, 'yields');
    expect((await bring(h, pack)).isEmpty, isTrue);
    expect(await count(h, 'tasks'), tasks);

    final exam = h.tree.templates.singleWhere(
      (t) => t.title == 'Klausur vorbereiten',
    );
    await h.tasks.delete(exam);
    await h.settled();
    await bring(h, pack);
    expect(await count(h, 'tasks'), tasks);
    expect(await count(h, 'yields'), yields);
  });

  test('uses what is there under the same name and leaves it alone', () async {
    final h = await harness();
    await h.store.write([
      const AccountsCompanion(
        id: Value('mine'),
        name: Value('wissen'),
        kind: Value(AccountKind.skill),
        color: Value(5),
      ),
    ]);
    await h.settled();
    await bring(
      h,
      Pack.decode(File('assets/packs/2_lernen.json').readAsStringSync()),
    );
    final skills = h.tree.accounts.values.where(
      (a) => a.kind == AccountKind.skill,
    );
    expect(skills.map((a) => (a.id, a.color)), [('mine', 5)]);
    final yields = await h.store.db.select(h.store.db.yields).get();
    expect(yields.where((y) => y.account == 'mine'), isNotEmpty);
  });

  test('two profiles get their own copies', () async {
    final h = await harness();
    final pack = Pack.decode(
      File('assets/packs/4_haushalt.json').readAsStringSync(),
    );
    await bring(h, pack);
    await bring(h, pack, profile: 'second', newName: 'Zweitwohnung');
    final here = h.tree.within(mainProfile), there = h.tree.within('second');
    expect(there.profiles.map((p) => p.name), contains('Zweitwohnung'));
    expect(there.lists.length, here.lists.length);
    expect(
      {for (final l in here.lists) l.id}
          .intersection({for (final l in there.lists) l.id}),
      isEmpty,
    );
  });

  test('two devices importing the same pack agree', () async {
    final a = await harness(), b = await harness();
    final text = File('assets/packs/3_fitness.json').readAsStringSync();
    await bring(a, Pack.decode(text));
    await bring(b, Pack.decode(text));
    final before = await count(b, 'tasks');
    await b.store.apply(await a.store.snapshot());
    await b.repeat();
    expect(await count(b, 'tasks'), before);
  });

  for (final f in Directory('assets/packs').listSync().whereType<File>()) {
    test('ready-made: ${f.uri.pathSegments.last}', () async {
      final h = await harness();
      final pack = Pack.decode(f.readAsStringSync())..check(h.store.db);
      expect(pack.name, isNotEmpty);
      expect(pack.about, isNotEmpty);
      await bring(h, pack);
      for (final MapEntry(key: table, :value) in pack.rows.entries) {
        // Instances of repeated templates come on top.
        expect(
          await count(h, table),
          greaterThanOrEqualTo(value.length),
          reason: table,
        );
      }
      // No reference leads nowhere.
      final all = pack.only(pack.items.keys);
      expect(
        {for (final e in all.rows.entries) e.key: e.value.length},
        {for (final e in pack.rows.entries) e.key: e.value.length},
      );
      for (final view in await h.store.db.select(h.store.db.views).get()) {
        final filter = Filter.decode(view.filter);
        expect(
          {for (final l in h.tree.lists) l.id}.containsAll(filter.lists),
          isTrue,
        );
        expect(h.tree.tags.keys.toSet().containsAll(filter.tags), isTrue);
      }
    });
  }

  group('refuses', () {
    Map<String, Object?> file(Object rows, {int version = 1}) => {
      'fittodo': version,
      'name': 'X',
      'rows': rows,
    };
    Map<String, Object?> task(Map<String, Object?> more) => file({
      'tasks': [
        {'id': 'a', 'title': 'A', 'is_template': 1, ...more},
      ],
    });

    for (final (name, content) in <(String, Object)>[
      ('another file', {'name': 'x'}),
      ('a list', [1, 2]),
      ('a later version', file(<String, Object?>{}, version: 2)),
      ('an unknown table', file({'nope': <Object>[]})),
      (
        'bookings',
        file({
          'bookings': [
            {'id': 'a', 'account': 'x', 'amount': 1000},
          ],
        }),
      ),
      ('an unknown column', task({'nope': 1})),
      ('a wrong date', task({'due': 'morgen'})),
      ('a wrong rhythm', task({'rrule': 'FREQ=HOURLY'})),
      ('a rhythm without step', task({'rrule': 'FREQ=DAILY;INTERVAL=0'})),
      ('a wrong type', task({'xp': 'viel'})),
      ('a missing id', task({'id': null})),
    ]) {
      test(name, () async {
        final h = await harness();
        final before = await h.store.snapshot();
        await expectLater(
          () async =>
              packs(h).import(Pack.decode(jsonEncode(content)), mainProfile),
          throwsA(isA<PackException>()),
        );
        expect(await h.store.snapshot(), hasLength(before.length));
      });
    }

    test('text that is no JSON', () {
      expect(() => Pack.decode('hallo'), throwsA(isA<PackException>()));
    });
  });
}
