import 'dart:convert';
import 'dart:math';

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

    var busy = '', expiry = '';

    Garmin garmin({int workouts = 1, int? status}) => Garmin(
      store,
      MockClient((r) async {
        asked.add(r);
        final path = r.url.path, query = r.url.queryParameters;
        if (path.endsWith('/token')) {
          if (r.headers['Authorization'] != 'ApiKey test-key') {
            return Response('', 401);
          }
          return Response(valid = 'token${++tokens}$expiry', 200);
        }
        if (status != null) return Response(busy, status);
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
      busy = expiry = '';
      await store.setLocal('garmin.key', 'test-key');
    });

    test('all pages, long ranges in parts, one token', () async {
      final all = await garmin(workouts: 150).read('2027-01-01', '2027-02-05');
      expect(all.where((r) => r.day == null), hasLength(150));
      expect(
        {for (final r in all.where((r) => r.day != null)) r.id: r.values},
        {
          '2027-01-31': {Stat.sleep: 60},
          '2027-02-05': {Stat.sleep: 60, Stat.water: 500},
        },
      );
      expect(asked.where((r) => r.url.path.endsWith('/token')), hasLength(1));
      expect(asked, hasLength(7), reason: '2 pages, 2 months of sleep');
    });

    test('asks one after the other', () async {
      var open = 0, most = 0;
      final service = Garmin(
        store,
        MockClient((r) async {
          most = max(most, ++open);
          await Future<void>.delayed(Duration.zero);
          open--;
          return r.url.path.endsWith('/token')
              ? Response('token', 200)
              : Response('', 204);
        }),
      );
      await service.read('2025-01-01', '2027-02-05');
      expect(most, 1);
    });

    test('keeps the token until shortly before it ends', () async {
      Future<int> minutes(Duration left) async {
        final end = DateTime.now().add(left).millisecondsSinceEpoch ~/ 1000;
        final body = base64Url.encode(utf8.encode('{"exp":$end}'));
        expiry = '.${body.replaceAll('=', '')}.x';
        await store.setLocal('garmin.token', null);
        await garmin().read('2027-01-01', '2027-01-02');
        final until = (await store.local('garmin.token'))!.split('|').first;
        return ((int.parse(until) - DateTime.now().millisecondsSinceEpoch) /
                60000)
            .round();
      }

      expect(await minutes(const Duration(hours: 24)), 23 * 60);
      expect(await minutes(const Duration(minutes: 40)), 40);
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
        fails('Zu viele Abrufe'),
      );
      busy = '{"message": "Too many requests", "retryInSeconds": 90}';
      await expectLater(
        garmin(status: 429).read('2027-01-01', '2027-01-02'),
        throwsA(
          isA<BusyException>().having(
            (e) => e.after,
            'after',
            const Duration(seconds: 90),
          ),
        ),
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
