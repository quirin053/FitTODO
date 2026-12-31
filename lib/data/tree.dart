import '../core/dates.dart';
import '../core/period.dart';
import 'db.dart';
import 'roles.dart';

/// What a task shows besides its title.
enum Field {
  parent('Übergeordneter Task'),
  start('Beginn'),
  planned('Geplant'),
  due('Fällig'),
  estimate('Dauer'),
  targets('Ziele'),
  children('Subtasks'),
  repeat('Wiederholung'),
  marks('Erinnerung, Notiz'),
  lists('Listen'),
  tags('Tags'),
  people('Personen');

  const Field(this.label);
  final String label;
}

/// How a view shows its tasks, stored as "urgency,sub,-due".
class ViewOptions {
  const ViewOptions([this.sort = SortMode.urgency, this.flags = const {}]);

  factory ViewOptions.decode(String? text, SortMode sort) {
    final [first, ...rest] = (text ?? '').split(',');
    return ViewOptions(SortMode.values.asNameMap()[first] ?? sort, {
      ...rest.where((f) => f.isNotEmpty),
    });
  }

  final SortMode sort;
  final Set<String> flags;

  bool get subtasks => flags.contains('sub');
  bool get sublists => flags.contains('lists');
  bool get dense => flags.contains('dense');

  /// New tasks go above all others instead of below them.
  bool get onTop => flags.contains('top');

  /// Closed tasks stay visible for a while.
  bool get closed => flags.contains('closed');
  bool shows(Field f) => !flags.contains('-${f.name}');

  ViewOptions sorted(SortMode sort) => ViewOptions(sort, flags);
  ViewOptions toggle(String flag) => ViewOptions(
    sort,
    flags.contains(flag) ? ({...flags}..remove(flag)) : {...flags, flag},
  );

  String encode() => [sort.name, ...flags].join(',');
}

enum SortMode {
  urgency('Dringlichkeit'),
  date('Termin'),
  manual('Manuell');

  const SortMode(this.label);
  final String label;
}

/// All loaded tasks with everything that is derived from their relations.
///
/// Relations and [byId] know everything. What can be listed ([tasks],
/// [templates], [lists], [ownAccounts]) is limited to [profile], if there is
/// one.
class Tree {
  Tree({
    this.today = '1970-01-01',
    List<Task> tasks = const [],
    List<TaskParent> parents = const [],
    List<ListEntry> entries = const [],
    List<Target> targets = const [],
    List<Reminder> reminders = const [],
    List<Yield> yields = const [],
    List<Account> accounts = const [],
    List<TaskList> lists = const [],
    List<Tag> tags = const [],
    List<Tagging> taggings = const [],
    this.profiles = const [],
    this.breaks = const [],
    this.tracked = const {},
    this.spent = const {},
    List<Person> people = const [],
    List<Involvement> involvements = const [],
    this.pays = const {},
  }) : profile = null,
       roles = const Roles(),
       people = {for (final p in people) p.id: p},
       _involved = {},
       _lists = lists,
       byId = {for (final t in tasks) t.id: t},
       _parents = {},
       _children = {},
       _entries = {},
       _targets = {},
       _reminders = {},
       _yields = {},
       _tags = {},
       tags = {for (final t in tags) t.id: t},
       accounts = {for (final a in accounts) a.id: a} {
    _connect(parents);
    for (final t in tasks) {
      for (final p in parentsOf(t)) {
        (_children[p.id] ??= []).add(t);
      }
      if (parentsOf(t).isEmpty) (_children[null] ??= []).add(t);
    }
    final listProfiles = {for (final l in lists) l.id: home(l.profile)};
    for (final e in entries) {
      // A list of another profile waits until the task comes back.
      if (byId[e.taskId] case final t?
          when listProfiles[e.listId] != profileOf(t)) {
        continue;
      }
      (_entries[e.taskId] ??= []).add(e);
    }
    for (final t in targets) {
      (_targets[t.taskId] ??= []).add(t);
    }
    for (final r in reminders) {
      (_reminders[r.taskId] ??= []).add(r);
    }
    for (final y in yields) {
      if (this.accounts.containsKey(y.account)) {
        (_yields[y.owner] ??= []).add(y);
      }
    }
    for (final i in involvements) {
      if (this.people[i.personId]?.space case final space?
          when space == byId[i.taskId]?.space) {
        (_involved[i.taskId] ??= []).add(i);
      }
    }
    for (final t in taggings) {
      if (this.tags.containsKey(t.tagId)) {
        (_tags[t.owner] ??= {}).add(t.tagId);
      }
    }
  }

