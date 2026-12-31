import 'dates.dart';
import 'repeat.dart';
import 'units.dart';

/// A recognised part of the input, at [start] to [end].
typedef Token = ({int start, int end, String text, String label});

/// Something an activity measures.
typedef Quantity = ({String id, Dimension dimension, String unit});

/// Names the short syntax can refer to, by id.
class Names {
  const Names({
    this.lists = const {},
    this.tasks = const {},
    this.activities = const {},
    this.quantities = const {},
    this.currencies = const {},
    this.skills = const {},
    this.tags = const {},
    this.answers = const {},
    this.templates = const {},
    this.people = const {},
  });

  final Map<String, String> lists, tasks, activities, currencies, skills, tags;
  final Map<String, String> templates;

  /// Several spaces can have a person of the same name, so that is the key.
  final Map<String, String> people;

  /// By activity id.
  final Map<String, List<Quantity>> quantities;

  /// By metric id, amounts have none.
  final Map<String, Answers> answers;

  /// The activity whose name stands in [text].
  String? activityIn(String text) =>
      _longestFirst(activities)
          .where((a) => _nameIn(text, a.value) != null)
          .firstOrNull
          ?.key;

  static Match? _nameIn(String text, String name) => name.isEmpty
      ? null
      : RegExp(
          '(?<=^|\\s)${RegExp.escape(name)}(?=\\s|\$)',
          caseSensitive: false,
        ).firstMatch(text);
}

List<MapEntry<String, String>> _longestFirst(Map<String, String> names) =>
    names.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));

/// The name [text] starts with. Its first word may also be the beginning of a
/// name.
({String id, String name, int length})? _nameAt(
  String text,
  Map<String, String> names,
) {
  final after = text.toLowerCase(), word = after.split(RegExp(r'\s')).first;
  if (word.isEmpty) return null;
  for (final MapEntry(key: id, value: name) in _longestFirst(names)) {
    final lower = name.toLowerCase();
    final full = after == lower || after.startsWith('$lower ');
    if (full || lower.startsWith(word)) {
      return (id: id, name: name, length: full ? name.length : word.length);
    }
  }
  return null;
}

final _number = RegExp(r'^\d+(?:[.,]\d+)?');

/// A number with its unit, or whatever word follows.
final _amount = RegExp(r'(?<=^|\s)(\d+(?:[.,]\d+)?)(?:\s?([^\s\d]+))?(?=\s|$)');

/// Every line of [text] is a task, without its bullet.
List<String> taskLines(String text) {
  final bullet = RegExp(r'^\s*(?:(?:[-*+•]|\d+[.)])\s+)?(?:\[[ xX]\]\s+)?');
  return [
    for (final l in text.split(RegExp(r'[\r\n]+')))
      if (l.replaceFirst(bullet, '').trim() case final s when s.isNotEmpty) s,
  ];
}

/// Title with short syntax:
/// `@morgen 18:00` planned, `!fr` due, `p1` priority, `#Liste` list or tag,
/// `*mo,mi` or `*3t` repeats, `*3t!` repeats after completion,
/// `>Projekt` parent, `~30min` duration, `+20xp`, `+5 Münzen` or `+Fitness`
/// reward, `&Anna` for whom, `30min 5km` targets next to the name of an activity, `/Lidl` takes
/// everything else from a template.
/// Everything that is not recognised stays in the title.
class QuickAdd {
  QuickAdd._(this.title, this.tokens);

  final String title;
  final List<Token> tokens;
  int priority = 0;
  String? planned, due, listId, parentId, activityId, templateId;
  Repeat? repeat;
  bool afterDone = false;
  double? xp;

  /// Expected seconds.
  int? estimate;

  /// Per currency, null for skills.
  final rewards = <String, double?>{};

  final tags = <String>{};

  /// Keys in [Names.people].
  final people = <String>{};

  /// Per metric of the activity, in the base unit.
  final targets = <String, double>{};

  /// First occurrence, dates of a repeated task are relative to it.
  String? base;

