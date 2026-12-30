import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/quick_tasks.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/tree.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late Harness h;
  setUp(() async => h = await Harness.create());

  test('subtasks nest five levels deep and move with their parent', () async {
    final ids = <String>[];
    for (var i = 0; i < 5; i++) {
      ids.add(await h.add('$i', parent: ids.lastOrNull));
    }
    expect(h.tree.ancestorsOf(h.task(ids.last)).length, 4);
    expect(h.tasks.canMove(h.task(ids.first), h.task(ids.last)), false);
    await h.tasks.setParents(h.task(ids[2]), const []);
    await h.settled();
    expect(h.tree.subtreeOf(h.task(ids[2])).length, 3);
    expect(h.tree.parentOf(h.task(ids[2])), null);
  });

  group('several parents', () {
    late String a, b, both, own;
    setUp(() async {
      a = await h.add('a');
      b = await h.add('b');
      both = await h.add('both');
      own = await h.add('own', parent: both);
      await h.tasks.setParents(h.task(both), [h.task(a), h.task(b)]);
      await h.settled();
    });
    bool open(String id) => h.task(id).status == Status.open;

    test('a part appears below each, and still in lists', () async {
      expect(h.tree.childrenOf(h.task(a)).single.id, both);
      expect(h.tree.childrenOf(h.task(b)).single.id, both);
      expect(h.tree.parentsOf(h.task(both)).map((p) => p.id), [a, b]);
      expect(h.tree.ancestorsOf(h.task(own)).length, 3);
      expect(h.tree.isListed(h.task(both)), true);
      expect(h.tree.isListed(h.task(own)), false, reason: 'typed below it');
      expect(h.tasks.canMove(h.task(a), h.task(own)), false);
    });

    test('only the last open parent closes it', () async {
      expect(h.tasks.openBelow([h.task(a)]), isEmpty);
      expect(h.tasks.openBelow([h.task(a), h.task(b)]).length, 2);
      await h.tasks.close(h.task(a), withSubtasks: true);
      await h.settled();
      expect(open(both), true);
      expect(h.tree.childrenOf(h.task(a)).single.id, both);
      final change = await h.tasks.close(h.task(b), withSubtasks: true);
      await h.settled();
      expect([open(both), open(own)], [false, false]);
      await change.undo();
      await h.settled();
      expect([open(b), open(both), open(own)], [true, true, true]);
    });

    test('reopening needs one open parent', () async {
      await h.tasks.close(h.task(a));
      await h.tasks.close(h.task(both), withSubtasks: true);
      await h.settled();
      await h.tasks.reopen(h.task(own));
      await h.settled();
      expect([open(a), open(b), open(both)], [false, true, true]);
      await h.tasks.closeAll([h.task(b), h.task(both)], withSubtasks: true);
      await h.settled();
      await h.tasks.reopen(h.task(both));
      await h.settled();
      expect([open(a), open(b), open(own)], [true, true, false]);
    });

    test('deleting one parent leaves the part to the other', () async {
      await h.tasks.delete(h.task(a));
      await h.settled();
      expect(h.tree.parentOf(h.task(both))!.id, b);
      await h.tasks.delete(h.task(b));
      await h.settled();
      expect(h.tree.byId, isEmpty);
    });

    test('copies keep the inner relations', () async {
      final root = await h.add('root');
      await h.tasks.addParts(h.task(root), [h.task(a), h.task(b)]);
      await h.settled();
      final (id, _) = await h.tasks.duplicate(h.task(root));
      await h.settled();
      final copies = h.tree.subtreeOf(h.task(id)).toList();
      expect(copies.length, 5);
      final copy = copies.singleWhere((t) => t.title == 'both');
      expect(h.tree.parentsOf(copy).map((p) => p.title), {'a', 'b'});
      expect(h.tree.parentsOf(copy).any((p) => p.id == a), false);
    });

    test('loops over several parents are cut', () async {
      await h.store.write([TaskActions.parent(a, own)]);
      await h.settled();
      expect(h.tree.subtreeOf(h.task(b)).length, lessThanOrEqualTo(4));
      expect(h.tree.childrenOf(null), isNotEmpty);
    });
  });

  test('existing tasks join a list or move there', () async {
    await h.store.write([
      for (final id in ['x', 'y'])
        TaskListsCompanion(id: Value(id), name: Value(id)),
    ]);
    await h.settled();
    final a = await h.add('a', lists: {'x'});
    final part = await h.add('part', parent: a);
    final b = await h.add('b', lists: {'x'});
    Set<String> lists(String id) => h.tree.listsOf(h.task(id));
    await h.tasks.addToList('y', [h.task(a), h.task(part)], move: false);
    await h.tasks.addToList('y', [h.task(b)], move: true);
    await h.settled();
    expect(lists(a), {'x', 'y'});
    expect(lists(part), {'x', 'y'});
    expect(lists(b), {'y'});
  });

  test('the defaults of a list fill in new tasks', () async {
    await h.store.write([
      const TaskListsCompanion(id: Value('x'), name: Value('Einkauf')),
    ]);
    await h.settled();
    TaskList list() => h.tree.lists.single;
    final id = await h.tasks.defaultsOf(list());
    await h.settled();
    expect(await h.tasks.defaultsOf(list()), id, reason: 'only one');
    expect(h.tree.templates, isEmpty, reason: 'not offered');
    await h.tasks.update(
      h.task(id),
      withXp(3).copyWith(priority: const Value(2)),
    );
    await h.settled();
    final lines = h.container.read(quickLines);
    final added = await lines.add('Milch', listId: 'x');
    final other = await lines.add('Brot');
    await h.settled();
    final milk = h.task(added!.id!);
    expect((milk.priority, milk.xp, milk.title), (2, 3, 'Milch'));
    expect(h.tree.listsOf(milk), {'x'});
    expect(h.task(other!.id!).priority, 0);
    await h.tasks.deleteList(list());
    await h.settled();
    expect(h.tree.byId.containsKey(id), false);
  });

  test('sublists take over the defaults above them', () async {
    await h.store.write([
      for (final (id, parent) in const [('x', null), ('y', 'x'), ('z', 'y')])
        TaskListsCompanion(
          id: Value(id),
          name: Value(id),
          parentId: Value(parent),
        ),
      const AccountsCompanion(id: Value('s'), kind: Value(AccountKind.skill)),
    ]);
    await h.settled();
    TaskList list(String id) => h.tree.lists.firstWhere((l) => l.id == id);
    final lines = h.container.read(quickLines);
    Future<(int, int, String)> added(String listId) async {
      final task = await lines.add('t', listId: listId);
      await h.settled();
      final t = h.task(task!.id!);
      expect(h.tree.listsOf(t), {listId});
      return (
        t.priority,
        t.xp,
        [for (final y in h.tree.yieldsOf(t.id)) y.account].join(' '),
      );
    }

    final top = await h.tasks.defaultsOf(list('x'));
    await h.store.write([
      withXp(3).copyWith(id: Value(top), priority: const Value(2)),
      Ledger.gives(top, 's'),
    ]);
    await h.settled();
    expect(await added('z'), (2, 3, 's'));
    expect(h.tree.ownDefaultsOf('z'), isNull);

    final own = await h.tasks.defaultsOf(list('y'));
    await h.settled();
    expect(own, isNot(top));
    expect(h.tree.listWithDefaults(own)!.id, 'y');
    expect(h.tree.templates, isEmpty, reason: 'not offered');
    expect(h.task(own).label, 'Vorgaben: y');
    expect(await added('y'), (2, 3, 's'), reason: 'starts as a copy');
    await h.tasks.update(h.task(own), withXp(7));
    await h.settled();
    expect(await added('z'), (2, 7, 's'), reason: 'the nearest one');
    expect(await added('x'), (2, 3, 's'));

    await h.tasks.removeDefaults(list('y'));
    await h.settled();
    expect(await added('y'), (2, 3, 's'));
    // Nothing to remove, those above stay.
    await h.tasks.removeDefaults(list('z'));
    await h.settled();
    expect(await added('z'), (2, 3, 's'));

    await h.store.write([
      const TaskListsCompanion(id: Value('x'), parentId: Value('z')),
      TasksCompanion(id: Value(top), deleted: const Value(true)),
    ]);
    await h.settled();
    expect(h.tree.defaultsOf('y'), isNull, reason: 'a loop ends');
  });

  test('a loop made by two devices is cut the same way everywhere', () async {
    final a = await h.add('a');
    final b = await h.add('b', parent: a);
    await h.tasks.update(h.task(a), TasksCompanion(parentId: Value(b)));
    await h.settled();
    expect(h.tree.parentOf(h.task(a)), null, reason: 'smaller id');
    expect(h.tree.parentOf(h.task(b))!.id, a);
    expect(h.tree.subtreeOf(h.task(a)).length, 2);
  });

  test(
    'closing the last subtask closes automatic parents, undo reopens all',
    () async {
      const auto = TasksCompanion(autoComplete: Value(true));
      final root = await h.add('root', more: auto);
      final mid = await h.add('mid', parent: root, more: auto);
      final leaf = await h.add('leaf', parent: mid);
      final change = await h.tasks.close(h.task(leaf));
      await h.settled();
      expect([root, mid, leaf].map((i) => h.task(i).status).toSet(), {
        Status.done,
      });
      await change.undo();
      await h.settled();
      expect([root, mid, leaf].map((i) => h.task(i).status).toSet(), {
        Status.open,
      });
      await h.tasks.close(h.task(leaf));
      await h.settled();
      await h.tasks.reopen(h.task(leaf));
      await h.settled();
      expect(h.task(root).status, Status.open);
    },
  );

  test('tasks without automatic closing stay open', () async {
    final root = await h.add('root');
    final leaf = await h.add('leaf', parent: root);
    await h.tasks.close(h.task(leaf));
    await h.settled();
    expect(h.task(root).status, Status.open);
    expect(h.tree.progressOf(h.task(root)), 1);
  });

  test('reopening a finished automatic task does not close it again', () async {
    final root = await h.add(
      'root',
      more: const TasksCompanion(autoComplete: Value(true)),
    );
    final leaf = await h.add('leaf', parent: root);
    await h.tasks.close(h.task(leaf));
    await h.settled();
    await h.tasks.reopen(h.task(root));
    await h.settled();
    await h.tasks.settle();
    await h.settled();
    expect(h.task(root).status, Status.open);
  });

  test('lists are inherited, a task can be in several', () async {
    await h.store.write([
      for (final id in ['x', 'y', 'z']) TaskListsCompanion(id: Value(id)),
    ]);
    await h.settled();
    final id = await h.add('a', lists: {'x', 'y'});
    final child = await h.add('b', parent: id);
    expect(h.tree.listsOf(h.task(child)), {'x', 'y'});
    await h.tasks.setLists(h.task(id), {'y', 'z'});
    await h.settled();
    expect(h.tree.listsOf(h.task(child)), {'y', 'z'});
  });

  test('deleting takes subtasks along, undo brings them back', () async {
    final id = await h.add('a');
    await h.add('b', parent: id);
    final change = await h.tasks.delete(h.task(id));
    await h.settled();
    expect(h.tree.tasks, isEmpty);
    await change.undo();
    await h.settled();
    expect(h.tree.tasks.length, 2);
  });

  test('deleting a list keeps its tasks and moves sublists up', () async {
    await h.store.write([
      const TaskListsCompanion(id: Value('p'), name: Value('P')),
      const TaskListsCompanion(id: Value('c'), parentId: Value('p')),
      const TaskListsCompanion(id: Value('d'), parentId: Value('c')),
    ]);
    final id = await h.add('a', lists: {'c'});
    await h.settled();
    List<TaskList> lists() => h.tree.lists;
    expect(
      [for (final (l, d) in flattenLists(lists())) '${l.id}$d'],
      [
        'p0', 'c1', 'd2', //
      ],
    );
    await h.tasks.deleteList(lists().firstWhere((l) => l.id == 'c'));
    await h.settled();
    expect(
      [for (final (l, d) in flattenLists(lists())) '${l.id}$d'],
      ['p0', 'd1'],
    );
    expect(h.tree.listsOf(h.task(id)), isEmpty);
  });

  test(
    'today shows planned, due and overdue, but nothing before its start',
    () async {
      final today = h.tree.today;
      Future<bool> shown(TasksCompanion c) async =>
          h.tree.isToday(h.task(await h.add('t', more: c)));
      expect(await shown(TasksCompanion(due: Value(today))), true);
      expect(
        await shown(TasksCompanion(plannedStart: Value('${today}T08:00'))),
        true,
      );
      expect(await shown(const TasksCompanion(due: Value('2020-01-01'))), true);
      expect(
        await shown(const TasksCompanion(due: Value('2099-01-01'))),
        false,
      );
      expect(await shown(const TasksCompanion()), false);
      expect(
        await shown(
          TasksCompanion(due: Value(today), start: const Value('2099-01-01')),
        ),
        false,
      );
    },
  );

  test('manual order survives and sorts between neighbours', () async {
    final ids = [
      for (final t in 'abc'.split('')) await h.add(t, lists: {'l'}),
    ];
    double at(String id) => h.tree.positionOf(h.task(id), 'l');
    await h.tasks.reorder(
      h.task(ids[2]),
      before: at(ids[0]),
      after: at(ids[1]),
      listId: 'l',
    );
    await h.settled();
    final sorted = h.tree.tasks.toList()
      ..sort(h.tree.comparator(SortMode.manual, 'l'));
    expect(sorted.map((t) => t.title).join(), 'acb');
  });
}