  Tree._(Tree other, this.today, this.profile, this.roles)
    : byId = other.byId,
      tracked = other.tracked,
      spent = other.spent,
      _parents = other._parents,
      _children = other._children,
      _entries = other._entries,
      _targets = other._targets,
      _reminders = other._reminders,
      _yields = other._yields,
      _tags = other._tags,
      tags = other.tags,
      accounts = other.accounts,
      profiles = other.profiles,
      breaks = other.breaks,
      people = other.people,
      pays = other.pays,
      _involved = other._involved,
      _lists = other._lists;

  /// The same tasks seen on another day.
  Tree on(String today) => Tree._(this, today, profile, roles);

  /// The same tasks seen from [profile].
  Tree within(String profile) => Tree._(this, today, profile, roles);

  /// The same tasks with what the user has chosen for shared ones.
  Tree as(Roles roles) => Tree._(this, today, profile, roles);

  final String today;
  final String? profile;
  final List<Profile> profiles;
  final Map<String, Task> byId;

  /// Tracked amount per target id, in the base unit.
  final Map<String, double> tracked;

  /// Seconds tracked from a task, by its id.
  final Map<String, double> spent;
  final Map<String, List<Task>> _parents;
  final Map<String?, List<Task>> _children;
  final Map<String, List<ListEntry>> _entries;
  final Map<String, List<Target>> _targets;
  final Map<String, List<Reminder>> _reminders;
  final Map<String, List<Yield>> _yields;
  final Map<String, Set<String>> _tags;

  /// By id, in the order of their names.
  final Map<String, Tag> tags;

  /// Currencies and skills by id, with those that only stand in for others.
  final Map<String, Account> accounts;

  /// Everything that can have a balance.
  late final purses = [
    for (final a in accounts.values)
      if (!a.standIn) a,
  ];
  late final ownAccounts = [
    for (final a in purses)
      if (shows(a.profiles)) a,
  ];

  /// Where the user gets what is booked on account [id], null for nowhere.
  String? purseOf(String id) {
    final a = accounts[id];
    if (a == null || !a.standIn) return a?.id;
    if (roles.purse(id) case final chosen?) {
      return accounts[chosen]?.standIn ?? true ? null : chosen;
    }
    final name = a.name.toLowerCase();
    bool same(Account x) => x.kind == a.kind && x.name.toLowerCase() == name;
    return (within(sharing(a.profiles).first).ownAccounts
                .where(same)
                .firstOrNull ??
            purses.where(same).firstOrNull)
        ?.id;
  }

  // Shared tasks

  /// The present profile, if it is shared.
  String? get sharedProfile => pays.containsKey(profile) ? profile : null;

  final Roles roles;

  /// Everybody in all spaces, by id.
  final Map<String, Person> people;

  /// Who gets what tasks bring, by space.
  final Map<String, Pays> pays;
  final Map<String, List<Involvement>> _involved;

  /// Everybody that has or had to do with [t] itself.
  List<Involvement> involvedIn(Task t) => _involved[t.id] ?? const [];

  /// The people that can have to do with [t], none if it is private. Who has
  /// left is only there if they had to do with it.
  List<Person> peopleFor(Task t) => [
    for (final p in people.values)
      if (p.space == t.space)
        if (p.leftAt == null || involvedIn(t).any((i) => i.personId == p.id)) p,
  ];

  String? meIn(Task t) => switch (roles.me(t.space)) {
    final me? when people[me]?.space == t.space => me,
    _ => null,
  };

  Set<String> assignedTo(Task t) => {
    for (final i in involvedIn(t))
      if (i.assigned) i.personId,
  };

  /// Subtasks are up to those of what they belong to, unless they have others.
  Set<String> assigneesOf(Task t) {
    final own = assignedTo(t);
    if (own.isNotEmpty) return own;
    return {for (final p in parentsOf(t)) ...assigneesOf(p)};
  }

  Set<String> doersOf(Task t) => {
    for (final i in involvedIn(t))
      if (i.doneAt != null) i.personId,
  };

  /// Who made [t] close by itself, that is whoever did a part of it.
  Set<String> partDoers(Task t) => {
    for (final c in childrenOf(t))
      if (c.status == Status.done) ...doersOf(c),
  };

  /// Who did [t], or else whom it is up to.
  Set<String> peopleOn(Task t) {
    final doers = doersOf(t);
    return doers.isEmpty ? assigneesOf(t) : doers;
  }