  factory QuickAdd.parse(
    String text, {
    required String today,
    Names names = const Names(),
    Set<String> ignored = const {},
  }) {
    final tokens = <Token>[], apply = <void Function(QuickAdd)>[];
    final seen = <String>{};

    /// Each [kind] counts once.
    void add(
      String kind,
      int start,
      int end,
      String label,
      void Function(QuickAdd) set,
    ) {
      final part = text.substring(start, end);
      if (ignored.contains(part) ||
          tokens.any((t) => start < t.end && end > t.start) ||
          !seen.add(kind)) {
        return;
      }
      tokens.add((start: start, end: end, text: part, label: label));
      apply.add(set);
    }

    final words = RegExp(r'(?<=^|\s)([@!#*>+~/&]\S+|[pP][123])(?=\s|$)')
        .allMatches(text)
        .toList();

    // Repetition first, the other dates depend on it.
    var base = today;
    for (final w in words.where((w) => w[0]!.startsWith('*'))) {
      final word = w[0]!.substring(1);
      final afterDone = word.endsWith('!');
      final repeat = parseRepeat(
        afterDone ? word.substring(0, word.length - 1) : word,
      );
      if (repeat == null || ignored.contains(w[0])) continue;
      base = repeat.from(today).first;
      add('repeat', w.start, w.end, '↻ ${repeat.label}', (q) {
        q
          ..repeat = repeat
          ..afterDone = afterDone
          ..base = base;
      });
    }

    for (final w in words) {
      final word = w[0]!, rest = word.substring(1);
      final after = text.substring(w.start + 1);
      switch (word[0]) {
        case 'p' || 'P':
          final priority = 4 - int.parse(rest);
          add(
            'priority',
            w.start,
            w.end,
            'Priorität ${const ['', 'niedrig', 'mittel', 'hoch'][priority]}',
            (q) => q.priority = priority,
          );
        case '#':
          final list = _nameAt(after, names.lists);
          final tag = _nameAt(after, names.tags);
          // Lists come first, unless there is one or only the tag fits exactly.
          final exact = tag != null && tag.length == tag.name.length;
          if (list != null &&
              !seen.contains('list') &&
              !(exact && list.length < list.name.length)) {
            final end = w.start + 1 + list.length;
            add('list', w.start, end, '# ${list.name}', (q) {
              q.listId = list.id;
            });
          } else if (tag != null) {
            final end = w.start + 1 + tag.length;
            add('tag:${tag.id}', w.start, end, 'Tag: ${tag.name}', (q) {
              q.tags.add(tag.id);
            });
          }
        case '&':
          if (_nameAt(after, names.people) case final p?) {
            final end = w.start + 1 + p.length;
            add('person:${p.id}', w.start, end, 'Für ${p.name}', (q) {
              q.people.add(p.id);
            });
          }
        case '/':
          if (_nameAt(after, names.templates) case final t?) {
            final end = w.start + 1 + t.length;
            add('template', w.start, end, 'Vorlage: ${t.name}', (q) {
              q.templateId = t.id;
            });
          }
        // Repeated tasks stand on their own.
        case '>' when !seen.contains('repeat'):
          if (_nameAt(after, names.tasks) case final t?) {
            final end = w.start + 1 + t.length;
            add('parent', w.start, end, '↳ ${t.name}', (q) {
              q.parentId = t.id;
            });
          }
        case '~':
          final number = _number.stringMatch(rest);
          final unit = number == null ? '' : rest.substring(number.length);
          final factor = Dimension.time.units[unit.isEmpty ? 'min' : unit];
          if (number == null || factor == null) continue;
          final seconds = (parseNumber(number)! * factor).round();
          add(
            'estimate',
            w.start,
            w.end,
            'Dauer: ${durationLabel(seconds)}',
            (q) => q.estimate = seconds,
          );
        case '+':
          final number = _number.stringMatch(rest);
          if (number == null) {
            if (_nameAt(after, names.skills) case final s?) {
              add('skill:${s.id}', w.start, w.start + 1 + s.length, s.name, (
                q,
              ) {
                q.rewards[s.id] = null;
              });
            }
            continue;
          }
          final amount = parseNumber(number)!;
          final gap = RegExp(r'\s?').matchAsPrefix(after, number.length)!;
          final name = after.substring(gap.end);
          final start = w.start, nameStart = w.start + 1 + gap.end;
          if (RegExp(r'^xp(?=\s|$)', caseSensitive: false).hasMatch(name)) {
            final label = '${formatNumber(amount)} XP';
            add('xp', start, nameStart + 2, label, (q) => q.xp = amount);
          } else if (_nameAt(name, names.currencies) case final c?) {
            add(
              'currency:${c.id}',
              start,
              nameStart + c.length,
              '${formatNumber(amount)} ${c.name}',
              (q) => q.rewards[c.id] = amount,
            );
          }
        case '@' || '!':
          final time = RegExp(r'^\s+(\d{1,2}:\d\d)(?=\s|$)')
              .firstMatch(text.substring(w.end));
          final day = parseDay(rest, base);
          final own = _time(rest);
          if (day == null && own == null) continue;
          final clock = own ?? _time(time?[1] ?? '');
          final when = '${day ?? base}${clock == null ? '' : 'T$clock'}';
          final planned = word[0] == '@';
          add(
            planned ? 'planned' : 'due',
            w.start,
            own == null && clock != null ? w.end + time!.end : w.end,
            '${planned ? 'Geplant' : 'Fällig'}: ${whenLabel(when, today)}',
            (q) => planned ? q.planned = when : q.due = when,
          );
      }
    }

    if (names.activityIn(text) case final activity?) {
      final name = Names._nameIn(text, names.activities[activity]!)!;
      for (final a in _amount.allMatches(text)) {
        final value = parseNumber(a[1]!)!, unit = a[2];
        for (final q in names.quantities[activity] ?? const <Quantity>[]) {
          // "20 Liegestütze" counts, "Kapitel 3 lesen" does not.
          final counts = q.dimension == Dimension.count;
          final bare = counts && a.start == 0 && a[1]!.length + 1 == name.start;
          final own = _isUnit(q, unit);
          if (!own && !bare) continue;
          final base = counts ? value : value * q.dimension.factor(unit!);
          final end = own ? a.end : a.start + a[1]!.length;
          add(
            'target:${q.id}:$unit',
            a.start,
            end,
            '⚡ ${text.substring(a.start, end)}',
            (r) {
              r.activityId = activity;
              // "1h 30min" is one target.
              r.targets[q.id] = (r.targets[q.id] ?? 0) + base;
            },
          );
          break;
        }
      }
    }

    final result = QuickAdd._(
      _without(text, tokens),
      tokens..sort((a, b) => a.start.compareTo(b.start)),
    );
    for (final set in apply) {
      set(result);
    }
    return result;
  }
}

