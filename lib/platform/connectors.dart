import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:health/health.dart';
import 'package:http/http.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:usage_stats/usage_stats.dart';

import '../core/dates.dart';
import '../core/readings.dart';
import '../core/screen_time.dart';
import '../data/importer.dart';
import '../data/store.dart';
import 'system.dart';

/// The services do not answer pages of others, so browsers have none. What the
/// other devices import arrives there like everything else.
List<Connector> allConnectors(Store store) {
  if (kIsWeb) return const [];
  final http = Client();
  return [
    if (isAndroid) ...[HealthConnect(), ScreenTime(store)],
    Garmin(store, http),
    Strava(store, http),
  ];
}

Object? _decode(Response r) => switch (r.statusCode) {
  200 => r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes)),
  204 => null,
  401 || 403 => throw const ConnectorException('Zugang abgelehnt'),
  429 => throw BusyException(_retry(r)),
  final code => throw ConnectorException('Fehler $code'),
};

/// Garmin says it in the body, others in the header.
Duration? _retry(Response r) {
  final seconds =
      int.tryParse(r.headers['retry-after'] ?? '') ??
      int.tryParse(
        RegExp(r'"retryInSeconds"\s*:\s*"?(\d+)').firstMatch(r.body)?[1] ?? '',
      );
  return seconds == null ? null : Duration(seconds: seconds);
}

const _patience = Duration(seconds: 30);

/// The user's own data through Garmin's Personal API. The key is exchanged for
/// a token that lasts a day. Garmin limits requests without saying how many are
/// fine, so this makes few of them, one after the other.
class Garmin extends Connector {
  Garmin(this.store, this.http);
  final Store store;
  final Client http;

  static const _host = String.fromEnvironment(
    'GARMIN',
    defaultValue: 'https://personal.connectapi.garmin.com',
  );
  static final keyPage = Uri.parse(
    'https://connect.garmin.com/app/settings/personalApiToken',
  );

  @override
  String get id => 'garmin';
  @override
  List<Stat> get daily => const [
    Stat.steps, Stat.distance, Stat.floors, Stat.energy, Stat.restPulse, //
    Stat.intensity, Stat.sleep, Stat.weight, Stat.water,
  ];

  /// Every run takes at least four requests.
  @override
  Duration get pause => const Duration(hours: 3);

  @override
  Future<List<Reading>> read(String from, String to) async {
    final result = <Reading>[];
    const page = 100;
    for (var start = 0; ; start += page) {
      final part =
          await _get('activitylist-service/activities/search/activities', {
            'start': '$start',
            'limit': '$page',
            'startDate': from,
            'endDate': to,
          }) as List? ??
          const [];
      result.addAll(garminWorkouts(part));
      if (part.length < page) break;
    }
    // The longest ranges Garmin answers.
    for (final (a, b) in dayRanges(from, to, 365)) {
      final days = await _get('usersummary-service/v2/dailysummaries', {
        'startDate': a,
        'endDate': b,
      });
      if (days is Map<String, dynamic>) result.addAll(garminDays(days));
      final weights = await _get('weight-service/weight/range/$a/$b', {
        'includeAll': 'true',
      });
      if (weights is Map<String, dynamic>) {
        result.addAll(garminWeights(weights));
      }
    }
    for (final (a, b) in dayRanges(from, to, 31)) {
      final sleep = await _get(
        'sleep-service/sleep/dailySleepSummariesByDate',
        {'startDate': a, 'endDate': b},
      );
      if (sleep is List) result.addAll(garminSleep(sleep));
    }
    return joinDays(result);
  }