  /// Whether [t] was or is something of the user, and not of others alone.
  bool isMine(Task t) {
    final me = meIn(t), all = peopleOn(t);
    return me == null || all.isEmpty || all.contains(me);
  }

  /// Whether [t] is up to the user, and not to others alone.
  bool concerns(Task t) {
    final me = meIn(t);
    if (me == null || roles.sees(t.space!)) return true;
    final all = assigneesOf(t);
    return all.isEmpty || all.contains(me);
  }

  Pays paysFor(Task t) => t.pays ?? pays[t.space] ?? Pays.doer;

  /// Whether the user gets what [t] brings once [doers] have closed it.
  bool earns(Task t, Set<String> doers) {
    if (t.space == null || t.space!.startsWith('-')) return true;
    final me = meIn(t);
    if (me == null) return false;
    return switch (paysFor(t)) {
      Pays.everyone => true,
      Pays.doer => doers.contains(me),
      Pays.assigned => switch (assigneesOf(t)) {
        final all when all.isEmpty => doers.contains(me),
        final all => all.contains(me),
      },
    };
  }

  /// Those of all profiles, latest first.
  final List<Break> breaks;

  /// Days off for what is in one of these [profiles].
  List<Rest> restsOf(String profiles) => [
    for (final b in breaks)
      if (sharing(b.profiles).intersection(sharing(profiles)).isNotEmpty)
        (first: b.firstDay, last: b.lastDay),
  ];

  /// Days on which a template rests. The others go on without the user.
  List<Rest> restsFor(Task template) =>
      template.space == null ? excusesFor(template) : const [];

  /// Days on which the user may miss it.
  List<Rest> excusesFor(Task template) =>
      template.restless ? const [] : restsOf(profileOf(template));

  final List<TaskList> _lists;
  late final lists = [
    for (final l in _lists)
      if (_isHere(l.profile)) l,
  ];

  /// What a deleted profile contained goes to the main one.
  String home(String id) => profiles.any((p) => p.id == id) ? id : mainProfile;

  bool _isHere(String id) => profile == null || home(id) == profile;

  /// Subtasks are always in the profile of their topmost first parent.
  String profileOf(Task t) => home((pathOf(t).lastOrNull ?? t).profile);

  bool contains(Task t) => profile == null || profileOf(t) == profile;

  /// Profiles that share something, see [InProfiles].
  Set<String> sharing(String profiles) => {
    for (final id in profiles.split(' ')) home(id),
  };

  bool shows(String profiles) =>
      profile == null || sharing(profiles).contains(profile);

  /// The list and everything below it.
  Set<String> inside(String listId) {
    final result = {listId};
    var size = 0;
    while (size < result.length) {
      size = result.length;
      result.addAll([
        for (final l in lists)
          if (result.contains(l.parentId)) l.id,
      ]);
    }
    return result;
  }

  late final tasks = [
    for (final t in byId.values)
      if (!t.isTemplate && contains(t)) t,
  ];
  late final templates = () {
    final defaults = {
      for (final l in _lists) l.defaultsId,
      for (final p in profiles) p.defaultsId,
    };
    return [
      for (final t in childrenOf(null))
        if (t.isTemplate && contains(t) && !defaults.contains(t.id)) t,
    ];
  }();

  /// The template that a list has for its new tasks, if any. It is offered
  /// nowhere else.
  Task? ownDefaultsOf(String? listId) {
    final template = byId[_list(listId)?.defaultsId];
    return template?.isTemplate ?? false ? template : null;
  }

  /// The template that fills in new tasks of a list: its own, or else that of
  /// the nearest list above it.
  Task? defaultsOf(String? listId) {
    final seen = <String>{};
    for (
      var l = _list(listId);
      // Two devices can make two lists each other's parent.
      l != null && seen.add(l.id);
      l = _list(l.parentId)
    ) {
      if (ownDefaultsOf(l.id) case final own?) return own;
    }
    return null;
  }

  /// The standard task that [profile] has for itself, if any.
  Task? ownStandardOf(String profile) {
    final p = profiles.where((p) => p.id == home(profile)).firstOrNull;
    final template = byId[p?.defaultsId];
    return template?.isTemplate ?? false ? template : null;
  }

  /// The template that fills in new tasks of [profile] wherever no list has
  /// defaults: its own, or else that of the main profile.
  Task? standardIn(String profile) =>
      ownStandardOf(profile) ?? ownStandardOf(mainProfile);

