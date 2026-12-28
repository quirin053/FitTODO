import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'db.dart';
import 'ledger.dart';
import 'places.dart';
import 'providers.dart';
import 'store.dart';
import 'tree.dart';

final taskActions = Provider(TaskActions.new);

String newId() => const Uuid().v7();

class TaskActions {
  TaskActions(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);
  Tree get tree => ref.read(treeProvider);
  int get now => DateTime.now().millisecondsSinceEpoch;

  /// Behind all others. Milliseconds leave room between neighbours.
  double get _last => now.toDouble();

  /// Above all others, in every list.
  double get first =>
      [
        _last,
        for (final t in tree.byId.values) ...[
          t.sort,
          for (final e in tree.entriesOf(t)) e.sort,
        ],
      ].reduce(min) -
      1000;

  /// [remind] rings at the planned or due time. With [auto] several devices may
  /// create the task [id] on their own, whatever the user does with it wins.
  Future<(String, Change)> add(
    TasksCompanion task, {
    String? id,
    bool auto = false,
    Set<String> lists = const {},
    bool remind = false,
    List<Insertable> Function(String id)? attached,
  }) async {
    final own = id ?? newId();
    final sort = task.sort.present ? task.sort.value : _last;
    final anchor = [
      (Anchor.plannedStart, task.plannedStart),
      (Anchor.due, task.due),
    ].where((a) => a.$2.present && (a.$2.value?.contains('T') ?? false));
    final change = await store.write(auto: auto, [
      task.copyWith(
        id: Value(own),
        sort: Value(sort),
        since: Value(now),
        profile: Value(switch (tree.byId[task.parentId.value]) {
          final parent? => tree.profileOf(parent),
          null when task.profile.present => task.profile.value,
          null => ref.read(profileProvider),
        }),
        xp: task.xp.present ? null : Value(ref.read(defaultXpProvider)),
      ),
      for (final l in lists) entry(own, l, sort: sort),
      if (remind && anchor.isNotEmpty)
        RemindersCompanion(
          id: Value(copyId(own, 'reminder')),
          taskId: Value(own),
          anchor: Value(anchor.first.$1),
        ),
      ...?attached?.call(own),
    ]);
    return (own, change);
  }

  static ListEntriesCompanion entry(
    String taskId,
    String listId, {
    double? sort,
    bool deleted = false,
  }) => ListEntriesCompanion(
    id: Value('$taskId:$listId'),
    taskId: Value(taskId),
    listId: Value(listId),
    sort: Value.absentIfNull(sort),
    deleted: Value(deleted),
  );

  static TargetsCompanion target(
    String taskId,
    String activityId,
    String metricId,
    double value,
  ) => TargetsCompanion(
    id: Value('$taskId:$activityId:$metricId'),
    taskId: Value(taskId),
    activityId: Value(activityId),
    metricId: Value(metricId),
    value: Value(value),
    deleted: const Value(false),
  );

  static TaggingsCompanion tag(
    String owner,
    String tagId, {
    bool deleted = false,
  }) => TaggingsCompanion(
    id: Value('$owner:$tagId'),
    owner: Value(owner),
    tagId: Value(tagId),
    deleted: Value(deleted),
  );

  /// Makes [next] the only tags of a task, activity, session or entry.
  static List<TaggingsCompanion> retag(
    String owner,
    Set<String> old,
    Set<String> next,
  ) => [
    for (final t in next.difference(old)) tag(owner, t),
    for (final t in old.difference(next)) tag(owner, t, deleted: true),
  ];

  /// Rows for a copy of [root] with everything below and attached to it, the
  /// one of [root] itself first. A title in [more] replaces the original one.
  static List<Insertable> copy(
    Tree tree,
    Task root, {
    required String Function(Task) idOf,
    required TasksCompanion Function(Task) more,
    String? Function(String?) when = _unchanged,
    double? sort,
  }) => [
    for (final (t, own) in tree.subtreeOf(root).map((t) => (t, more(t)))) ...[
      own.copyWith(
        id: Value(idOf(t)),
        title: own.title.present ? null : Value(t.title),
        notes: Value(t.notes),
        profile: Value(tree.profileOf(t)),
        parentId: Value(t.id == root.id ? null : idOf(tree.parentOf(t)!)),
        sort: Value(t.id == root.id ? sort ?? t.sort : t.sort),
        priority: Value(t.priority),
        start: Value(when(t.start)),
        plannedStart: Value(when(t.plannedStart)),
        plannedEnd: Value(when(t.plannedEnd)),
        due: Value(when(t.due)),
        autoComplete: Value(t.autoComplete),
        countExternal: Value(t.countExternal),
        xp: Value(t.xp),
        estimate: Value(t.estimate),
      ),
      for (final e in tree.entriesOf(t))
        entry(idOf(t), e.listId, sort: sort ?? e.sort),
      for (final x in tree.targetsOf(t))
        target(idOf(t), x.activityId, x.metricId, x.value),
      for (final r in tree.remindersOf(t))
        RemindersCompanion(
          id: Value(copyId(idOf(t), r.id)),
          taskId: Value(idOf(t)),
          at: Value(when(r.at)),
          anchor: Value(r.anchor),
          minutes: Value(r.minutes),
          every: Value(r.every),
        ),
      for (final y in tree.yieldsOf(t.id))
        Ledger.gives(idOf(t), y.account, amount: y.amount),
      for (final x in tree.tagsOn(t.id)) tag(idOf(t), x),
    ],
  ];