bool _isUnit(Quantity q, String? unit) => q.dimension == Dimension.count
    ? {'x', '×', q.unit.toLowerCase()}.contains(unit?.toLowerCase())
    : q.dimension.units.containsKey(unit);

/// Something that was done already: "Laufen 5km 30min gestern", or with a
/// leading = also today and on earlier days: "= Laufen 5km @mo 18:00".
class QuickEntry {
  QuickEntry._(this.activityId, this.day, this.time, this.tokens);

  final String activityId, day;

  /// "18:30", if one was given.
  final String? time;
  final List<Token> tokens;

  /// Per metric, in the base unit.
  final values = <String, double>{};
  final tags = <String>{};
  String note = '';

  /// Null if [text] is a task: it takes a past day or =, an activity and at
  /// least one value.
  static QuickEntry? parse(
    String text, {
    required String today,
    Names names = const Names(),
    Set<String> ignored = const {},
  }) {
    final marked = text.startsWith('=');
    if (marked) text = text.replaceRange(0, 1, ' ');
    final activity = names.activityIn(text);
    if (activity == null) return null;
    final name = Names._nameIn(text, names.activities[activity]!)!;
    if (ignored.contains(name[0])) return null;

    final tokens = <Token>[];
    bool add(int start, int end, String label) {
      final part = text.substring(start, end);
      if (ignored.contains(part) ||
          tokens.any((t) => start < t.end && end > t.start)) {
        return false;
      }
      tokens.add((start: start, end: end, text: part, label: label));
      return true;
    }

    add(name.start, name.end, 'Eintrag: ${names.activities[activity]}');

    String? day, time;
    final after = RegExp(r'\s+(\d{1,2}:\d\d)(?=\s|$)');
    for (final m in RegExp(r'(?<=^|\s)(@?)(\S+)').allMatches(text)) {
      final word = m[2]!.toLowerCase(), clock = _time(word);
      final past = word == 'gestern' || word == 'vorgestern';
      if (!past && !(marked && (m[1] == '@' || clock != null))) continue;
      final next = clock == null ? after.matchAsPrefix(text, m.end) : null;
      final at = clock == null ? parseDay(word, today, past: true) : today;
      final given = clock ?? _time(next?[1] ?? '');
      if (at == null) continue;
      final label = whenLabel('$at${given == null ? '' : 'T$given'}', today);
      final end = given == null ? m.end : next?.end ?? m.end;
      if (!add(m.start, end, label)) continue;
      day = at;
      time = given;
      break;
    }
    if (day == null && !marked) return null;

    final result = QuickEntry._(activity, day ?? today, time, tokens);
    final quantities = names.quantities[activity] ?? const <Quantity>[];
    final counts = quantities.where((q) => q.dimension == Dimension.count);
    // Where a number without unit belongs.
    final bare = quantities.length == 1
        ? quantities.single
        : counts.length == 1
        ? counts.single
        : null;
    for (final a in _amount.allMatches(text)) {
      final value = parseNumber(a[1]!)!, unit = a[2];
      final own = quantities.where((q) => _isUnit(q, unit)).firstOrNull;
      final q = own ?? bare;
      if (q == null) continue;
      final answers = names.answers[q.id];
      final base = answers != null
          ? answers.parse(a[1]!)
          : value *
                (q.dimension == Dimension.count
                    ? 1
                    : q.dimension.factor(own == null ? q.unit : unit!));
      final end = own == null ? a.start + a[1]!.length : a.end;
      if (base == null || !add(a.start, end, text.substring(a.start, end))) {
        continue;
      }
      // "1h 30min" is one value.
      result.values[q.id] = (result.values[q.id] ?? 0) + base;
    }
    for (final q in quantities) {
      final answers = names.answers[q.id]?.all;
      if (answers == null || result.values.containsKey(q.id)) continue;
      final longest = answers.entries.toList()
        ..sort((a, b) => b.value.length.compareTo(a.value.length));
      for (final MapEntry(key: value, value: label) in longest) {
        final m = Names._nameIn(text, label);
        if (m != null && add(m.start, m.end, label)) {
          result.values[q.id] = value;
          break;
        }
      }
    }
    if (result.values.isEmpty) return null;

    for (final m in RegExp(r'(?<=^|\s)#').allMatches(text)) {
      final tag = _nameAt(text.substring(m.end), names.tags);
      if (tag == null) continue;
      if (add(m.start, m.end + tag.length, 'Tag: ${tag.name}')) {
        result.tags.add(tag.id);
      }
    }
    tokens.sort((a, b) => a.start.compareTo(b.start));
    result.note = _without(text, tokens);
    return result;
  }
}

