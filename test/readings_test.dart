import 'package:fittodo/core/readings.dart';
import 'package:flutter_test/flutter_test.dart';

int at(int hour, [int minute = 0]) => (hour * 60 + minute) * 60000;

void main() {
  test('Garmin: a run', () {
    final [r] = garminWorkouts([
      {
        'activityId': 17,
        'activityType': {'typeKey': 'running'},
        'beginTimestamp': 1000,
        'duration': 1800.5,
        'elapsedDuration': 1900.0,
        'distance': 5012.3,
        'calories': 100.0,
        'averageHR': 150.0,
        'maxHR': null,
        'steps': 0,
        'summarizedExerciseSets': null,
      },
    ]);
    expect((r.id, r.kind, r.start, r.end), ('17', 'running', 1000, 1901000));
    expect(r.values, {
      Stat.time: 1800.5,
      Stat.distance: 5012.3,
      Stat.energy: closeTo(418.4, .001),
      Stat.pulse: 150,
    });
  });

  test('Garmin: exercises are parts of the workout', () {
    final [whole, bench] = garminWorkouts([
      {
        'activityId': 18,
        'activityType': {'typeKey': 'strength_training'},
        'beginTimestamp': 0,
        'duration': 3600,
        'summarizedExerciseSets': [
          for (final (reps, weight) in [(10, 60000.0), (5, 80000.0)])
            {
              'category': 'BENCH_PRESS',
              'reps': reps,
              'duration': 30000.0,
              'maxWeight': weight,
            },
          {'category': null, 'reps': 3},
        ],
      },
    ]);
    expect(whole.values, {Stat.time: 3600});
    expect((bench.id, bench.kind), ('18/BENCH_PRESS', 'bench_press'));
    expect(bench.values, {Stat.reps: 15, Stat.time: 60, Stat.weight: 80000});
  });

  test('Garmin: totals of a day', () {
    final [day] = garminDays({
      'data': [
        {
          'calendarDate': '2027-01-04',
          'movement': {
            'steps': {'value': 8000, 'distanceInMeters': 6100},
          },
          'heartRate': {'restingValue': 52},
          'intensityMinutes': {'moderate': 10, 'vigorous': null},
        },
      ],
    });
    expect(day.day, isNotNull);
    expect(day.values, {
      Stat.steps: 8000,
      Stat.distance: 6100,
      Stat.restPulse: 52,
      Stat.intensity: 600,
    });
    expect(garminDays({}), isEmpty);
    final [sleep] = garminSleep([
      {'calendarDate': '2027-01-04', 'sleepTimeSeconds': 27000},
    ]);
    expect(sleep.values, {Stat.sleep: 27000});
    for (final weight in [81.5, 81500]) {
      final [w] = garminWeights({
        'dailyWeightSummaries': [
          {
            'summaryDate': '2027-01-04',
            'latestWeight': {'weight': weight},
          },
        ],
      });
      expect(w.values, {Stat.weight: 81500});
    }
  });

  test('Strava', () {
    final [r] = stravaWorkouts([
      {
        'id': 99,
        'sport_type': 'TrailRun',
        'start_date': '2027-01-04T10:00:00Z',
        'elapsed_time': 3700,
        'moving_time': 3600,
        'distance': 10000.0,
        'total_elevation_gain': 210.0,
      },
    ]);
    expect((r.id, r.kind), ('99', 'trail_run'));
    expect(r.end - r.start, 3700000);
    expect(r.start, DateTime.utc(2027, 1, 4, 10).millisecondsSinceEpoch);
    expect(r.values, {Stat.time: 3600, Stat.distance: 10000, Stat.climb: 210});
    expect(kindLabel('trail_run'), 'Trailrunning');
    expect(kindLabel('ice_skating'), 'Ice skating');
  });

  test('the same time', () {
    Moment m(int start, int end) => (start: start, end: end);
    final run = m(at(10), at(11));
    expect(sameTime(run, m(at(10, 5), at(11, 5))), isTrue);
    expect(sameTime(run, m(at(10, 20), at(10, 30))), isTrue);
    expect(sameTime(run, m(at(10, 31), at(12))), isFalse);
    expect(sameTime(run, m(at(11), at(12))), isFalse);
    // Without a length.
    expect(sameTime(run, m(at(11, 59), at(11, 59))), isTrue);
    expect(sameTime(m(at(8, 59), at(8, 59)), run), isFalse);
    expect(sameTime(m(at(10), at(10)), m(at(10), at(10))), isFalse);
  });

  test('days in parts', () {
    expect(dayRanges('2027-01-01', '2027-01-07', 3), [
      ('2027-01-01', '2027-01-03'),
      ('2027-01-04', '2027-01-06'),
      ('2027-01-07', '2027-01-07'),
    ]);
  });
}