  static String? _unchanged(String? when) => when;

  /// The same on every device, so copies made on two devices are one.
  static String copyId(String owner, String original) =>
      const Uuid().v5(owner, original);

  Future<Change> update(Task t, TasksCompanion changes) =>
      store.write([changes.copyWith(id: Value(t.id))]);

  /// A second task next to [t] with everything below and attached to it.
  Future<(String, Change)> duplicate(Task t) async {
    final ids = {for (final x in tree.subtreeOf(t)) x.id: newId()};
    final rows = copy(
      tree,
      t,
      idOf: (x) => ids[x.id]!,
      sort: _last,
      more: (x) => TasksCompanion(
        since: Value(now),
        isTemplate: Value(x.isTemplate),
        rrule: Value(x.rrule),
        repeatFrom: Value(x.rrule == null ? null : tree.today),
        afterDone: Value(x.afterDone),
        backlog: Value(x.backlog),
        label: Value(x.label),
      ),
    );
    final change = await store.write([
      ...rows,
      if (t.isTemplate)
        ...await copyPlaces(
          store.db,
          tree,
          t,
          idOf: (x) => ids[x.id]!,
          toTemplate: true,
        ),
      if (tree.parentOf(t) case final p?)
        TasksCompanion(id: Value(ids[t.id]!), parentId: Value(p.id)),
    ]);
    return (ids[t.id]!, change);
  }

  /// Open tasks below [t], which would be left behind when closing it.
  List<Task> openBelow(Task t) =>
      tree.subtreeOf(t).skip(1).where((c) => c.status == Status.open).toList();

  Future<Change> close(
    Task t, {
    Status status = Status.done,
    bool withSubtasks = false,
  }) => closeAll([t], status: status, withSubtasks: withSubtasks);

  Future<Change> closeAll(
    List<Task> tasks, {
    Status status = Status.done,
    bool withSubtasks = false,
  }) async {
    final closing = {
      for (final t in tasks) ...[
        t.id,
        if (withSubtasks) ...openBelow(t).map((c) => c.id),
      ],
    };
    // Parents that close automatically belong to the same undo step.
    for (final t in tasks) {
      for (final p in tree.ancestorsOf(t)) {
        if (!fulfilled(p, closing)) break;
        closing.add(p.id);
      }
    }
    final gains = [
      if (status == Status.done)
        for (final id in closing) ...ledger.ofTask(tree.byId[id]!),
    ];
    final change = await store.write([
      for (final id in closing)
        TasksCompanion(
          id: Value(id),
          status: Value(status),
          closedAt: Value(now),
        ),
      ...gains,
    ]);
    return change..gain = ledger.describe(gains);
  }

  Ledger get ledger => ref.read(ledgerProvider);

  /// Also reopens closed parents, otherwise the task would stay hidden.
  /// Everything they brought is taken back.
  Future<Change> reopen(Task t) async => store.write([
    ...await ledger.revoke([t.id, ...tree.ancestorsOf(t).map((a) => a.id)]),
    for (final x in [t, ...tree.ancestorsOf(t)])
      if (x.status != Status.open)
        TasksCompanion(
          id: Value(x.id),
          status: const Value(Status.open),
          closedAt: const Value(null),
          // It would close again at once.
          autoComplete: x.id == t.id && fulfilled(t, const {}, reopening: true)
              ? const Value(false)
              : const Value.absent(),
        ),
  ]);

  bool fulfilled(Task t, Set<String> closing, {bool reopening = false}) {
    if (!t.autoComplete || t.isTemplate) return false;
    if (t.status != Status.open && !reopening) return false;
    final children = tree.childrenOf(t), targets = tree.targetsOf(t);
    return children.length + targets.length > 0 &&
        children.every(
          (c) => c.status != Status.open || closing.contains(c.id),
        ) &&
        targets.every((x) => tree.targetProgress(x) >= 1);
  }

  /// What [settle] closed since the app was started.
  final _settled = <String, Change>{};

  /// Closes tasks whose last condition was met by tracking or by another
  /// device. Taking back that entry opens them again.
  Future<void> settle() async {
    for (final id in _settled.keys.toList()) {
      final t = tree.byId[id];
      if (t?.status != Status.done) {
        _settled.remove(id);
      } else if (!fulfilled(t!, const {}, reopening: true)) {
        await _settled.remove(id)!.undo();
      }
    }
    final done = [
      for (final t in tree.tasks)
        if (fulfilled(t, const {})) t.id,
    ];
    for (final id in done) {
      _settled[id] = await store.write(auto: true, [
        TasksCompanion(
          id: Value(id),
          status: const Value(Status.done),
          closedAt: Value(now),
        ),
        ...ledger.ofTask(tree.byId[id]!),
      ]);
    }
  }

