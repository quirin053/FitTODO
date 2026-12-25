import 'dart:math';

import 'dates.dart';
import 'units.dart';

/// Everything a service can measure. The names are part of stored ids.
enum Stat {
  time('Dauer', Dimension.time, 'min'),
  distance('Distanz', Dimension.distance, 'km'),
  energy('Kalorien', Dimension.energy, 'kcal'),
  steps('Schritte', Dimension.count, ''),
  climb('Höhenmeter', Dimension.distance, 'm'),
  floors('Stockwerke', Dimension.count, ''),
  pulse('Ø Puls', Dimension.count, 'bpm'),
  maxPulse('Höchster Puls', Dimension.count, 'bpm'),
  restPulse('Ruhepuls', Dimension.count, 'bpm'),
  reps('Wiederholungen', Dimension.count, 'Wdh.'),
  weight('Gewicht', Dimension.mass, 'kg'),
  intensity('Intensitätsminuten', Dimension.time, 'min'),
  sleep('Schlaf', Dimension.time, 'h'),
  water('Wasser', Dimension.volume, 'l'),
  screen('Bildschirmzeit', Dimension.time, 'min');

  const Stat(this.label, this.dimension, this.unit);
  final String label, unit;
  final Dimension dimension;

  String format(double value) => dimension.format(value, unit);
}

/// A workout or the totals of a day, as a service delivers them.
class Reading {
  Reading(
    this.id,
    this.kind,
    this.start,
    this.end,
    Map<Stat, num?> values, {
    this.day,
    this.note = '',
  }) : values = {
         for (final MapEntry(:key, :value) in values.entries)
           if (value != null && value > 0) key: value.toDouble(),
       };

  /// Totals belong to no time of day.
  Reading.day(String day, Map<Stat, num?> values)
    : this(day, dayKind, 0, 0, values, day: day);

  static const dayKind = 'day';

  /// Id at the service. Parts of one workout share what is before the "/".
  final String id;

  /// Kind of workout, such as "running".
  final String kind;

  /// UTC milliseconds.
  final int start, end;

  /// In base units, only what is above 0.
  final Map<Stat, double> values;

  /// What this is the total of, null for a workout.
  final String? day;

  /// Kept with the entry.
  final String note;
}

/// Services send kilocalories, the base unit is kJ.
const kcal = 4.184;

// Garmin: https://developer.garmin.com/gc-developer-program/personal/swagger-docs

List<Reading> garminWorkouts(List<dynamic> json) => [
  for (final a in json.cast<Map<String, dynamic>>())
    ..._garminWorkout(
      a,
      start: a['beginTimestamp'] as int,
      length: (a['elapsedDuration'] ?? a['duration'] ?? 0) as num,
    ),
];

Iterable<Reading> _garminWorkout(
  Map<String, dynamic> a, {
  required int start,
  required num length,
}) sync* {
  final id = '${a['activityId']}', end = start + (length * 1000).round();
  yield Reading(
    id,
    (a['activityType'] as Map?)?['typeKey'] as String? ?? 'other',
    start,
    end,
    {
      Stat.time: a['duration'],
      Stat.distance: a['distance'],
      Stat.energy: (a['calories'] as num? ?? 0) * kcal,
      Stat.steps: a['steps'],
      Stat.climb: a['elevationGain'],
      Stat.pulse: a['averageHR'],
      Stat.maxPulse: a['maxHR'],
    },
  );
  // Totals per exercise, single sets are not part of the summary.
  final exercises = <String, List<Map<String, dynamic>>>{};
  for (final s
      in (a['summarizedExerciseSets'] as List? ?? [])
          .cast<Map<String, dynamic>>()) {
    if (s['category'] case final String c) (exercises[c] ??= []).add(s);
  }
  for (final MapEntry(key: name, value: sets) in exercises.entries) {
    num total(String key) =>
        sets.fold(0, (sum, s) => sum + (s[key] as num? ?? 0));
    yield Reading('$id/$name', name.toLowerCase(), start, end, {
      Stat.reps: total('reps'),
      Stat.time: total('duration') / 1000,
      Stat.weight: sets.map((s) => s['maxWeight'] as num? ?? 0).reduce(max),
    });
  }
}

List<Reading> garminDays(Map<String, dynamic> json) => [
  for (final d in (json['data'] as List? ?? []).cast<Map<String, dynamic>>())
    Reading.day(d['calendarDate'] as String, {
      Stat.steps: _in(d, 'movement', 'steps', 'value'),
      Stat.distance: _in(d, 'movement', 'steps', 'distanceInMeters'),
      Stat.floors: _in(d, 'movement', 'floorsAscended', 'value'),
      Stat.energy: (_in(d, 'calories', 'burnedActive') ?? 0) * kcal,
      Stat.restPulse: _in(d, 'heartRate', 'restingValue'),
      Stat.intensity:
          60 *
          ((_in(d, 'intensityMinutes', 'moderate') ?? 0) +
              (_in(d, 'intensityMinutes', 'vigorous') ?? 0)),
      Stat.water: _in(d, 'hydration', 'consumedInFractionalMl'),
    }),
];

num? _in(Object? json, String a, String b, [String? c]) {
  final inner = ((json as Map)[a] as Map?)?[b];
  return (c == null ? inner : (inner as Map?)?[c]) as num?;
}