/// What remains of [text] next to the recognised parts.
String _without(String text, List<Token> tokens) {
  for (final t in [...tokens]..sort((a, b) => b.start.compareTo(a.start))) {
    text = text.replaceRange(t.start, t.end, ' ');
  }
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Completions for the last word of [text].
List<String> suggest(String text, Names names) {
  final word = text.split(RegExp(r'\s')).last;
  if (word.isEmpty) return const [];
  final rest = word.substring(1).toLowerCase();
  Iterable<String> from(Iterable<String> options, [String? start]) =>
      options.where(
        (o) =>
            o.toLowerCase().startsWith(start ?? rest) &&
            o.toLowerCase() != (start ?? rest),
      );
  final number = _number.stringMatch(rest);
  final result = switch (word[0]) {
    '#' => from({...names.lists.values, ...names.tags.values}),
    '>' => from(names.tasks.values),
    '/' => from(names.templates.values),
    '&' => from(names.people.values),
    '@' || '!' => from(const [
      'heute', 'morgen', 'übermorgen', 'mo', 'di', 'mi', 'do', 'fr', 'sa', //
      'so', '1w', '2w',
    ]),
    '*' => from(const [
      'täglich', 'werktags', 'wöchentlich', 'monatlich', 'jährlich', 'mo', //
      '3t', '3t!', '2w',
    ]),
    '=' => from(names.activities.values),
    '~' =>
      number == null
          ? from(const ['15min', '30min', '1h', '2h'])
          : from([
              for (final u in const ['min', 'h']) '$number$u',
            ]),
    '+' =>
      number == null
          ? from(['10xp', ...names.skills.values])
          : from([
              '${number}xp',
              for (final c in names.currencies.values) '$number $c',
            ]),
    _ => null,
  };
  if (result != null) return [for (final r in result.take(8)) '${word[0]}$r'];

  // An amount next to an activity gets its unit.
  final amount = _number.stringMatch(word);
  if (amount != null) {
    final activity = names.activityIn(text);
    return from([
      for (final q in names.quantities[activity] ?? const <Quantity>[])
        '$amount${q.dimension == Dimension.count ? 'x' : q.unit}',
    ], word.toLowerCase()).toList();
  }
  return word.length < 2
      ? const []
      : from([
          if (names.activityIn(text) != null) ...['gestern', 'vorgestern'],
          ...names.activities.values,
        ], word.toLowerCase()).take(8).toList();
}

String? _time(String s) {
  final m = RegExp(r'^(\d{1,2}):(\d\d)$').firstMatch(s);
  if (m == null || int.parse(m[1]!) > 23 || int.parse(m[2]!) > 59) return null;
  return '${m[1]!.padLeft(2, '0')}:${m[2]}';
}

const _weekdays = [
  ['mo', 'montag', 'mon', 'monday'],
  ['di', 'dienstag', 'tue', 'tuesday'],
  ['mi', 'mittwoch', 'wed', 'wednesday'],
  ['do', 'donnerstag', 'thu', 'thursday'],
  ['fr', 'freitag', 'fri', 'friday'],
  ['sa', 'samstag', 'sat', 'saturday'],
  ['so', 'sonntag', 'sun', 'sunday'],
];

int? _weekday(String s) {
  final i = _weekdays.indexWhere((names) => names.contains(s));
  return i < 0 ? null : i + 1;
}

/// "heute", "fr", "3t", "24.12.", "24.12.2027" or "2026-12-24". What could be
/// both means the next such day, or the last one with [past].
String? parseDay(String input, String today, {bool past = false}) {
  final s = input.toLowerCase(), way = past ? -1 : 1;
  final fixed = switch (s) {
    'heute' || 'today' => 0,
    'morgen' || 'tomorrow' => 1,
    'übermorgen' => 2,
    'gestern' when past => -1,
    'vorgestern' when past => -2,
    _ => null,
  };
  if (fixed != null) return addDays(today, fixed);
  if (_weekday(s) case final weekday?) {
    final days = (weekday - DateTime.parse(today).weekday) * way % 7;
    return addDays(today, days * way);
  }
  if (RegExp(r'^\+?(\d{1,3})([tdw])$').firstMatch(s) case final m?) {
    return addDays(today, int.parse(m[1]!) * (m[2] == 'w' ? 7 : 1) * way);
  }
  final date =
      RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})?$').firstMatch(s) ??
      RegExp(r'^(?<y>\d{4})-(?<m>\d\d)-(?<d>\d\d)$').firstMatch(s);
  if (date == null) return null;
  final iso = date.groupNames.isNotEmpty;
  final d = int.parse(iso ? date[3]! : date[1]!), m = int.parse(date[2]!);
  final year = iso ? date[1] : date[3];
  DateTime? valid(int y) {
    final result = DateTime(y, m, d);
    return result.month == m && result.day == d ? result : null;
  }

  if (year != null) {
    final result = valid(int.parse(year));
    return result == null ? null : dayOf(result);
  }
  // Even 29.2. needs no year.
  final now = DateTime.parse(today);
  for (var i = 0; i < 9; i++) {
    if (valid(now.year + i * way) case final result?
        when past ? !result.isAfter(now) : !result.isBefore(now)) {
      return dayOf(result);
    }
  }
  return null;
}