  Future<Object?> _get(String path, Map<String, String> query) async {
    Future<Response> ask() async => http
        .get(
          Uri.parse('$_host/$path').replace(queryParameters: query),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer ${await _token()}',
          },
        )
        .timeout(_patience);
    var response = await ask();
    if (response.statusCode == 401) {
      await store.setLocal('garmin.token', null);
      response = await ask();
    }
    return _decode(response);
  }

  /// Garmin limits exchanging the key even more, so the token is kept until
  /// shortly before it ends.
  Future<String> _token() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (await store.local('garmin.token') case final kept?) {
      final [until, token] = kept.split('|');
      if (now < int.parse(until)) return token;
    }
    final response = await http
        .post(
          Uri.parse(
            '$_host/personalapitoken-service/personal-api/personal-api-key/token',
          ),
          headers: {
            'Accept': '*/*',
            'Authorization': 'ApiKey ${await store.local('garmin.key')}',
          },
        )
        .timeout(_patience);
    if (response.statusCode case 400 || 401 || 403) {
      throw const ConnectorException(
        'Der Schlüssel ist falsch oder abgelaufen',
      );
    }
    if (response.statusCode != 200) _decode(response);
    final token = response.body.trim();
    final end = _endOf(token) ?? now + 24 * _hour;
    final until = end - _hour > now ? end - _hour : end;
    await store.setLocal('garmin.token', '$until|$token');
    return token;
  }

  static const _hour = 3600000;

  /// When [token] says it ends. That can be sooner than a day, with the key.
  static int? _endOf(String token) {
    try {
      final body = base64Url.decode(base64Url.normalize(token.split('.')[1]));
      final json = jsonDecode(utf8.decode(body)) as Map;
      return (json['exp'] as int) * 1000;
    } catch (_) {
      return null;
    }
  }
}

/// Totals of one day from different requests become one reading.
List<Reading> joinDays(List<Reading> all) => [
  ...all.where((r) => r.day == null),
  for (final MapEntry(key: day, value: parts) in groupBy(
    all.where((r) => r.day != null),
    (r) => r.id,
  ).entries)
    Reading.day(day, {for (final p in parts) ...p.values}),
];

/// Workouts through an API application of the user's own.
class Strava extends Connector {
  Strava(this.store, this.http);
  final Store store;
  final Client http;

  static const _host = String.fromEnvironment(
    'STRAVA',
    defaultValue: 'https://www.strava.com',
  );
  static final keyPage = Uri.parse('https://www.strava.com/settings/api');

  @override
  String get id => 'strava';
  @override
  List<Stat> get daily => const [];

  @override
  Future<List<Reading>> read(String from, String to) async {
    final result = <Reading>[];
    const page = 200;
    int seconds(String day) =>
        DateTime.parse(day).millisecondsSinceEpoch ~/ 1000;
    for (var number = 1; ; number++) {
      final part =
          _decode(
            await http
                .get(
                  Uri.parse('$_host/api/v3/athlete/activities').replace(
                    queryParameters: {
                      'after': '${seconds(from) - 1}',
                      'before': '${seconds(addDays(to, 1))}',
                      'page': '$number',
                      'per_page': '$page',
                    },
                  ),
                  headers: {'Authorization': 'Bearer ${await _token()}'},
                )
                .timeout(_patience),
          ) as List? ??
          const [];
      result.addAll(stravaWorkouts(part));
      if (part.length < page) return result;
    }
  }

  Future<String> _token() async {
    final key = jsonDecode((await store.local('strava.key'))!) as Map;
    final left =
        (key['expires'] as int) * 1000 - DateTime.now().millisecondsSinceEpoch;
    if (left > 60000) return key['access'] as String;
    final next = await _authorize('${key['client']}', '${key['secret']}', {
      'grant_type': 'refresh_token',
      'refresh_token': '${key['refresh']}',
    });
    // The old refresh token is worthless from now on.
    await store.setLocal('strava.key', jsonEncode(next));
    return next['access']! as String;
  }

  Future<Map<String, Object?>> _authorize(
    String client,
    String secret,
    Map<String, String> grant,
  ) async {
    final response = await http
        .post(
          Uri.parse('$_host/oauth/token'),
          body: {'client_id': client, 'client_secret': secret, ...grant},
        )
        .timeout(_patience);
    if (response.statusCode case 400 || 401 || 403) {
      throw const ConnectorException(
        'Anmeldung abgelehnt, bitte neu verbinden',
      );
    }
    final json = _decode(response)! as Map;
    return {
      'client': client,
      'secret': secret,
      'access': json['access_token'],
      'refresh': json['refresh_token'],
      'expires': json['expires_at'],
    };
  }

