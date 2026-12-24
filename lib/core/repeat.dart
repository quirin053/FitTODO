import 'dart:math';

import 'dates.dart';

enum RepeatUnit {
  day('DAILY', 'Jeden Tag', 'Tage'),
  week('WEEKLY', 'Jede Woche', 'Wochen'),
  month('MONTHLY', 'Jeden Monat', 'Monate'),
  year('YEARLY', 'Jedes Jahr', 'Jahre');

  const RepeatUnit(this.code, this.every, this.plural);
  final String code, every, plural;
}

const weekdayNames = [
  'Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', //
  'Sonntag',
];
const _codes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

/// A repetition of whole days, stored as a subset of RRULE (RFC 5545).
class Repeat {
  const Repeat(
    this.unit, {
    this.interval = 1,
    this.weekdays = const {},
    this.monthDay,
    this.nth,
  });

  final RepeatUnit unit;
  final int interval;

  /// 1 is Monday. Without any, the weekday of the first occurrence counts.
  final Set<int> weekdays;

  /// 1 to 31, or -1 for the last day. Short months use their last day.
  final int? monthDay;

  /// Which of the single [weekdays] in a month: 1 to 4, or -1 for the last.
  final int? nth;

  factory Repeat.parse(String rule) {
    final parts = {
      for (final p in rule.split(';')) p.split('=').first: p.split('=').last,
    };
    final days = RegExp(r'(-?\d*)([A-Z]{2})')
        .allMatches(parts['BYDAY'] ?? '')
        .toList();
    return Repeat(
      RepeatUnit.values.firstWhere((u) => u.code == parts['FREQ']),
      interval: int.parse(parts['INTERVAL'] ?? '1'),
      weekdays: {for (final d in days) _codes.indexOf(d[2]!) + 1},
      monthDay: int.tryParse(parts['BYMONTHDAY'] ?? ''),
      nth: int.tryParse(days.firstOrNull?[1] ?? ''),
    );
  }

  String get rule => [
    'FREQ=${unit.code}',
    if (interval > 1) 'INTERVAL=$interval',
    if (weekdays.isNotEmpty)
      'BYDAY=${(weekdays.toList()..sort()).map((d) => '${nth ?? ''}${_codes[d - 1]}').join(',')}',
    if (monthDay != null) 'BYMONTHDAY=$monthDay',
  ].join(';');

  /// All occurrences from the day [from] on, without end.
  Iterable<String> from(String from) sync* {
    final start = DateTime.parse(from);
    for (var i = 0; ; i += interval) {
      final days = switch (unit) {
        RepeatUnit.day => [DateTime(start.year, start.month, start.day + i)],
        RepeatUnit.week => [
          for (final d
              in (weekdays.isEmpty ? {start.weekday} : weekdays).toList()
                ..sort())
            DateTime(
              start.year,
              start.month,
              start.day - start.weekday + d + 7 * i,
            ),
        ],
        RepeatUnit.month => [_inMonth(start, start.month + i)],
        RepeatUnit.year => [_inMonth(start, start.month + 12 * i)],
      };
      for (final d in days) {
        if (!d.isBefore(start)) yield dayOf(d);
      }
    }
  }

  DateTime _inMonth(DateTime start, int month) {
    final last = DateTime(start.year, month + 1, 0);
    if (nth != null && weekdays.isNotEmpty) {
      final weekday = weekdays.first;
      if (nth! < 0) {
        return DateTime(
          last.year,
          last.month,
          last.day - (last.weekday - weekday) % 7,
        );
      }
      final first = DateTime(last.year, last.month);
      return DateTime(
        last.year,
        last.month,
        1 + (weekday - first.weekday) % 7 + 7 * (nth! - 1),
      );
    }
    final day = monthDay ?? start.day;
    return DateTime(
      last.year,
      last.month,
      day < 0 ? last.day : min(day, last.day),
    );
  }

  String get label {
    final every = interval == 1 ? unit.every : 'Alle $interval ${unit.plural}';
    final days = (weekdays.toList()..sort());
    if (unit == RepeatUnit.month && nth != null && days.isNotEmpty) {
      return '$every am ${nth! < 0 ? 'letzten' : '$nth.'} ${weekdayNames[days.first - 1]}';
    }
    if (unit == RepeatUnit.month && monthDay != null) {
      return '$every am ${monthDay! < 0 ? 'letzten Tag' : '$monthDay.'}';
    }
    return days.isEmpty || unit != RepeatUnit.week
        ? every
        : '$every: ${days.map((d) => weekdayNames[d - 1].substring(0, 2)).join(', ')}';
  }
}
