import 'dart:convert';

import 'package:fittodo/core/readings.dart';
import 'package:fittodo/data/importer.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/platform/connectors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';

import 'helpers.dart';

void main() {
  late Store store;
  setUp(() async => store = (await Harness.create()).store);

  Matcher fails(String message) => throwsA(
    isA<ConnectorException>().having((e) => e.message, 'message', message),
  );

  group('Garmin', () {
    late List<Request> asked;
    var tokens = 0, valid = '';

    Garmin garmin({int workouts = 1, int? status}) => Garmin(
      store,
      MockClient((r) async {
        asked.add(r);
        final path = r.url.path, query = r.url.queryParameters;
        if (path.endsWith('/token')) {
          if (r.headers['Authorization'] != 'ApiKey test-key') {
            return Response('', 401);
          }
          return Response(valid = 'token${++tokens}', 200);
        }
        if (status != null) return Response('', status);
        if (r.headers['Authorization'] != 'Bearer $valid') {
          return Response('', 401);
        }
        if (path.contains('activities')) {
          final start = int.parse(query['start']!);
          return Response(
            jsonEncode([
              for (var i = start; i < start + 100 && i < workouts; i++)
                {
                  'activityId': i,
                  'activityType': {'typeKey': 'running'},
                  'beginTimestamp': 0,
                  'duration': 60,
                },
            ]),
            200,
          );
        }
        if (path.contains('sleep')) {
          return Response(
            jsonEncode([
              {'calendarDate': query['endDate'], 'sleepTimeSeconds': 60},
            ]),
            200,
          );
        }
        if (path.contains('dailysummaries')) {
          return Response(
            jsonEncode({
              'data': [
                {
                  'calendarDate': query['endDate'],
                  'hydration': {'consumedInFractionalMl': 500},
                },
              ],
            }),
            200,
          );
        }
        return Response('', 204);
      }),
    );

    setUp(() async {
      asked = [];
      await store.setLocal('garmin.key', 'test-key');
    });

    test('all pages, long ranges in parts, one token', () async {
      final all = await garmin(workouts: 150).read('2027-01-01', '2027-02-05');
      expect(all.where((r) => r.day == null), hasLength(150));
      expect(
        {for (final r in all.where((r) => r.day != null)) r.id: r.values},
        {
          '2027-01-30': {Stat.sleep: 60, Stat.water: 500},
          '2027-02-05': {Stat.sleep: 60, Stat.water: 500},
        },
      );
      expect(asked.where((r) => r.url.path.endsWith('/token')), hasLength(1));
    });

    test('an expired token is replaced', () async {
      final service = garmin();
      await service.read('2027-01-01', '2027-01-02');
      valid = 'other';
      expect(await service.read('2027-01-01', '2027-01-02'), hasLength(2));
    });

    test('says what is wrong', () async {
      await expectLater(
        garmin(status: 429).read('2027-01-01', '2027-01-02'),
        fails('Zu viele Abrufe, bitte später'),
      );
      await store.setLocal('garmin.key', 'old');
      await store.setLocal('garmin.token', null);
      await expectLater(
        garmin().read('2027-01-01', '2027-01-02'),
        fails('Der Schlüssel ist falsch oder abgelaufen'),
      );
    });
  });

  group('Strava', () {
    final grants = <Map<String, String>>[];

    Strava strava() => Strava(
      store,
      MockClient((r) async {
        if (r.url.path.endsWith('/token')) {
          grants.add(r.bodyFields);
          return Response(
            jsonEncode({
              'access_token': 'a${grants.length}',
              'refresh_token': 'r${grants.length}',
              'expires_at': 0,
            }),
            200,
          );
        }
        return r.headers['Authorization'] == 'Bearer a${grants.length}'
            ? Response('[]', 200)
            : Response('', 401);
      }),
    );

    setUp(() async {
      grants.clear();
      await store.setLocal(
        'strava.login',
        jsonEncode(['12', 'test-secret', 'state']),
      );
    });

    Uri answer(Map<String, String> query) =>
        Uri(scheme: 'fittodo', host: 'localhost', queryParameters: query);

    test('signs in and always keeps the newest token', () async {
      final service = strava();
      final key = await service.finishLogin(
        answer({
          'code': 'c',
          'scope': 'read,activity:read_all',
          'state': 'state',
        }),
      );
      expect(grants.single, {
        'client_id': '12',
        'client_secret': 'test-secret',
        'grant_type': 'authorization_code',
        'code': 'c',
      });
      await store.setLocal('strava.key', key);
      await service.read('2027-01-01', '2027-01-02');
      await service.read('2027-01-01', '2027-01-02');
      expect(
        [for (final g in grants.skip(1)) g['refresh_token']],
        ['r1', 'r2'],
      );
    });

    test('takes no answers it has not asked for', () async {
      final service = strava();
      await expectLater(
        service.finishLogin(
          answer({'code': 'c', 'scope': 'activity:read_all', 'state': 'x'}),
        ),
        fails('Diese Anmeldung hat nicht hier begonnen'),
      );
      await expectLater(
        service.finishLogin(
          answer({'code': 'c', 'scope': 'read', 'state': 'state'}),
        ),
        fails('Zugriff auf Aktivitäten nicht erlaubt'),
      );
      expect(grants, isEmpty);
    });
  });
}
