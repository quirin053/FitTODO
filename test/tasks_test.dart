import 'package:fittodo/data/db.dart';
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
    await h.tasks.move(h.task(ids[2]), null);
    await h.settled();
    expect(h.tree.subtreeOf(h.task(ids[2])).length, 3);
    expect(h.tree.parentOf(h.task(ids[2])), null);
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
