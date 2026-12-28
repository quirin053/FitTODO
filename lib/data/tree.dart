import '../core/dates.dart';
import 'db.dart';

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
  tags('Tags');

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
    List<ListEntry> entries = const [],
    List<Target> targets = const [],
    List<Reminder> reminders = const [],
    List<Yield> yields = const [],
    List<Account> accounts = const [],
    List<TaskList> lists = const [],
    List<Tag> tags = const [],
    List<Tagging> taggings = const [],
    this.profiles = const [],
    this.tracked = const {},
    this.spent = const {},
  }) : profile = null,
       _lists = lists,
       byId = {for (final t in tasks) t.id: t},
       _children = {},
       _entries = {},
       _targets = {},
       _reminders = {},
       _yields = {},
       _tags = {},
       tags = {for (final t in tags) t.id: t},
       accounts = {for (final a in accounts) a.id: a} {
    for (final t in tasks) {
      (_children[parentOf(t)?.id] ??= []).add(t);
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
    for (final t in taggings) {
      if (this.tags.containsKey(t.tagId)) {
        (_tags[t.owner] ??= {}).add(t.tagId);
      }
    }
  }

  Tree._(Tree other, this.today, this.profile)
    : byId = other.byId,
      tracked = other.tracked,
      spent = other.spent,
      _children = other._children,
      _entries = other._entries,
      _targets = other._targets,
      _reminders = other._reminders,
      _yields = other._yields,
      _tags = other._tags,
      tags = other.tags,
      accounts = other.accounts,
      profiles = other.profiles,
      _lists = other._lists;

  /// The same tasks seen on another day.
  Tree on(String today) => Tree._(this, today, profile);

  /// The same tasks seen from [profile].
  Tree within(String profile) => Tree._(this, today, profile);

  final String today;
  final String? profile;
  final List<Profile> profiles;
  final Map<String, Task> byId;

  /// Tracked amount per target id, in the base unit.
  final Map<String, double> tracked;

  /// Seconds tracked from a task, by its id.
  final Map<String, double> spent;
  final Map<String?, List<Task>> _children;
  final Map<String, List<ListEntry>> _entries;
  final Map<String, List<Target>> _targets;
  final Map<String, List<Reminder>> _reminders;
  final Map<String, List<Yield>> _yields;
  final Map<String, Set<String>> _tags;

  /// By id, in the order of their names.
  final Map<String, Tag> tags;

  /// Currencies and skills by id.
  final Map<String, Account> accounts;
  late final ownAccounts = [
    for (final a in accounts.values)
      if (shows(a.profiles)) a,
  ];

  final List<TaskList> _lists;
  late final lists = [
    for (final l in _lists)
      if (_isHere(l.profile)) l,
  ];

  /// What a deleted profile contained goes to the main one.
  String home(String id) => profiles.any((p) => p.id == id) ? id : mainProfile;

  bool _isHere(String id) => profile == null || home(id) == profile;

  /// Subtasks are always in the profile of their topmost parent.
  String profileOf(Task t) => home((ancestorsOf(t).lastOrNull ?? t).profile);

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
  late final templates = [
    for (final t in childrenOf(null))
      if (t.isTemplate && contains(t)) t,
  ];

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

  /// What the task or activity with this id brings.
  List<Yield> yieldsOf(String owner) => _yields[owner] ?? const [];

  /// Tags of the task, activity or session with this id. Entries bring their
  /// own, see `Tracked`.
  Set<String> tagsOn(String owner) => _tags[owner] ?? const {};

  /// Subtasks also have the tags of what they belong to.
  Set<String> tagsOf(Task t) => {
    ...tagsOn(t.id),
    for (final p in ancestorsOf(t)) ...tagsOn(p.id),
  };

  /// Two devices can make two tasks each other's parent. All of them cut such
  /// a loop at the smallest id.
  Task? parentOf(Task t) {
    final path = {t.id};
    var up = byId[t.parentId];
    while (up != null && path.add(up.id)) {
      up = byId[up.parentId];
    }
    final loop = up?.id == t.id;
    if (loop && path.every((id) => t.id.compareTo(id) <= 0)) return null;
    return byId[t.parentId];
  }

  Iterable<Task> ancestorsOf(Task t) sync* {
    for (var p = parentOf(t); p != null; p = parentOf(p)) {
      yield p;
    }
  }

  /// [t] and everything below it.
  Iterable<Task> subtreeOf(Task t) sync* {
    yield t;
    for (final c in childrenOf(t)) {
      yield* subtreeOf(c);
    }
  }

  List<ListEntry> entriesOf(Task t) => _entries[t.id] ?? const [];

  /// Own lists, or those of the nearest ancestor that has any.
  Set<String> listsOf(Task t) {
    final own = {for (final e in entriesOf(t)) e.listId};
    if (own.isNotEmpty) return own;
    final parent = parentOf(t);
    return parent == null ? const {} : listsOf(parent);
  }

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
    if (!isStarted(t)) return false;
    return [
      t.plannedStart,
      t.plannedEnd,
      t.due,
      t.occurrence,
    ].any((w) => w != null && dayPart(w) <= today);
  }

  bool isUpcoming(Task t) => t.status == Status.open && nextDate(t) != null;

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