/// "täglich", "werktags", "mo,mi", "3t", "2w", "6m" or "1j".
Repeat? parseRepeat(String input) {
  final s = input.toLowerCase();
  final named = switch (s) {
    'täglich' || 'daily' => const Repeat(RepeatUnit.day),
    'wöchentlich' || 'weekly' => const Repeat(RepeatUnit.week),
    'monatlich' || 'monthly' => const Repeat(RepeatUnit.month),
    'jährlich' || 'yearly' => const Repeat(RepeatUnit.year),
    'werktags' ||
    'weekdays' => const Repeat(RepeatUnit.week, weekdays: {1, 2, 3, 4, 5}),
    _ => null,
  };
  if (named != null) return named;
  if (RegExp(r'^(\d{1,3})([tdwmjy])$').firstMatch(s) case final m?) {
    final interval = int.parse(m[1]!);
    if (interval == 0) return null;
    return Repeat(switch (m[2]) {
      'w' => RepeatUnit.week,
      'm' => RepeatUnit.month,
      'j' || 'y' => RepeatUnit.year,
      _ => RepeatUnit.day,
    }, interval: interval);
  }
  final days = s.split(',').map(_weekday).toSet();
  return days.contains(null)
      ? null
      : Repeat(RepeatUnit.week, weekdays: days.cast());
}
