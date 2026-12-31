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
    final parent = tree.byId[task.parentId.value];
    final profile = switch (parent) {
      final parent? => tree.profileOf(parent),
      null when task.profile.present => task.profile.value,
      null => ref.read(profileProvider),
    };
    // A part is worth half of the whole.
    final xp = task.xp.present
        ? const TasksCompanion()
        : withXp(
            parent == null
                ? ref.read(defaultXpProvider(profile))
                : parent.fullXp / 2,
          );
    final change = await store.write(auto: auto, [
      task.copyWith(
        id: Value(own),
        sort: Value(sort),
        since: Value(now),
        profile: Value(profile),
        xp: xp.xp.present ? xp.xp : null,
        xpPart: xp.xp.present ? xp.xpPart : null,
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

  static TaskParentsCompanion parent(
    String taskId,
    String parentId, {
    bool deleted = false,
  }) => TaskParentsCompanion(
    id: Value('$taskId:$parentId'),
    taskId: Value(taskId),
    parentId: Value(parentId),
    deleted: Value(deleted),
  );

  /// Makes [next] the parents of [t], the first one leads. Only what changes.
  static List<Insertable> _parented(
    Task t,
    List<String> old,
    List<String> next,
  ) => [
    TasksCompanion(id: Value(t.id), parentId: Value(next.firstOrNull)),
    for (final p in next.skip(1)) parent(t.id, p),
    for (final p in old)
      if (!next.skip(1).contains(p)) parent(t.id, p, deleted: true),
  ];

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
  }) {
    final all = tree.subtreeOf(root).toList();
    final ids = {for (final t in all) t.id: idOf(t)};
    return [
      for (final (t, own) in all.map((t) => (t, more(t)))) ...[
        own.copyWith(
          id: Value(idOf(t)),
          title: own.title.present ? null : Value(t.title),
          notes: Value(t.notes),
          profile: Value(tree.profileOf(t)),
          parentId: Value(
            t.id == root.id
                ? null
                : ids[tree
                      .parentsOf(t)
                      .firstWhere((p) => ids.containsKey(p.id))
                      .id],
          ),
          listed: Value(t.id != root.id && t.listed),
          sort: Value(t.id == root.id ? sort ?? t.sort : t.sort),
          priority: Value(t.priority),
          start: Value(when(t.start)),
          plannedStart: Value(when(t.plannedStart)),
          plannedEnd: Value(when(t.plannedEnd)),
          due: Value(when(t.due)),
          autoComplete: Value(t.autoComplete),
          countExternal: Value(t.countExternal),
          xp: Value(t.xp),
          xpPart: Value(t.xpPart),
          estimate: Value(t.estimate),
          pays: Value(t.pays),
        ),
        for (final p in tree.assignedTo(t))
          involve(idOf(t), p, assigned: const Value(true)),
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
        if (t.id != root.id)
          for (final p
              in tree.parentsOf(t).map((p) => ids[p.id]).nonNulls.skip(1))
            parent(idOf(t), p),
      ],
    ];
  }

  static String? _unchanged(String? when) => when;

  /// What a person has to do with a shared task.
  static InvolvementsCompanion involve(
    String taskId,
    String person, {
    Value<bool> assigned = const Value.absent(),
    Value<int?> doneAt = const Value.absent(),
  }) => InvolvementsCompanion(
    id: Value('$taskId:$person'),
    taskId: Value(taskId),
    personId: Value(person),
    assigned: assigned,
    doneAt: doneAt,
    deleted: const Value(false),
  );

  /// Makes [people] the only ones that each of [tasks] is up to.
  Future<Change> assign(Iterable<Task> tasks, Set<String> people) =>
      store.write([
        for (final t in tasks)
          for (final p in tree.peopleFor(t))
            if (people.contains(p.id) != tree.assignedTo(t).contains(p.id))
              involve(t.id, p.id, assigned: Value(people.contains(p.id))),
      ]);

  /// Says who has closed [t]. Whoever gets something for it notices.
  Future<Change> setDoers(Task t, Set<String> people) => store.write([
    for (final p in tree.peopleFor(t))
      if (people.contains(p.id) != tree.doersOf(t).contains(p.id))
        involve(
          t.id,
          p.id,
          doneAt: Value(people.contains(p.id) ? t.closedAt ?? now : null),
        ),
  ]);

  /// The same on every device, so copies made on two devices are one.
  static String copyId(String owner, String original) =>
      const Uuid().v5(owner, original);

  Future<Change> update(Task t, TasksCompanion changes) =>
      store.write([changes.copyWith(id: Value(t.id))]);

  /// A second task next to [t] with everything below and attached to it.
  Future<(String, Change)> duplicate(
    Task t, {
    List<Insertable> Function(String id)? attached,
  }) async {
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
        restless: Value(x.restless),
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
      for (final (i, p) in tree.parentsOf(t).indexed)
        i == 0
            ? TasksCompanion(
                id: Value(ids[t.id]!),
                parentId: Value(p.id),
                listed: Value(t.listed),
              )
            : parent(ids[t.id]!, p.id),
      ...?attached?.call(ids[t.id]!),
    ]);
    return (ids[t.id]!, change);
  }

  /// Open tasks below [tasks] that would be left behind when closing them. Parts
  /// of something else that is still open have to stay open anyway.
  List<Task> openBelow(Iterable<Task> tasks) {
    final ids = {for (final t in tasks) t.id};
    return [
      for (final t in tree.onlyIn(tasks, (p) => p.status == Status.open))
        if (t.status == Status.open && !ids.contains(t.id)) t,
    ];
  }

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
      for (final t in tasks) t.id,
      if (withSubtasks) ...openBelow(tasks).map((c) => c.id),
    };
    // Parents that close automatically belong to the same undo step.
    final next = [for (final id in closing) tree.byId[id]!];
    final doers = <String, Set<String>>{
      if (status == Status.done)
        for (final t in next) t.id: {?tree.meIn(t)},
    };
    for (var i = 0; i < next.length; i++) {
      for (final p in tree.parentsOf(next[i])) {
        if (fulfilled(p, closing) && closing.add(p.id)) {
          next.add(p);
          if (status != Status.done) continue;
          doers[p.id] = {
            ...tree.partDoers(p),
            for (final c in tree.childrenOf(p)) ...?doers[c.id],
          };
        }
      }
    }
    final gains = [
      for (final MapEntry(key: id, value: who) in doers.entries)
        if (tree.byId[id] case final t? when tree.earns(t, who))
          ...ledger.ofTask(t),
    ];
    final change = await store.write([
      for (final id in closing)
        TasksCompanion(
          id: Value(id),
          status: Value(status),
          closedAt: Value(now),
        ),
      for (final MapEntry(key: id, value: who) in doers.entries)
        for (final p in who) involve(id, p, doneAt: Value(now)),
      ...gains,
    ]);
    return change..gain = ledger.describe(gains);
  }

  Ledger get ledger => ref.read(ledgerProvider);

  /// Also reopens closed parents, otherwise the task would stay hidden. With
  /// another one that is open, only those are that wait for all their parts.
  /// Everything they brought is taken back.
  Future<Change> reopen(Task t) async {
    final all = {t};
    for (final x in all.toList()) {
      void above(Task x) {
        final parents = tree.parentsOf(x);
        final reachable = parents.any((p) => p.status == Status.open);
        for (final p in parents) {
          if (p.status == Status.open || reachable && !p.autoComplete) continue;
          if (all.add(p)) above(p);
        }
      }

      above(x);
    }
    return store.write([
      ...await ledger.revoke([for (final x in all) x.id]),
      for (final x in all)
        for (final p in tree.doersOf(x))
          involve(x.id, p, doneAt: const Value(null)),
      for (final x in all)
        if (x.status != Status.open)
          TasksCompanion(
            id: Value(x.id),
            status: const Value(Status.open),
            closedAt: const Value(null),
            // It would close again at once.
            autoComplete:
                x.id == t.id && fulfilled(t, const {}, reopening: true)
                ? const Value(false)
                : const Value.absent(),
          ),
    ]);
  }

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
      final t = tree.byId[id]!, parts = tree.partDoers(t);
      final who = parts.isEmpty ? {?tree.meIn(t)} : parts;
      _settled[id] = await store.write(auto: true, [
        TasksCompanion(
          id: Value(id),
          status: const Value(Status.done),
          closedAt: Value(now),
        ),
        for (final p in who) involve(id, p, doneAt: Value(now)),
        if (tree.earns(t, who)) ...ledger.ofTask(t),
      ]);
    }
  }

  /// What is also a part of something else stays there.
  Future<Change> delete(Task t) => store.write([
    for (final x in tree.onlyIn([t], (_) => true))
      TasksCompanion(id: Value(x.id), deleted: const Value(true)),
  ]);

  bool canMove(Task t, Task? parent) =>
      parent == null ||
      parent.isTemplate == t.isTemplate &&
          !tree.subtreeOf(t).any((x) => x.id == parent.id);

  /// Makes [parents] the only ones of [t]. The first one it had stays first. A
  /// task that becomes a part of something is still shown where it was.
  Future<Change> setParents(Task t, Iterable<Task> parents) =>
      store.write(_reparented(t, parents, _last));

  /// Adds existing [tasks] below [parent], in this order.
  Future<Change> addParts(Task parent, Iterable<Task> tasks) => store.write([
    for (final (i, t) in tasks.indexed)
      ..._reparented(t, [...tree.parentsOf(t), parent], _last + i),
  ]);

  List<Insertable> _reparented(Task t, Iterable<Task> parents, double sort) {
    assert(parents.every((p) => canMove(t, p)));
    final old = [for (final p in tree.parentsOf(t)) p.id];
    final next = {for (final p in parents) p.id};
    final added = next.difference({...old});
    final ordered = [...old.where(next.contains), ...added];
    if (added.isEmpty && ordered.length == old.length) return const [];
    return [
      ..._parented(t, old, ordered),
      TasksCompanion(
        id: Value(t.id),
        profile: Value(tree.profileOf(tree.byId[ordered.firstOrNull] ?? t)),
        listed: old.isEmpty ? const Value(true) : const Value.absent(),
        sort: added.isEmpty ? const Value.absent() : Value(sort),
      ),
    ];
  }

  /// Open instances go with their template. Subtasks leave their parents, and
  /// parts of something that stays are left behind.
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
      ..._inProfile(moving.map((id) => tree.byId[id]).nonNulls, profile),
    ]);
  }

  /// The parts carry the profile as well, in case their parent is not loaded.
  Iterable<Insertable> _inProfile(Iterable<Task> tasks, String profile) {
    final moving = tree.onlyIn(tasks, (_) => true);
    List<Insertable> keep(Task t, bool Function(Task parent) stays) {
      final old = tree.parentsOf(t), next = old.where(stays);
      return next.isNotEmpty && next.length == old.length
          ? const []
          : _parented(
              t,
              [for (final p in old) p.id],
              [for (final p in next) p.id],
            );
    }

    return [
      for (final t in moving) ...[
        TasksCompanion(id: Value(t.id), profile: Value(profile)),
        ...keep(t, moving.contains),
        for (final c in tree.childrenOf(t))
          if (!moving.contains(c)) ...keep(c, (p) => !moving.contains(p)),
      ],
    ];
  }

  Future<Change> setLists(Task t, Set<String> lists) {
    final old = {for (final e in tree.entriesOf(t)) e.listId};
    return store.write([
      for (final l in lists.difference(old)) entry(t.id, l, sort: _last),
      for (final l in old.difference(lists)) entry(t.id, l, deleted: true),
    ]);
  }

  /// Puts [tasks] into the list, in this order. They stay in their other lists
  /// unless they [move].
  Future<Change> addToList(
    String listId,
    Iterable<Task> tasks, {
    required bool move,
  }) => store.write([
    for (final (i, t) in tasks.indexed) ...[
      entry(t.id, listId, sort: _last + i),
      if (move)
        for (final e in tree.entriesOf(t).where((e) => e.listId != listId))
          entry(t.id, e.listId, deleted: true)
      // An own list replaces those of the parents.
      else if (tree.entriesOf(t).isEmpty)
        for (final l in tree.listsOf(t)) entry(t.id, l, sort: t.sort),
    ],
  ]);

  Future<Change> setTags(String owner, Set<String> tags) =>
      store.write(retag(owner, tree.tagsOn(owner), tags));

  /// Finds a tag by its name or creates it. With [space] it is one that all
  /// others there know as well.
  Future<String> tagNamed(
    String name, {
    required List<int> colors,
    String? space,
  }) async {
    if (!tree.pays.containsKey(space)) space = null;
    for (final t in tree.tags.values) {
      final where = tree.pays.containsKey(t.space) ? t.space : null;
      if (where == space && t.name.toLowerCase() == name.toLowerCase()) {
        return t.id;
      }
    }
    final used = {for (final t in tree.tags.values) t.color};
    final id = newId();
    await store.write([
      TagsCompanion(
        id: Value(id),
        name: Value(name),
        space: Value.absentIfNull(space),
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

  /// The template with the own defaults of [list], created if there is none.
  /// It starts with what the list took over from those above it.
  Future<String> defaultsOf(TaskList list) async {
    if (tree.ownDefaultsOf(list.id) case final t?) return t.id;
    final label = Value('Vorgaben: ${list.name}');
    List<Insertable> assign(String id) => [
      TaskListsCompanion(id: Value(list.id), defaultsId: Value(id)),
    ];
    final (id, _) = switch (tree.defaultsOf(list.id)) {
      final inherited? => await duplicate(
        inherited,
        attached: (id) => [
          TasksCompanion(id: Value(id), label: label),
          ...assign(id),
        ],
      ),
      null => await addTemplate(
        TasksCompanion(label: label, profile: Value(list.profile)),
        attached: assign,
      ),
    };
    return id;
  }

  /// A new template. It starts with what the standard task fills in, except
  /// for its lists.
  Future<(String, Change)> addTemplate(
    TasksCompanion template, {
    Set<String> lists = const {},
    List<Insertable> Function(String id)? attached,
  }) {
    final profile = template.profile.present
        ? tree.home(template.profile.value)
        : ref.read(profileProvider);
    final standard = tree.standardIn(profile);
    final own = template.copyWith(
      label: template.label.present ? null : const Value(''),
      isTemplate: const Value(true),
      profile: Value(profile),
    );
    if (standard == null) return add(own, lists: lists, attached: attached);
    return duplicate(
      standard,
      attached: (id) => [
        own.copyWith(id: Value(id)),
        for (final e in tree.entriesOf(standard))
          if (!lists.contains(e.listId)) entry(id, e.listId, deleted: true),
        for (final l in lists) entry(id, l, sort: _last),
        for (final y in tree.yieldsOf(standard.id))
          if (!tree.within(profile).shows(tree.accounts[y.account]!.profiles))
            Ledger.gives(id, y.account, deleted: true),
        ...?attached?.call(id),
      ],
    );
  }

  /// The standard task of [profile], created if there is none. It starts with
  /// what counted there so far.
  Future<String> standardOf(String profile) async {
    if (tree.ownStandardOf(profile) case final t?) return t.id;
    final name = tree.profiles.firstWhere((p) => p.id == profile).name;
    final (id, _) = await addTemplate(
      TasksCompanion(
        label: Value(
          profile == mainProfile ? 'Standard Task' : 'Standard Task: $name',
        ),
        profile: Value(profile),
      ),
      attached: (id) => [
        ProfilesCompanion(id: Value(profile), defaultsId: Value(id)),
      ],
    );
    return id;
  }

  Future<Change> removeStandard(String profile) => store.write([
    if (tree.ownStandardOf(profile) case final template?) ...[
      ProfilesCompanion(id: Value(profile), defaultsId: const Value(null)),
      ..._gone(template),
    ],
  ]);

  Iterable<Insertable> _gone(Task template) => [
    for (final t in tree.subtreeOf(template))
      TasksCompanion(id: Value(t.id), deleted: const Value(true)),
  ];

  /// What it contained goes to the main profile, only its standard task goes
  /// along. The profile still knows that, in case it comes back.
  Future<Change> deleteProfile(String profile) => store.write([
    ProfilesCompanion(id: Value(profile), deleted: const Value(true)),
    if (tree.ownStandardOf(profile) case final template?) ..._gone(template),
  ]);

  Future<Change> removeDefaults(TaskList list) =>
      store.write(_withoutDefaults(list));

  List<Insertable> _withoutDefaults(TaskList list) => [
    if (tree.ownDefaultsOf(list.id) case final template?) ...[
      TaskListsCompanion(id: Value(list.id), defaultsId: const Value(null)),
      ..._gone(template),
    ],
  ];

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
      ..._inProfile({
        ...tasks,
        for (final id in inside) ?tree.ownDefaultsOf(id),
      }, profile),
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
      ..._withoutDefaults(list),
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