List<Reading> garminSleep(List<dynamic> json) => [
  for (final d in json.cast<Map<String, dynamic>>())
    Reading.day(d['calendarDate'] as String, {
      Stat.sleep: d['sleepTimeSeconds'],
    }),
];

List<Reading> garminWeights(Map<String, dynamic> json) => [
  for (final d
      in (json['dailyWeightSummaries'] as List? ?? [])
          .cast<Map<String, dynamic>>())
    if (_in(d, 'latestWeight', 'weight') case final w?)
      Reading.day(d['summaryDate'] as String, {
        // Documented as kilograms, other Garmin interfaces send grams.
        Stat.weight: w < 1000 ? w * 1000 : w,
      }),
];

// Strava: https://developers.strava.com/docs/reference

/// The list has no calories, they would take a request per workout.
List<Reading> stravaWorkouts(List<dynamic> json) => [
  for (final a in json.cast<Map<String, dynamic>>())
    if (DateTime.parse(a['start_date'] as String).millisecondsSinceEpoch
        case final start)
      Reading(
        '${a['id']}',
        _snake((a['sport_type'] ?? a['type'] ?? 'other') as String),
        start,
        start + (a['elapsed_time'] as int? ?? 0) * 1000,
        {
          Stat.time: a['moving_time'],
          Stat.distance: a['distance'],
          Stat.climb: a['total_elevation_gain'],
          Stat.pulse: a['average_heartrate'],
          Stat.maxPulse: a['max_heartrate'],
        },
      ),
];

/// "TrailRun" to "trail_run".
String _snake(String s) => s
    .replaceAllMapped(RegExp('(?<=[a-z])[A-Z]'), (m) => '_${m[0]}')
    .toLowerCase();

/// Name of a kind of workout. The services know hundreds, so the rest is shown
/// as it is called there.
String kindLabel(String kind) =>
    _kinds[kind] ??
    '${kind[0].toUpperCase()}${kind.substring(1)}'.replaceAll('_', ' ');

const _kinds = {
  Reading.dayKind: 'Tageswerte',
  'running': 'Laufen',
  'run': 'Laufen',
  'treadmill_running': 'Laufband',
  'running_treadmill': 'Laufband',
  'virtual_run': 'Laufband',
  'trail_running': 'Trailrunning',
  'trail_run': 'Trailrunning',
  'cycling': 'Radfahren',
  'biking': 'Radfahren',
  'ride': 'Radfahren',
  'road_biking': 'Rennrad',
  'mountain_biking': 'Mountainbike',
  'mountain_bike_ride': 'Mountainbike',
  'indoor_cycling': 'Heimtrainer',
  'biking_stationary': 'Heimtrainer',
  'virtual_ride': 'Heimtrainer',
  'e_bike_ride': 'E-Bike',
  'walking': 'Gehen',
  'walk': 'Gehen',
  'hiking': 'Wandern',
  'hike': 'Wandern',
  'swimming': 'Schwimmen',
  'swim': 'Schwimmen',
  'lap_swimming': 'Bahnenschwimmen',
  'swimming_pool': 'Bahnenschwimmen',
  'open_water_swimming': 'Freiwasser',
  'swimming_open_water': 'Freiwasser',
  'strength_training': 'Krafttraining',
  'weight_training': 'Krafttraining',
  'weightlifting': 'Krafttraining',
  'indoor_rowing': 'Rudergerät',
  'rowing_machine': 'Rudergerät',
  'rowing': 'Rudern',
  'yoga': 'Yoga',
  'pilates': 'Pilates',
  'bouldering': 'Bouldern',
  'rock_climbing': 'Klettern',
  'elliptical': 'Crosstrainer',
  'hiit': 'HIIT',
  'high_intensity_interval_training': 'HIIT',
  'other': 'Sonstiges',
  // Exercises
  'bench_press': 'Bankdrücken',
  'squat': 'Kniebeugen',
  'deadlift': 'Kreuzheben',
  'push_up': 'Liegestütze',
  'pull_up': 'Klimmzüge',
  'row': 'Rudern',
  'shoulder_press': 'Schulterdrücken',
  'curl': 'Curls',
  'sit_up': 'Sit-ups',
  'crunch': 'Crunches',
  'plank': 'Unterarmstütz',
  'lunge': 'Ausfallschritte',
};

typedef Moment = ({int start, int end});

/// Whether two records mean the same workout: they share at least half of the
/// shorter one. What was entered by hand has no length and belongs to a
/// workout up to an hour before or after.
bool sameTime(Moment a, Moment b) {
  if (b.end <= b.start) (a, b) = (b, a);
  if (a.end <= a.start) {
    const hour = 3600000;
    return b.end > b.start &&
        a.start >= b.start - hour &&
        a.start <= b.end + hour;
  }
  return 2 * overlap(a, b) >= min(a.end - a.start, b.end - b.start);
}

int overlap(Moment a, Moment b) =>
    max(0, min(a.end, b.end) - max(a.start, b.start));

/// Splits the days from [from] to [to] into parts of at most [days].
Iterable<(String, String)> dayRanges(String from, String to, int days) sync* {
  for (var start = from; start.compareTo(to) <= 0;) {
    final next = addDays(start, days);
    yield (start, next.compareTo(to) > 0 ? to : addDays(next, -1));
    start = next;
  }
}