  /// The profile whose standard task this template is.
  Profile? profileWithStandard(String templateId) =>
      profiles.where((p) => p.defaultsId == templateId).firstOrNull;

  /// Whether this template only fills in new tasks and is offered nowhere.
  bool isDefaults(String templateId) =>
      listWithDefaults(templateId) != null ||
      profileWithStandard(templateId) != null;

  TaskList? _list(String? id) => _lists.where((l) => l.id == id).firstOrNull;

  /// The list that this template fills in new tasks for.
  TaskList? listWithDefaults(String templateId) =>
      _lists.where((l) => l.defaultsId == templateId).firstOrNull;

  /// Templates of a list in the order they have there, or those of no list.
  List<Task> templatesIn(String? listId) => [
    for (final t in templates)
      if (listId == null
          ? entriesOf(t).isEmpty
          : entriesOf(t).any((e) => e.listId == listId))
        t,
  ]..sort(comparator(SortMode.manual, listId));

  List<Task> childrenOf(Task? t) =>
      (_children[t?.id] ?? [])..sort((a, b) => a.sort.compareTo(b.sort));
  List<Target> targetsOf(Task t) => _targets[t.id] ?? const [];
  List<Reminder> remindersOf(Task t) => _reminders[t.id] ?? const [];

  /// What the task, activity, goal or tag with this id brings.
  List<Yield> yieldsOf(String owner) => _yields[owner] ?? const [];

  /// Skills that one of these [tags] brings something for.
  Set<String> skillsOf(Iterable<String> tags) => {
    for (final id in tags)
      for (final y in yieldsOf(id))
        if (purseOf(y.account) case final id?
            when accounts[id]!.kind == AccountKind.skill)
          id,
  };

  /// Tags of the task, activity or session with this id. Entries bring their
  /// own, see `Tracked`.
  Set<String> tagsOn(String owner) => _tags[owner] ?? const {};

  /// Subtasks also have the tags of what they belong to.
  Set<String> tagsOf(Task t) => {
    ...tagsOn(t.id),
    for (final p in ancestorsOf(t)) ...tagsOn(p.id),
  };

  /// Two devices can make two tasks each other's parent. All of them cut such
  /// a loop at the smallest id, whose turn comes last here.
  void _connect(List<TaskParent> further) {
    final wanted = <String, List<String>>{
      for (final t in byId.values)
        if (t.parentId case final p?) t.id: [p],
    };
    for (final p in [...further]..sort((a, b) => a.id.compareTo(b.id))) {
      (wanted[p.taskId] ??= []).add(p.parentId);
    }
    for (final id in wanted.keys.toList()..sort((a, b) => b.compareTo(a))) {
      if (!byId.containsKey(id)) continue;
      for (final parent in {...wanted[id]!}.map((p) => byId[p]).nonNulls) {
        if (parent.id == id || ancestorsOf(parent).any((a) => a.id == id)) {
          continue;
        }
        (_parents[id] ??= []).add(parent);
      }
    }
  }

  /// All tasks [t] is a part of. The first one decides about its profile.
  List<Task> parentsOf(Task t) => _parents[t.id] ?? const [];

  Task? parentOf(Task t) => parentsOf(t).firstOrNull;

  /// The first parent, its first parent and so on.
  Iterable<Task> pathOf(Task t) sync* {
    for (var p = parentOf(t); p != null; p = parentOf(p)) {
      yield p;
    }
  }

  /// Everything above [t], the nearest first.
  Iterable<Task> ancestorsOf(Task t) sync* {
    final seen = <String>{}, next = [...parentsOf(t)];
    for (var i = 0; i < next.length; i++) {
      if (!seen.add(next[i].id)) continue;
      yield next[i];
      next.addAll(parentsOf(next[i]));
    }
  }

  /// [t] and everything below it, each task once.
  Iterable<Task> subtreeOf(Task t) => _below(t, {});

  Iterable<Task> _below(Task t, Set<String> seen) sync* {
    if (!seen.add(t.id)) return;
    yield t;
    for (final c in childrenOf(t)) {
      yield* _below(c, seen);
    }
  }

  /// [tasks] and what depends on them alone: parts whose other parents fulfil
  /// [spared] stay out, and so does everything below these.
  Set<Task> onlyIn(Iterable<Task> tasks, bool Function(Task parent) spared) {
    final result = {...tasks};
    var size = 0;
    while (size < result.length) {
      size = result.length;
      for (final t in result.toList()) {
        for (final c in childrenOf(t)) {
          if (parentsOf(c).every((p) => result.contains(p) || !spared(p))) {
            result.add(c);
          }
        }
      }
    }
    return result;
  }