  /// Opens the browser to ask for access. Android brings the answer back with
  /// a link to the app, see [finishLogin]. Elsewhere a server on this computer
  /// waits for it, which is what this returns.
  Future<Uri?> login(String client, String secret) async {
    final random = Random.secure();
    final state = [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    // Android may close the app while the browser is open.
    await store.setLocal('strava.login', jsonEncode([client, secret, state]));
    final server = isAndroid
        ? null
        : await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    try {
      await launchUrl(
        mode: LaunchMode.externalApplication,
        Uri.parse('$_host/oauth/${server == null ? 'mobile/' : ''}authorize')
            .replace(
              queryParameters: {
                'client_id': client,
                'redirect_uri': server == null
                    ? '$appScheme://localhost/strava'
                    : 'http://localhost:${server.port}/strava',
                'response_type': 'code',
                'approval_prompt': 'auto',
                'scope': 'activity:read_all',
                'state': state,
              },
            ),
      );
      if (server == null) return null;
      await for (final request in server.timeout(const Duration(minutes: 5))) {
        request.response.headers.contentType = ContentType.html;
        request.response.write('Fertig, zurück zu FitTODO.');
        await request.response.close();
        // Browsers also ask for an icon.
        if (request.uri.path == '/strava') return request.uri;
      }
    } on TimeoutException {
      // Nobody answered.
    } finally {
      await server?.close(force: true);
    }
    return null;
  }

  /// Turns the answer of the browser into the key to keep.
  Future<String> finishLogin(Uri answer) async {
    final login = await store.local('strava.login');
    if (login == null) throw const ConnectorException('Anmeldung abgelaufen');
    final [client, secret, state] = (jsonDecode(login) as List).cast<String>();
    final query = answer.queryParameters, code = query['code'];
    if (query['state'] != state) {
      throw const ConnectorException('Diese Anmeldung hat nicht hier begonnen');
    }
    if (code == null || !'${query['scope']}'.contains('activity:')) {
      throw const ConnectorException('Zugriff auf Aktivitäten nicht erlaubt');
    }
    await store.setLocal('strava.login', null);
    return jsonEncode(
      await _authorize(client, secret, {
        'grant_type': 'authorization_code',
        'code': code,
      }),
    );
  }
}

/// What other apps on this phone share. Android only.
class HealthConnect extends Connector {
  final _health = Health();

  /// What Health Connect sums up itself, without counting the steps of phone
  /// and watch twice. In the units it uses.
  static const _sums = {
    HealthDataType.STEPS: (Stat.steps, 1),
    HealthDataType.DISTANCE_DELTA: (Stat.distance, 1),
    HealthDataType.ACTIVE_ENERGY_BURNED: (Stat.energy, kcal),
    HealthDataType.WATER: (Stat.water, 1000),
  };

  /// What is measured once, so the last one of the day counts.
  static const _latest = {
    HealthDataType.RESTING_HEART_RATE: (Stat.restPulse, 1),
    HealthDataType.WEIGHT: (Stat.weight, 1000),
  };

  static final _types = [
    HealthDataType.WORKOUT,
    HealthDataType.HEART_RATE,
    HealthDataType.SLEEP_SESSION,
    // Needed for the energy of a workout.
    HealthDataType.TOTAL_CALORIES_BURNED,
    ..._sums.keys,
    ..._latest.keys,
  ];

  @override
  bool get local => true;
  @override
  String get id => 'health';
  @override
  List<Stat> get daily => const [
    Stat.steps, Stat.distance, Stat.energy, Stat.restPulse, //
    Stat.sleep, Stat.weight, Stat.water,
  ];

  /// Asks for access to the values, to older ones and in the background.
  Future<bool> connect() async {
    if (!await _health.isHealthConnectAvailable()) {
      await _health.installHealthConnect();
      return false;
    }
    if (!await _health.requestAuthorization(_types)) return false;
    if (await _health.isHealthDataHistoryAvailable()) {
      await _health.requestHealthDataHistoryAuthorization();
    }
    if (await _health.isHealthDataInBackgroundAvailable()) {
      await _health.requestHealthDataInBackgroundAuthorization();
    }
    return true;
  }