  Future<Change> delete(Task t) => store.write([
    for (final x in tree.subtreeOf(t))
      TasksCompanion(id: Value(x.id), deleted: const Value(true)),
  ]);

  bool canMove(Task t, Task? parent) =>
      parent == null ||
      parent.isTemplate == t.isTemplate &&
          !tree.subtreeOf(t).any((x) => x.id == parent.id);

  Future<Change> move(Task t, Task? parent) {
    assert(canMove(t, parent));
    return update(
      t,
      TasksCompanion(
        parentId: Value(parent?.id),
        profile: Value(tree.profileOf(parent ?? t)),
        sort: Value(_last),
      ),
    );
  }

  /// Open instances go with their template. Subtasks leave their parent.
  Future<Change> toProfile(Iterable<Task> tasks, String profile) {
    final moving = {
      for (final t in tasks) ...[
        t.id,
        if (t.isTemplate)
          for (final x in tree.tasks)
            if (x.templateId == t.id && x.status == Status.open) x.id,
      ],
    };
    return store.write([
      for (final t in moving.map((id) => tree.byId[id]).nonNulls)
        if (!tree.ancestorsOf(t).any((a) => moving.contains(a.id)))
          ..._inProfile(t, profile),
    ]);
  }

  /// The parts carry the profile as well, in case their parent is not loaded.
  Iterable<TasksCompanion> _inProfile(Task root, String profile) => [
    for (final t in tree.subtreeOf(root))
      TasksCompanion(
        id: Value(t.id),
        profile: Value(profile),
        parentId: t.id == root.id ? const Value(null) : const Value.absent(),
      ),
  ];

  Future<Change> setLists(Task t, Set<String> lists) {
    final old = {for (final e in tree.entriesOf(t)) e.listId};
    return store.write([
      for (final l in lists.difference(old)) entry(t.id, l, sort: _last),
      for (final l in old.difference(lists)) entry(t.id, l, deleted: true),
    ]);
  }

  Future<Change> setTags(String owner, Set<String> tags) =>
      store.write(retag(owner, tree.tagsOn(owner), tags));

  /// Finds a tag by its name or creates it.
  Future<String> tagNamed(String name, {required List<int> colors}) async {
    for (final t in tree.tags.values) {
      if (t.name.toLowerCase() == name.toLowerCase()) return t.id;
    }
    final used = {for (final t in tree.tags.values) t.color};
    final id = newId();
    await store.write([
      TagsCompanion(
        id: Value(id),
        name: Value(name),
        color: Value(
          colors.where((c) => !used.contains(c)).firstOrNull ??
              colors[tree.tags.length % colors.length],
        ),
      ),
    ]);
    return id;
  }

  /// Puts [t] between two neighbours, within a list or among its siblings.
  Future<Change> reorder(
    Task t, {
    required double? before,
    required double? after,
    String? listId,
  }) {
    final sort = switch ((before, after)) {
      (final a?, final b?) => (a + b) / 2,
      (final a?, null) => a + 1000,
      (null, final b?) => b - 1000,
      _ => _last,
    };
    return listId != null && tree.entriesOf(t).any((e) => e.listId == listId)
        ? store.write([entry(t.id, listId, sort: sort)])
        : update(t, TasksCompanion(sort: Value(sort)));
  }

  // Lists

  Future<Change> saveList(TaskListsCompanion list) => store.write([
    list.id.present
        ? list
        : list.copyWith(
            id: Value(newId()),
            profile: Value(ref.read(profileProvider)),
            sort: Value(_last),
          ),
  ]);

  /// Takes along its sublists and every task in them, also closed ones.
  Future<Change> listToProfile(TaskList list, String profile) async {
    final db = store.db, inside = tree.inside(list.id);
    final tasks =
        await (db.select(db.tasks).join([
              innerJoin(
                db.listEntries,
                db.listEntries.taskId.equalsExp(db.tasks.id) &
                    db.listEntries.deleted.not() &
                    db.listEntries.listId.isIn(inside),
              ),
            ])..where(db.tasks.deleted.not() & db.tasks.parentId.isNull()))
            .map((r) => r.readTable(db.tasks))
            .get();
    return store.write([
      for (final id in inside)
        TaskListsCompanion(
          id: Value(id),
          profile: Value(profile),
          parentId: id == list.id ? const Value(null) : const Value.absent(),
          folderId: const Value(null),
        ),
      for (final t in {for (final t in tasks) t.id: t}.values)
        ..._inProfile(t, profile),
    ]);
  }

  /// Sublists move up, tasks stay and lose only the membership.
  Future<Change> deleteList(TaskList list) async {
    final db = store.db;
    final entries = await (db.select(
      db.listEntries,
    )..where((e) => e.listId.equals(list.id) & e.deleted.not())).get();
    return store.write([
      TaskListsCompanion(id: Value(list.id), deleted: const Value(true)),
      for (final l in tree.lists.where((l) => l.parentId == list.id))
        TaskListsCompanion(
          id: Value(l.id),
          parentId: Value(list.parentId),
          folderId: Value(list.folderId),
        ),
      for (final e in entries) entry(e.taskId, e.listId, deleted: true),
    ]);
  }
}
