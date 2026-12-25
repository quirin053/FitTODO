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
  });

  final Map<String, String> lists, tasks, activities, currencies, skills, tags;

  /// By activity id.
  final Map<String, List<Quantity>> quantities;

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
/// reward, `30min 5km` targets next to the name of an activity.
/// Everything that is not recognised stays in the title.
class QuickAdd {
  QuickAdd._(this.title, this.tokens);

  final String title;
  final List<Token> tokens;
  int priority = 0;
  String? planned, due, listId, parentId, activityId;
  Repeat? repeat;
  bool afterDone = false;
  int? xp;

  /// Expected seconds.
  int? estimate;

  /// Per currency, null for skills.
  final rewards = <String, double?>{};

  final tags = <String>{};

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

    final words = RegExp(r'(?<=^|\s)([@!#*>+~]\S+|[pP][123])(?=\s|$)')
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
            final xp = amount.round();
            add('xp', start, nameStart + 2, '$xp XP', (q) => q.xp = xp);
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
      final amounts = RegExp(
        r'(?<=^|\s)(\d+(?:[.,]\d+)?)(?:\s?([^\s\d]+))?(?=\s|$)',
      ).allMatches(text);
      for (final a in amounts) {
        final value = parseNumber(a[1]!)!, unit = a[2];
        for (final q in names.quantities[activity] ?? const <Quantity>[]) {
          // "20 Liegestütze" counts, "Kapitel 3 lesen" does not.
          final counts = q.dimension == Dimension.count;
          final bare = counts && a.start == 0 && a[1]!.length + 1 == name.start;
          final own = counts
              ? {'x', '×', q.unit.toLowerCase()}.contains(unit?.toLowerCase())
              : q.dimension.units.containsKey(unit);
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

    var title = text;
    for (final t in [...tokens]..sort((a, b) => b.start.compareTo(a.start))) {
      title = title.replaceRange(t.start, t.end, ' ');
    }
    final result = QuickAdd._(
      title.replaceAll(RegExp(r'\s+'), ' ').trim(),
      tokens..sort((a, b) => a.start.compareTo(b.start)),
    );
    for (final set in apply) {
      set(result);
    }
    return result;
  }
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
    '@' || '!' => from(const [
      'heute', 'morgen', 'übermorgen', 'mo', 'di', 'mi', 'do', 'fr', 'sa', //
      'so', '1w', '2w',
    ]),
    '*' => from(const [
      'täglich', 'werktags', 'wöchentlich', 'monatlich', 'jährlich', 'mo', //
      '3t', '3t!', '2w',
    ]),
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
      : from(names.activities.values, word.toLowerCase()).take(8).toList();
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

/// "heute", "fr", "3t", "24.12.", "24.12.2027" or "2026-12-24".
String? parseDay(String input, String today) {
  final s = input.toLowerCase();
  final fixed = switch (s) {
    'heute' || 'today' => 0,
    'morgen' || 'tomorrow' => 1,
    'übermorgen' => 2,
    _ => null,
  };
  if (fixed != null) return addDays(today, fixed);
  if (_weekday(s) case final weekday?) {
    return addDays(today, (weekday - DateTime.parse(today).weekday) % 7);
  }
  if (RegExp(r'^\+?(\d{1,3})([tdw])$').firstMatch(s) case final m?) {
    return addDays(today, int.parse(m[1]!) * (m[2] == 'w' ? 7 : 1));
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
  // Without a year the next such day is meant, even 29.2.
  final now = DateTime.parse(today);
  for (var y = now.year; y < now.year + 9; y++) {
    if (valid(y) case final result? when !result.isBefore(now)) {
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