  @override
  Future<List<Reading>?> read(String from, String to) async {
    final open =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (!open && !await _health.isHealthDataInBackgroundAuthorized()) {
      return null;
    }
    try {
      await _health.configure();
      return await _read(DateTime.parse(from), DateTime.parse(addDays(to, 1)));
    } on HealthException catch (e) {
      throw ConnectorException(switch (e.errorCode) {
        HealthErrorCode.permissionDenied => 'Kein Zugriff erlaubt',
        HealthErrorCode.rateLimitExceeded => 'Zu viele Abrufe, bitte später',
        _ => 'Health Connect antwortet nicht',
      });
    }
  }

  Future<List<Reading>> _read(DateTime start, DateTime end) async {
    final now = DateTime.now();
    final until = end.isAfter(now) ? now : end;
    final points = await _health.getHealthDataFromTypes(
      types: [
        HealthDataType.WORKOUT,
        HealthDataType.SLEEP_SESSION,
        ..._latest.keys,
      ],
      startTime: start,
      endTime: until,
    );
    final result = <Reading>[];
    final days = <String, Map<Stat, num?>>{};
    // Several apps may have recorded the same night.
    final nights = <(String, String), double>{};
    for (final p in points.sortedBy((p) => p.dateTo)) {
      final day = days[dayOf(p.dateTo)] ??= {};
      switch (p.value) {
        case final WorkoutHealthValue w:
          final pulse = await _health.getHealthIntervalDataFromTypes(
            startDate: p.dateFrom,
            endDate: p.dateTo,
            types: const [HealthDataType.HEART_RATE],
            interval: max(1, p.dateTo.difference(p.dateFrom).inSeconds + 1),
          );
          result.add(
            Reading(
              p.uuid,
              w.workoutActivityType.name.toLowerCase(),
              p.dateFrom.millisecondsSinceEpoch,
              p.dateTo.millisecondsSinceEpoch,
              {
                Stat.time: p.dateTo.difference(p.dateFrom).inSeconds,
                Stat.distance: w.totalDistance,
                Stat.energy: (w.totalEnergyBurned ?? 0) * kcal,
                Stat.steps: w.totalSteps,
                Stat.pulse: pulse.firstOrNull?.number,
              },
            ),
          );
        case _ when p.type == HealthDataType.SLEEP_SESSION:
          final night = (dayOf(p.dateTo), p.sourceName);
          nights[night] =
              (nights[night] ?? 0) + p.dateTo.difference(p.dateFrom).inSeconds;
          day[Stat.sleep] = max(day[Stat.sleep] ?? 0, nights[night]!);
        case _:
          if (_latest[p.type] case (final stat, final factor)) {
            day[stat] = p.number * factor;
          }
      }
    }
    // Days are longer or shorter when the clocks change.
    final starts = [for (var d = start; d.isBefore(until); d = _next(d)) d];
    for (final part in starts.splitBetween((a, b) => _hours(a) != _hours(b))) {
      final sums = await _health.getHealthIntervalDataFromTypes(
        startDate: part.first,
        endDate: _next(part.last),
        types: [..._sums.keys],
        interval: _hours(part.first) * 3600,
      );
      for (final p in sums) {
        final (stat, factor) = _sums[p.type]!;
        (days[dayOf(p.dateFrom)] ??= {})[stat] = p.number * factor;
      }
    }
    return [
      ...result,
      for (final MapEntry(key: day, value: values) in days.entries)
        Reading.day(day, values),
    ];
  }

  static DateTime _next(DateTime d) => DateTime(d.year, d.month, d.day + 1);
  static int _hours(DateTime d) => _next(d).difference(d).inHours;
}

/// How long each app was in front on this phone. Every phone adds its own
/// share. Android only.
class ScreenTime extends Connector {
  ScreenTime(this.store);
  final Store store;

  /// Android forgets single events after about a week.
  static const _reach = 10;

  @override
  bool get local => true;
  @override
  String get id => 'screen';
  @override
  List<Stat> get daily => const [Stat.screen];

