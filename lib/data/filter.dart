import 'dart:convert';

import '../core/dates.dart';
import 'db.dart';
import 'tree.dart';

enum When {
  any('Egal'),
  overdue('Überfällig'),
  today('Heute'),
  week('Nächste 7 Tage'),
  dated('Mit Termin'),
  undated('Ohne Termin');

  const When(this.label);
  final String label;
}

/// A selection of tasks that can be saved as a view.
class Filter {
  const Filter({
    this.text = '',
    this.lists = const {},
    this.tags = const {},
    this.people = const {},
    this.priority = 0,
    this.when = When.any,
    this.targets = false,
    this.open = true,
  });

  final String text;

  /// Any of these, including their sublists.
  final Set<String> lists;

  /// Any of these.
  final Set<String> tags;

  /// Up to any of these, [noOne] for shared tasks that are up to nobody.
  final Set<String> people;
  static const noOne = '-';

  /// Whoever uses the app, in all spaces.
  static const me = 'me';

  /// At least.
  final int priority;
  final When when;

  /// Only tasks with an activity.
  final bool targets;

  /// Null for open and closed tasks.
  final bool? open;

  factory Filter.decode(String json) {
    final m = jsonDecode(json) as Map;
    return Filter(
      text: m['text'] as String? ?? '',
      lists: {...(m['lists'] as List? ?? const []).cast<String>()},
      tags: {...(m['tags'] as List? ?? const []).cast<String>()},
      people: {...(m['people'] as List? ?? const []).cast<String>()},
      priority: m['priority'] as int? ?? 0,
      when: When.values.asNameMap()[m['when']] ?? When.any,
      targets: m['targets'] == true,
      open: m.containsKey('open') ? m['open'] as bool? : true,
    );
  }

  String encode() => jsonEncode({
    if (text.isNotEmpty) 'text': text,
    if (lists.isNotEmpty) 'lists': [...lists],
    if (tags.isNotEmpty) 'tags': [...tags],
    if (people.isNotEmpty) 'people': [...people],
    if (priority > 0) 'priority': priority,
    if (when != When.any) 'when': when.name,
    if (targets) 'targets': true,
    if (open != true) 'open': open,
  });

  Filter copyWith({
    String? text,
    Set<String>? lists,
    Set<String>? tags,
    Set<String>? people,
    int? priority,
    When? when,
    bool? targets,
    bool? Function()? open,
  }) => Filter(
    text: text ?? this.text,
    lists: lists ?? this.lists,
    tags: tags ?? this.tags,
    people: people ?? this.people,
    priority: priority ?? this.priority,
    when: when ?? this.when,
    targets: targets ?? this.targets,
    open: open == null ? this.open : open(),
  );

  bool matches(Tree tree, Task t) {
    if (open case final open? when (t.status == Status.open) != open) {
      return false;
    }
    if (t.priority < priority) return false;
    if (targets && tree.targetsOf(t).isEmpty) return false;
    if (lists.isNotEmpty) {
      final inside = {for (final l in lists) ...tree.inside(l)};
      if (!tree.listsOf(t).any(inside.contains)) return false;
    }
    if (tags.isNotEmpty && !tree.tagsOf(t).any(tags.contains)) return false;
    if (people.isNotEmpty && !_isUpTo(tree, t)) return false;
    if (!_matchesWhen(tree, t)) return false;
    return rank(t) != null;
  }

  bool _isUpTo(Tree tree, Task t) {
    if (tree.peopleFor(t).isEmpty) return false;
    final all = tree.assigneesOf(t);
    return all.isEmpty
        ? people.contains(noOne)
        : all.any(people.contains) ||
              people.contains(me) && all.contains(tree.meIn(t));
  }

  bool _matchesWhen(Tree tree, Task t) {
    final days = [
      t.plannedStart,
      t.plannedEnd,
      t.due,
    ].nonNulls.map(dayPart).toList()..sort();
    return switch (when) {
      When.any => true,
      When.overdue => tree.isOverdue(t),
      When.today => tree.isToday(t),
      When.week =>
        days.isNotEmpty && days.first.compareTo(addDays(tree.today, 7)) <= 0,
      When.dated => days.isNotEmpty,
      When.undated => days.isEmpty,
    };
  }

  /// Null unless title or description contain every word. Hits in the title
  /// come first.
  int? rank(Task t) {
    final words = text.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    if (words.isEmpty) return 0;
    final title = t.title.toLowerCase(), notes = t.notes.toLowerCase();
    if (!words.every((w) => title.contains(w) || notes.contains(w))) {
      return null;
    }
    if (title.startsWith(words.first)) return 0;
    return words.every(title.contains) ? 1 : 2;
  }
}
