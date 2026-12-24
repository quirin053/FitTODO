import 'dates.dart';
import 'repeat.dart';

/// A recognised part of the input, at [start] to [end].
typedef Token = ({int start, int end, String text, String label});

/// Title with short syntax:
/// `@morgen 18:00` planned, `!fr` due, `p1` priority, `#Liste` list,
/// `*mo,mi` or `*3t` repeats, `*3t!` repeats after completion.
/// Everything that is not recognised stays in the title.
class QuickAdd {
  QuickAdd._(this.title, this.tokens);

  final String title;
  final List<Token> tokens;
  int priority = 0;
  String? planned, due, listId;
  Repeat? repeat;
  bool afterDone = false;

  /// First occurrence, dates of a repeated task are relative to it.
  String? base;

  factory QuickAdd.parse(
    String text, {
    required String today,
    Map<String, String> lists = const {},
    Set<String> ignored = const {},
  }) {
    final tokens = <Token>[], apply = <void Function(QuickAdd)>[];
    void add(int start, int end, String label, void Function(QuickAdd) set) {
      final part = text.substring(start, end);
      if (ignored.contains(part) || tokens.any((t) => t.label[0] == label[0])) {
        return;
      }
      tokens.add((start: start, end: end, text: part, label: label));
      apply.add(set);
    }

    final words = RegExp(r'(?<=^|\s)([@!#*]\S+|[pP][123])(?=\s|$)')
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
      add(w.start, w.end, '↻ ${repeat.label}', (q) {
        q
          ..repeat = repeat
          ..afterDone = afterDone
          ..base = base;
      });
    }

    for (final w in words) {
      final word = w[0]!, rest = word.substring(1);
      switch (word[0]) {
        case 'p' || 'P':
          final priority = 4 - int.parse(rest);
          add(
            w.start,
            w.end,
            'Priorität ${const ['', 'niedrig', 'mittel', 'hoch'][priority]}',
            (q) => q.priority = priority,
          );
        case '#':
          final after = text.substring(w.start + 1).toLowerCase();
          final names = lists.entries.toList()
            ..sort((a, b) => b.value.length.compareTo(a.value.length));
          for (final MapEntry(key: id, value: name) in names) {
            final lower = name.toLowerCase();
            final full = after == lower || after.startsWith('$lower ');
            if (!full && !lower.startsWith(rest.toLowerCase())) continue;
            add(
              w.start,
              full ? w.start + 1 + name.length : w.end,
              '# $name',
              (q) => q.listId = id,
            );
            break;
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
            w.start,
            own == null && clock != null ? w.end + time!.end : w.end,
            '${planned ? 'Geplant' : 'Fällig'}: ${whenLabel(when, today)}',
            (q) => planned ? q.planned = when : q.due = when,
          );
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