  /// Opens the settings if needed and waits for the way back.
  Future<bool> connect() async {
    if (await UsageStats.checkUsagePermission() ?? false) return true;
    final back = Completer<void>();
    final listener = AppLifecycleListener(
      onResume: () => back.isCompleted ? null : back.complete(),
    );
    await UsageStats.openUsageAccessSettings();
    await back.future;
    listener.dispose();
    return await UsageStats.checkUsagePermission() ?? false;
  }

  @override
  Future<List<Reading>> read(String from, String to) async {
    if (!(await UsageStats.checkUsagePermission() ?? false)) {
      throw const ConnectorException('Kein Nutzungszugriff erlaubt');
    }
    final db = store.db, now = DateTime.now();
    final setting = await (db.select(
      db.settings,
    )..where((s) => s.id.equals('dayStart'))).getSingleOrNull();
    final startHour = int.tryParse(setting?.value ?? '') ?? 0;
    final today = todayAt(now, startHour);

    // Days that are over stay as they were read first. Null if Android had
    // already forgotten a part.
    final days = <String, Map<String, double>?>{
      for (final MapEntry(:key, :value) in (jsonDecode(
        await store.local('screen.days') ?? '{}',
      ) as Map).entries)
        key as String: (value as Map?)?.map(
          (app, seconds) =>
              MapEntry(app as String, (seconds as num).toDouble()),
        ),
    };
    final missing = [
      for (var i = -_reach; i < 0; i++)
        if (!days.containsKey(addDays(today, i))) addDays(today, i),
      today,
    ];
    final first = startOf(missing.first, startHour);
    final events = [
      for (final e in await UsageStats.queryEvents(
        // Something from before shows that nothing is missing.
        DateTime.fromMillisecondsSinceEpoch(first - 2 * 86400000),
        now,
      ))
        if (!_isHome(e.packageName ?? ''))
          (
            type: int.parse(e.eventType ?? '0'),
            at: int.parse(e.timeStamp ?? '0'),
            app: e.packageName ?? '',
            screen: e.className ?? '',
          ),
    ];
    final used = screenTime(
      events,
      now: now.millisecondsSinceEpoch,
      startHour: startHour,
    );
    for (final day in missing) {
      final whole =
          events.isNotEmpty && events.first.at < startOf(day, startHour);
      days[day] = whole || day == today
          ? {
              for (final MapEntry(:key, :value) in (used[day] ?? {}).entries)
                key: value.floorToDouble(),
            }
          : null;
    }
    final oldest = addDays(today, -90);
    await store.setLocal(
      'screen.days',
      jsonEncode({
        for (final MapEntry(:key, :value) in days.entries)
          if (key != today && key.compareTo(oldest) >= 0) key: value,
      }),
    );

    final names = await _names({for (final d in days.values) ...?d?.keys});
    final device = await store.local('device');
    return [
      for (final MapEntry(key: day, value: apps) in days.entries)
        if (day.compareTo(from) >= 0 && day.compareTo(to) <= 0)
          for (final MapEntry(key: app, value: seconds) in (apps ?? {}).entries)
            Reading(
              '$day/$device/${_kind(app)}',
              _kind(app),
              0,
              0,
              {app == allApps ? Stat.screen : Stat.time: seconds},
              day: day,
              note: names[_kind(app)] ?? '',
            ),
    ];
  }

  /// Dots separate parts of stored ids.
  static String _kind(String app) =>
      app == allApps ? Reading.dayKind : app.replaceAll('.', '-');

  /// What is in front while nothing is open.
  static bool _isHome(String app) =>
      app.contains('launcher') || app == 'com.android.systemui';

  Future<Map<String, String>> _names(Set<String> apps) async {
    final names = (jsonDecode(await store.local('screen.names') ?? '{}') as Map)
        .cast<String, String>();
    final unknown = [
      for (final a in apps)
        if (a != allApps && !names.containsKey(_kind(a))) a,
    ];
    if (unknown.isEmpty) return names;
    for (final app in unknown) {
      final name = (await UsageStats.getAppInfo(app))?.appName;
      // Not installed any more
      names[_kind(app)] = name == null || name.isEmpty ? app : name;
    }
    await store.setLocal('screen.names', jsonEncode(names));
    return names;
  }
}

extension on HealthDataPoint {
  num get number => (value as NumericHealthValue).numericValue;
}
