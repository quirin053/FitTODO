import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/filter.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/tree.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late Harness h;
  setUp(() async => h = await Harness.create(today: '2026-12-24'));

  group('filter', () {
    Set<String> titles(Filter f) => {
      for (final t in h.tree.tasks)
        if (f.matches(h.tree, t)) t.title,
    };

    setUp(() async {
      await h.store.write([
        const TaskListsCompanion(id: Value('home')),
        const TaskListsCompanion(id: Value('garden'), parentId: Value('home')),
        const TaskListsCompanion(id: Value('beds'), parentId: Value('garden')),
        const TaskListsCompanion(id: Value('work')),
      ]);
      await h.add(
        'Übung vorbereiten',
        lists: {'work'},
        more: const TasksCompanion(
          priority: Value(3),
          due: Value('2026-12-20'),
        ),
      );
      await h.add(
        'Beet umgraben',
        lists: {'beds'},
        more: const TasksCompanion(
          notes: Value('Vorher Spaten für die Übung holen'),
          plannedStart: Value('2026-12-29'),
        ),
      );
      await h.add('Lesen', lists: {'home'});
    });

    test('combines its parts', () async {
      expect(titles(const Filter(lists: {'home'})), {'Beet umgraben', 'Lesen'});
      expect(titles(const Filter(priority: 2)), {'Übung vorbereiten'});
      expect(titles(const Filter(when: When.overdue)), {'Übung vorbereiten'});
      expect(titles(const Filter(when: When.undated)), {'Lesen'});
      expect(titles(const Filter(when: When.week)), {
        'Übung vorbereiten',
        'Beet umgraben',
      });
      expect(titles(const Filter(when: When.dated, lists: {'garden'})), {
        'Beet umgraben',
      });
      expect(titles(const Filter(targets: true)), isEmpty);
    });

    test('searches title and description', () async {
      expect(titles(const Filter(text: 'übung')), hasLength(2));
      expect(titles(const Filter(text: 'spaten beet')), {'Beet umgraben'});
      expect(titles(const Filter(text: 'spaten lesen')), isEmpty);
      int? rank(String title) =>
          const Filter(text: 'übung')
              .rank(h.tree.tasks.firstWhere((t) => t.title == title));
      expect(rank('Übung vorbereiten')! < rank('Beet umgraben')!, isTrue);
    });

    test('closed tasks and storage', () async {
      final read = h.tree.tasks.firstWhere((t) => t.title == 'Lesen');
      await h.tasks.close(read);
      await h.settled();
      expect(titles(const Filter(open: false)), {'Lesen'});
      expect(titles(const Filter(open: null)), hasLength(3));
      const f = Filter(
        text: 'a "b"',
        lists: {'x', 'y'},
        priority: 2,
        when: When.week,
        targets: true,
        open: null,
      );
      expect(Filter.decode(f.encode()).encode(), f.encode());
      expect(Filter.decode('{"when":"later"}').when, When.any);
      expect(Filter.decode(const Filter().encode()).open, isTrue);
    });
  });

  test('view options keep what older versions stored', () {
    final o = ViewOptions.decode('date,sub', SortMode.manual);
    expect((o.sort, o.subtasks, o.dense), (SortMode.date, true, false));
    final next = o.toggle('sub').toggle('-due');
    expect(next.encode(), 'date,-due');
    expect(next.shows(Field.due), isFalse);
    expect(ViewOptions.decode(null, SortMode.manual).sort, SortMode.manual);
  });

  test('duplicates everything next to the original', () async {
    final parent = await h.add('Projekt');
    final id = await h.add(
      'Einkauf',
      parent: parent,
      more: const TasksCompanion(
        due: Value('2026-12-30'),
        estimate: Value(600),
      ),
    );
    final milk = await h.add('Milch', parent: id);
    await h.tasks.close(h.task(milk));
    await h.settled();
    final (copy, change) = await h.tasks.duplicate(h.task(id));
    await h.settled();
    final t = h.task(copy);
    expect((t.parentId, t.due, t.estimate), (parent, '2026-12-30', 600));
    final part = h.tree.childrenOf(t).single;
    expect((part.title, part.status), ('Milch', Status.open));
    await change.undo();
    await h.settled();
    expect(h.tree.childrenOf(h.task(parent)), hasLength(1));
  });

  test('closing several closes their common parent', () async {
    final parent = await h.add(
      'Projekt',
      more: const TasksCompanion(autoComplete: Value(true)),
    );
    final parts = [
      for (final s in ['a', 'b']) await h.add(s, parent: parent),
    ];
    final change = await h.tasks.closeAll([for (final p in parts) h.task(p)]);
    await h.settled();
    expect(h.task(parent).status, Status.done);
    await change.undo();
    await h.settled();
    expect(h.tree.tasks.every((t) => t.status == Status.open), isTrue);
  });

  group('template changes', () {
    late String template, part, removed, instance;
    Task child(String title) =>
        h.tree.childrenOf(h.task(instance)).firstWhere((t) => t.title == title);

    setUp(() async {
      template = await h.add(
        'Putzen',
        more: const TasksCompanion(
          isTemplate: Value(true),
          rrule: Value('FREQ=WEEKLY'),
          repeatFrom: Value('2026-12-21'),
          due: Value('+3'),
        ),
      );
      const child = TasksCompanion(isTemplate: Value(true));
      part = await h.add('Bad', parent: template, more: child);
      removed = await h.add('Keller', parent: template, more: child);
      await h.repeat();
      instance = h.tree.tasks.firstWhere((t) => t.templateId == template).id;
    });

    Future<int> transfer() async {
      await h.settled();
      final rows = await h.container
          .read(recurrence)
          .outdated(h.tree, h.task(template));
      await h.store.writeRows(rows);
      await h.settled();
      return rows.length;
    }

    test('reach open instances', () async {
      expect(await transfer(), 0, reason: 'nothing changed');
      await h.tasks.update(
        h.task(template),
        const TasksCompanion(title: Value('Großputz'), due: Value('+5T18:00')),
      );
      await h.tasks.update(
        h.task(part),
        const TasksCompanion(title: Value('Badezimmer')),
      );
      await h.tasks.delete(h.task(removed));
      await h.add(
        'Küche',
        parent: template,
        more: const TasksCompanion(isTemplate: Value(true)),
      );
      await transfer();
      final t = h.task(instance);
      expect((t.title, t.due), ('Großputz', '2026-12-26T18:00'));
      expect((t.isTemplate, t.rrule), (false, null));
      expect(
        {for (final c in h.tree.childrenOf(t)) (c.title, c.isTemplate)},
        {('Badezimmer', false), ('Küche', false)},
      );
      expect(await transfer(), 0, reason: 'only once');
    });

    test('leave alone what was changed on the instance later', () async {
      await h.tasks.update(
        h.task(template),
        const TasksCompanion(title: Value('Großputz'), priority: Value(2)),
      );
      await h.tasks.update(
        h.task(instance),
        const TasksCompanion(title: Value('Nur kurz')),
      );
      await h.tasks.delete(child('Bad'));
      await transfer();
      final t = h.task(instance);
      expect((t.title, t.priority), ('Nur kurz', 2));
      expect(h.tree.childrenOf(t).single.title, 'Keller');
    });

    test('are logged with source and device', () async {
      await h.container
          .read(recurrence)
          .create(h.tree, h.task(template), '2026-12-24T10:00');
      h.container.listen(triggersProvider(template), (_, _) {});
      final log = await h.container.read(triggersProvider(template).future);
      expect(log.map((t) => t.source), [Source.hand, Source.schedule]);
      expect(log.map((t) => t.device).toSet(), {h.store.clock.device});
    });
  });

  test('old closed tasks are found and loaded again', () async {
    final id = await h.add('Uralt');
    await h.store.write([
      TasksCompanion(
        id: Value(id),
        status: const Value(Status.done),
        closedAt: Value(DateTime(2020).millisecondsSinceEpoch),
      ),
    ]);
    await h.settled();
    expect(h.tree.byId[id], isNull);
    h.container.listen(wholeTreeProvider, (_, _) {});
    final all = (await h.container.read(wholeTreeProvider.future)).tasks;
    h.container.read(historyProvider.notifier).reach(all.single.closedAt!);
    await h.settled();
    expect(h.task(id).title, 'Uralt');
  });
}
