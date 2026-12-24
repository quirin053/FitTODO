import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  // A Monday.
  const monday = '2027-03-01';
  late Harness h;
  setUp(() async => h = await Harness.create(today: monday));

  Future<String> template({
    String rrule = 'FREQ=DAILY',
    Backlog backlog = Backlog.replace,
    bool afterDone = false,
    TasksCompanion more = const TasksCompanion(),
  }) => h.add(
    'Vorlage',
    more: more.copyWith(
      isTemplate: const Value(true),
      rrule: Value(rrule),
      repeatFrom: const Value(monday),
      backlog: Value(backlog),
      afterDone: Value(afterDone),
    ),
  );

  Map<String, Status> found([Harness? on]) => {
    for (final t
        in (on ?? h).tree.tasks.toList()
          ..sort((a, b) => '${a.occurrence}'.compareTo('${b.occurrence}')))
      if (t.occurrence != null) t.occurrence!.substring(5): t.status,
  };

  Future<void> close(String occurrence, String day) async {
    final t = h.tree.tasks.firstWhere((t) => t.occurrence == occurrence);
    await h.tasks.update(
      t,
      TasksCompanion(
        status: const Value(Status.done),
        closedAt: Value(DateTime.parse('${day}T12:00').millisecondsSinceEpoch),
      ),
    );
    await h.settled();
  }

  test('weekly, start Monday, planned Tuesday, due Friday', () async {
    await template(
      rrule: 'FREQ=WEEKLY',
      more: const TasksCompanion(
        start: Value('+0'),
        plannedStart: Value('+1'),
        due: Value('+4T18:00'),
      ),
    );
    await h.goTo('2027-03-08');
    final t = h.tree.tasks.single;
    expect(
      [t.occurrence, t.start, t.plannedStart, t.due],
      ['2027-03-08', '2027-03-08', '2027-03-09', '2027-03-12T18:00'],
    );
  });

  test('replace: days without the app leave one open instance', () async {
    await template();
    await h.repeat();
    expect(found(), {'03-01': Status.open});
    await h.goTo('2027-03-05');
    expect(found(), {'03-01': Status.missed, '03-05': Status.open});
    await h.repeat();
    expect(found().length, 2, reason: 'running again changes nothing');
  });

  test('keep: nothing new while one is open, then after that day', () async {
    await template(backlog: Backlog.keep);
    await h.repeat();
    await h.goTo('2027-03-04');
    expect(found(), {'03-01': Status.open});
    await close(monday, '2027-03-04');
    await h.repeat();
    expect(found(), {'03-01': Status.done});
    await h.goTo('2027-03-05');
    expect(found(), {'03-01': Status.done, '03-05': Status.open});
  });

  test('stack: every occurrence comes, up to the limit', () async {
    await template(backlog: Backlog.stack);
    await h.goTo('2027-03-04');
    expect(found().keys, ['03-01', '03-02', '03-03', '03-04']);
    expect(found().values.toSet(), {Status.open});
    await h.goTo('2027-12-31');
    expect(found().length, 4 + Recurrence.maxStacked);
    expect(found().containsKey('12-31'), true);
  });

  test('after completion the interval starts anew', () async {
    await template(rrule: 'FREQ=DAILY;INTERVAL=3', afterDone: true);
    await h.goTo('2027-03-10');
    expect(found(), {'03-10': Status.open}, reason: 'rhythm from 1 March');
    await h.goTo('2027-03-12');
    await close('2027-03-10', '2027-03-12');
    await h.goTo('2027-03-14');
    expect(found().length, 1);
    await h.goTo('2027-03-15');
    expect(found(), {'03-10': Status.done, '03-15': Status.open});
  });

  test('pause and skipping leave occurrences out', () async {
    final id = await template(backlog: Backlog.stack);
    await h.repeat();
    final change = await h.container
        .read(recurrence)
        .skip(h.task(id), '2027-03-02');
    await h.goTo('2027-03-03');
    expect(found().keys, ['03-01', '03-03']);
    await change.undo();
    await h.tasks.update(
      h.task(id),
      const TasksCompanion(pausedUntil: Value('2027-03-10')),
    );
    await h.goTo('2027-03-09');
    expect(found().keys, ['03-01', '03-03']);
    expect(
      (await h.container.read(recurrence).ahead(h.task(id))).first,
      '2027-03-10',
    );
    await h.goTo('2027-03-11');
    expect(found().keys, ['03-01', '03-03', '03-10', '03-11']);
  });

  test('a deleted instance does not come back', () async {
    await template();
    await h.repeat();
    await h.tasks.delete(h.tree.tasks.single);
    await h.repeat();
    expect(found(), isEmpty);
    await h.goTo('2027-03-02');
    expect(found().keys, ['03-02']);
  });

  test('copies subtasks, targets and lists', () async {
    final id = await template(
      more: const TasksCompanion(
        autoComplete: Value(true),
        countExternal: Value(true),
      ),
    );
    await h.store.write([const TaskListsCompanion(id: Value('liste'))]);
    await h.tasks.setLists(h.task(id), {'liste'});
    final sub = await h.add(
      'Teil',
      parent: id,
      more: const TasksCompanion(isTemplate: Value(true), due: Value('+2')),
    );
    await h.store.write([
      TargetsCompanion(
        id: const Value('ziel'),
        taskId: Value(sub),
        activityId: const Value('run'),
        metricId: const Value('time'),
        value: const Value(1800),
      ),
    ]);
    await h.repeat();
    final root = h.tree.tasks.firstWhere((t) => t.occurrence != null);
    final child = h.tree.childrenOf(root).single;
    expect((root.autoComplete, root.countExternal), (true, true));
    expect(h.tree.listsOf(child), {'liste'});
    expect((child.title, child.due), ('Teil', '2027-03-03'));
    expect(h.tree.targetsOf(child).single.value, 1800);
  });

  test('two devices create the same instances, a check mark wins', () async {
    await template();
    final other = await Harness.create(today: monday);
    await other.store.apply(await h.store.snapshot());
    await h.repeat();
    await close(monday, monday);
    // The other one was offline and only knows the open instance.
    await other.repeat();
    await other.goTo('2027-03-03');
    expect(found(other), {'03-01': Status.missed, '03-03': Status.open});
    await other.store.apply(await h.store.snapshot());
    await h.store.apply(await other.store.snapshot());
    await h.goTo('2027-03-03');
    await other.repeat();
    const expected = {'03-01': Status.done, '03-03': Status.open};
    expect(found(other), expected);
    expect(found(), expected);
    expect(h.tree.byId.keys.toSet(), other.tree.byId.keys.toSet());
  });

  test('a task turns into a template and becomes its first instance', () async {
    final id = await h.add(
      'Bericht',
      more: const TasksCompanion(
        plannedStart: Value('2027-03-02'),
        due: Value('2027-03-05T12:00'),
      ),
    );
    final sub = await h.add(
      'Entwurf',
      parent: id,
      more: const TasksCompanion(due: Value('2027-03-01')),
    );
    final (template, change) = await h.container
        .read(recurrence)
        .fromTask(
          h.tree,
          h.task(id),
          repeat: const TasksCompanion(rrule: Value('FREQ=WEEKLY')),
        );
    await h.repeat();
    final t = h.task(template);
    expect((t.repeatFrom, t.plannedStart, t.due), (monday, '+1', '+4T12:00'));
    expect(h.tree.childrenOf(t).single.due, '+0');
    expect(h.tree.tasks.length, 2, reason: 'no second instance');
    expect(h.task(id).occurrence, monday);
    expect(h.task(sub).templateId, h.tree.childrenOf(t).single.id);
    await h.goTo('2027-03-08');
    expect(found(), {'03-01': Status.missed, '03-08': Status.open});
    await change.undo();
    await h.settled();
    expect(h.tree.templates, isEmpty);
  });

  test('started by hand it uses the day and keeps the rhythm', () async {
    final id = await template(
      rrule: 'FREQ=WEEKLY',
      more: const TasksCompanion(due: Value('+1')),
    );
    await h.repeat();
    final (task, _) = await h.container
        .read(recurrence)
        .create(h.tree, h.task(id), '2027-03-03T09:15');
    await h.goTo('2027-03-08');
    expect(h.task(task).due, '2027-03-04');
    expect(h.task(task).status, Status.open);
    expect(found().keys, ['03-01', '03-03T09:15', '03-08']);
  });
}
