import 'package:intl/intl.dart';

// Dates are local and stored as text: "2026-12-28" or "2026-12-28T18:00".
// Templates may also use dates relative to the occurrence: "+4", "+4T18:00".
// Absolute dates sort correctly as text.

String dayOf(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

String whenOf(DateTime d) => DateFormat("yyyy-MM-dd'T'HH:mm").format(d);

/// The current day when a new day starts at [startHour].
String todayAt(DateTime now, int startHour) =>
    dayOf(DateTime(now.year, now.month, now.day, now.hour - startHour));

String dayPart(String when) => when.split('T').first;

String? timePart(String when) =>
    when.contains('T') ? when.split('T').last : null;

bool isRelative(String when) => when.startsWith('+');

String addDays(String day, int days) {
  final d = DateTime.parse(day);
  return dayOf(DateTime(d.year, d.month, d.day + days));
}

/// Days from [a] to [b], independent of daylight saving.
int daysBetween(String a, String b) {
  DateTime utc(String s) => DateTime.parse('${dayPart(s)}T00:00:00Z');
  return utc(b).difference(utc(a)).inDays;
}

/// Number of the calendar week. The first one of a year has its Thursday in it.
int weekOf(String day) {
  final thursday = addDays(day, 4 - DateTime.parse(day).weekday);
  return daysBetween('${thursday.substring(0, 4)}-01-01', thursday) ~/ 7 + 1;
}

/// Turns "+4T18:00" into a date, absolute dates stay as they are.
String? resolveWhen(String? when, String base) {
  if (when == null || !isRelative(when)) return when;
  final day = addDays(dayPart(base), int.parse(dayPart(when)));
  final time = timePart(when);
  return time == null ? day : '${day}T$time';
}

String? toRelative(String? when, String base) {
  if (when == null || isRelative(when)) return when;
  final time = timePart(when);
  final days = daysBetween(base, when);
  if (days < 0) return when;
  return '+$days${time == null ? '' : 'T$time'}';
}

/// When a reminder rings: [minutes] before [when]. Days without a time count
/// from [time] on.
DateTime? remindAt(String? when, int minutes, String time) {
  if (when == null || isRelative(when)) return null;
  final d = DateTime.parse('${dayPart(when)}T${timePart(when) ?? time}');
  // Whole days keep the hour when daylight saving starts or ends.
  return DateTime(
    d.year,
    d.month,
    d.day - minutes ~/ 1440,
    d.hour,
    d.minute - minutes % 1440,
  );
}

/// "10 min", "2 h", "1 Tag".
String spanLabel(int minutes) => switch (minutes) {
  1440 => '1 Tag',
  _ when minutes % 1440 == 0 => '${minutes ~/ 1440} Tage',
  _ when minutes % 60 == 0 => '${minutes ~/ 60} h',
  _ => '$minutes min',
};

/// "Zur Zeit", "10 min vorher", "2 Tage vorher".
String beforeLabel(int minutes) =>
    minutes == 0 ? 'Zur Zeit' : '${spanLabel(minutes)} vorher';

/// "Heute", "Morgen 18:00", "Fr, 2.1.", "+4 Tage".
String whenLabel(String when, String today) {
  final time = timePart(when);
  final suffix = time == null ? '' : ' $time';
  if (isRelative(when)) {
    final days = int.parse(dayPart(when));
    return switch (days) {
          0 => 'Am selben Tag',
          1 => '1 Tag später',
          _ => '$days Tage später',
        } +
        suffix;
  }
  final days = daysBetween(today, when);
  final date = DateTime.parse(dayPart(when));
  final label = switch (days) {
    -1 => 'Gestern',
    0 => 'Heute',
    1 => 'Morgen',
    > 1 && < 7 => DateFormat('EEEE', 'de').format(date),
    _ =>
      date.year == DateTime.parse(today).year
          ? DateFormat('E, d.M.', 'de').format(date)
          : DateFormat('d.M.yyyy').format(date),
  };
  return '$label$suffix';
}

/// 0 to 100 from priority (0 to 3) and due date. The date counts from
/// 14 days before and fully once the task is due.
double urgency(int priority, String? due, String today) {
  final near = due == null ? 0 : 1 - daysBetween(today, due) / 14;
  return 50 * priority / 3 + 50 * near.clamp(0, 1);
}