  List<ListEntry> entriesOf(Task t) => _entries[t.id] ?? const [];

  /// Own lists, or else those of the parents.
  Set<String> listsOf(Task t) {
    final own = {for (final e in entriesOf(t)) e.listId};
    if (own.isNotEmpty) return own;
    return {for (final p in parentsOf(t)) ...listsOf(p)};
  }

  /// Whether lists show [t] by itself, even without subtasks.
  bool isListed(Task t) => t.listed || parentsOf(t).isEmpty;

  double targetProgress(Target t) =>
      t.value <= 0 ? 1 : ((tracked[t.id] ?? 0) / t.value).clamp(0, 1);

  /// Share of finished subtasks and targets, null if there are none.
  double? progressOf(Task t) {
    final parts = [
      for (final c in childrenOf(t))
        if (c.status != Status.open) 1.0 else progressOf(c) ?? 0.0,
      for (final target in targetsOf(t)) targetProgress(target),
    ];
    return parts.isEmpty ? null : parts.reduce((a, b) => a + b) / parts.length;
  }

  /// Dates of templates are relative and say nothing about today.
  double urgencyOf(Task t) => t.status != Status.open
      ? 0
      : urgency(t.priority, t.isTemplate ? null : t.due, today);

  bool isStarted(Task t) =>
      t.isTemplate || t.start == null || dayPart(t.start!) <= today;

  bool isToday(Task t) {
    if (t.status != Status.open) return false;
    if (t.inToday) return true;
    if (!isStarted(t) || !concerns(t)) return false;
    return [
      t.plannedStart,
      t.plannedEnd,
      t.due,
      t.occurrence,
    ].any((w) => w != null && dayPart(w) <= today);
  }

  bool isUpcoming(Task t) =>
      t.status == Status.open && nextDate(t) != null && concerns(t);

  bool isOverdue(Task t) =>
      !t.isTemplate &&
      t.status == Status.open &&
      t.due != null &&
      dayPart(t.due!) < today;

  /// The first date that still matters, for sorting and display.
  String? nextDate(Task t) {
    final dates = [
      t.start,
      t.plannedStart,
      t.plannedEnd,
      t.due,
    ].nonNulls.where((w) => dayPart(w) > today || w == t.due).toList()..sort();
    return dates.firstOrNull;
  }

  /// Manual position within a list, or among all tasks.
  double positionOf(Task t, String? listId) =>
      entriesOf(t).where((e) => e.listId == listId).firstOrNull?.sort ?? t.sort;

  int Function(Task, Task) comparator(SortMode mode, [String? listId]) {
    // Sorting compares every task many times.
    final dates = <String, String>{}, scores = <String, double>{};
    String date(Task t) => dates[t.id] ??= nextDate(t) ?? '~';
    double score(Task t) => scores[t.id] ??= urgencyOf(t);
    int byDate(Task a, Task b) => date(a).compareTo(date(b));
    int byUrgency(Task a, Task b) => score(b).compareTo(score(a));
    int byPosition(Task a, Task b) =>
        positionOf(a, listId).compareTo(positionOf(b, listId));
    final order = switch (mode) {
      SortMode.urgency => [byUrgency, byDate, byPosition],
      SortMode.date => [byDate, byUrgency, byPosition],
      SortMode.manual => [byPosition],
    };
    return (a, b) => order
        .map((compare) => compare(a, b))
        .firstWhere((r) => r != 0, orElse: () => a.id.compareTo(b.id));
  }
}

extension on String {
  bool operator <=(String other) => compareTo(other) <= 0;
  bool operator <(String other) => compareTo(other) < 0;
  bool operator >(String other) => compareTo(other) > 0;
}

/// Lists in display order with their depth. Loops from two devices are cut at
/// the smallest id.
List<(TaskList, int)> flattenLists(List<TaskList> lists) {
  final result = <(TaskList, int)>[], seen = <String>{};
  void visit(TaskList l, int depth) {
    if (!seen.add(l.id)) return;
    result.add((l, depth));
    for (final c in lists.where((c) => c.parentId == l.id)) {
      visit(c, depth + 1);
    }
  }

  for (final l in lists) {
    if (!lists.any((p) => p.id == l.parentId)) visit(l, 0);
  }
  for (final l in [...lists]..sort((a, b) => a.id.compareTo(b.id))) {
    visit(l, 0);
  }
  return result;
}
