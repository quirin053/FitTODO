import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show ClientException;
import 'package:uuid/uuid.dart';

import '../core/dates.dart';
import '../core/readings.dart';
import 'db.dart';
import 'ledger.dart';
import 'providers.dart';
import 'store.dart';
import 'tracking.dart';

/// Names of all connectors by id. If two deliver the same, the first counts.
const connectorNames = {
  'garmin': 'Garmin',
  'strava': 'Strava',
  'health': 'Health Connect',
  'screen': 'Bildschirmzeit',
};

final _ranks = [...connectorNames.keys];

/// A built-in service values can be imported from.
abstract class Connector {
  String get id;
  String get name => connectorNames[id]!;

  /// What a single day can bring there.
  List<Stat> get daily;

  /// Least time between two runs nobody asked for. Shorter than what lies
  /// between two in the background, which are 15 minutes apart.
  Duration get pause => const Duration(minutes: 10);

  /// Whether this only asks the phone, which can be tried again at any time.
  bool get local => false;

  /// Everything between two days, both included. Null if this has to wait
  /// until the app is open.
  Future<List<Reading>?> read(String from, String to);
}

/// Shown to the user as it is.
class ConnectorException implements Exception {
  const ConnectorException(this.message);
  final String message;
}

/// The service wants to be left alone for a while.
class BusyException extends ConnectorException {
  const BusyException([this.after]) : super('Zu viele Abrufe');

  /// How long, if it said so.
  final Duration? after;
}

/// After [count] failures in a row nothing is asked before [until]. Somebody
/// who does not want to wait can try earlier, unless the service itself is
/// [busy].
typedef Wait = ({DateTime until, int count, bool busy});

Wait? _wait(String? json) {
  if (json == null) return null;
  final [until, count, busy] = jsonDecode(json) as List;
  return (
    until: DateTime.fromMillisecondsSinceEpoch(until as int),
    count: count as int,
    busy: busy as bool,
  );
}

final connectorsProvider = Provider<List<Connector>>((_) => const []);

final linksProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.links)..where((l) => l.deleted.not())).watch().map(
    (all) => {for (final l in all) l.id: l},
  );
});

/// First day to import.
final sinceProvider = Provider.family<String?, String>(
  (ref, id) => ref.watch(settingsProvider).value?['since:$id'],
);

/// What this device knows about a connector. Keys never leave it.
typedef Connection = ({
  bool on,
  DateTime? last,
  String? error,
  Wait? wait,

  /// Latest value and its day by "kind.stat".
  Map<String, (double, String)> found,

  /// What the service calls its kinds, where that is not known otherwise.
  Map<String, String> names,
});

final connectionProvider = StreamProvider.autoDispose
    .family<Connection, String>((ref, id) {
      final db = ref.watch(storeProvider).db;
      return (db.select(
        db.locals,
      )..where((l) => l.key.like('$id.%'))).watch().map((rows) {
        final all = {for (final r in rows) r.key.split('.').last: r.value};
        final last = jsonDecode(all['last'] ?? '{}') as Map;
        return (
          on: all['key'] != null,
          last: last['at'] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(last['at'] as int),
          error: all['error'],
          wait: _wait(all['wait']),
          found: _found(all['found']),
          names: (jsonDecode(all['names'] ?? '{}') as Map).cast(),
        );
      });
    });

Map<String, (double, String)> _found(String? json) => {
  for (final MapEntry(:key, :value)
      in (jsonDecode(json ?? '{}') as Map).entries)
    key as String: ((value as List)[0] as double, value[1] as String),
};

final importer = Provider(Importer.new);

/// Turns readings of the connectors into entries, as far as they are linked to
/// a metric. Ids follow from the reading, so importing again changes nothing,
/// on this device or another.
class Importer {
  Importer(this.ref);
  final Ref ref;

  /// After the first failure. Doubles with each further one.
  static const _firstWait = Duration(minutes: 15);
  static const _longestWait = Duration(days: 1);

  /// Long imports keep what they have after each of these parts, in days.
  static const _part = 365;
  static const _day = 86400000;

  Future<void> _run = Future.value();

  /// Everything since a day, for trying out links without a new request.
  final _latest = <String, (String, Map<String, Reading>)>{};

  Store get store => ref.read(storeProvider);
  Db get db => store.db;

  /// Asks all connected services, or [only] one, for what may be new. Not too
  /// often, unless somebody wants it [now]. With [all] for everything again.
  Future<void> run({String? only, bool now = false, bool all = false}) =>
      _run = _run.then((_) async {
        for (final c in ref.read(connectorsProvider)) {
          if (only != null && c.id != only) continue;
          if (await store.local('${c.id}.key') == null) continue;
          await _loaded;
          try {
            await _import(c, asked: now || all, all: all);
          } on ConnectorException catch (e) {
            await _failed(c, e.message, busy: e is BusyException ? e : null);
          } on ClientException {
            await _offline(c);
          } on IOException {
            await _offline(c);
          } on TimeoutException {
            await _failed(c, 'Keine Antwort');
          } catch (e) {
            // A service may change what it sends.
            await _failed(c, 'Unerwartete Antwort');
            await store.log('${c.name}: ${e.runtimeType}');
          }
        }
      });

  /// Sums and rewards are wrong as long as one of these is missing.
  late final _loaded = Future.wait([
    for (final p in [
      settingsProvider,
      metricsProvider,
      activitiesProvider,
      rowsProvider,
    ])
      _load(p),
  ]);

  Future<void> _load<T>(StreamProvider<T> provider) {
    ref.listen(provider, (_, _) {});
    return ref.read(provider.future);
  }

  /// The service was not even reached, so there is no need to wait.
  Future<void> _offline(Connector c) => _stopped(c, 'Keine Verbindung');

  Future<void> _stopped(Connector c, String error) async {
    await store.setLocal('${c.id}.tried', null);
    await store.setLocal('${c.id}.error', error);
  }

  Future<void> _failed(Connector c, String error, {BusyException? busy}) async {
    if (c.local) return _stopped(c, error);
    final count = _wait(await store.local('${c.id}.wait'))?.count ?? 0;
    // Beyond 7 doublings it is more than a day anyway.
    var wait = _firstWait * (1 << min(count, 7));
    if (wait > _longestWait) wait = _longestWait;
    if (busy?.after case final after? when after > wait) wait = after;
    await store.setLocal(
      '${c.id}.wait',
      jsonEncode([
        DateTime.now().add(wait).millisecondsSinceEpoch,
        count + 1,
        busy != null,
      ]),
    );
    await _stopped(c, error);
  }

  Future<void> _import(
    Connector c, {
    required bool asked,
    required bool all,
  }) async {
    final since = await _since(c.id), now = DateTime.now();
    final links = await _links();
    // Changed links also concern what was already imported.
    final plan = jsonEncode([
      since,
      for (final l in links.values.sortedBy((l) => l.id))
        if (l.id.startsWith('${c.id}:') && betterThan(links, l) == null)
          [l.id, l.activityId, l.metricId],
    ]);
    final last = jsonDecode(await store.local('${c.id}.last') ?? '{}') as Map;
    final same = last['plan'] == plan && !all;
    final tried = int.parse(await store.local('${c.id}.tried') ?? '0');
    final wait = _wait(await store.local('${c.id}.wait'));
    final blocked =
        wait != null && now.isBefore(wait.until) && (wait.busy || !asked);
    if (blocked ||
        !asked && now.millisecondsSinceEpoch - tried < c.pause.inMilliseconds) {
      if (same) return;
      if (_latest[c.id] case (final from, final known) when from == since) {
        await take(c.id, known.values);
        return _keep(c, last['at'] as int, plan);
      }
      if (blocked) return;
    }

    // Watches often deliver days later.
    final from = same
        ? addDays(
            dayOf(DateTime.fromMillisecondsSinceEpoch(last['at'] as int)),
            -7,
          )
        : since;
    // Goes on where a long import was interrupted.
    final part = jsonDecode(await store.local('${c.id}.part') ?? '[]') as List;
    final resumed = !same && part.firstOrNull == plan;
    final start = resumed
        ? addDays(part.last as String, 1)
        : from.compareTo(since) < 0
        ? since
        : from;
    // Before asking, so the app and its background work do not both ask.
    await store.setLocal('${c.id}.tried', '${now.millisecondsSinceEpoch}');
    final found = <String, Reading>{};
    for (final (a, b) in dayRanges(start, dayOf(now), _part)) {
      final readings = await c.read(a, b);
      if (readings == null) return store.setLocal('${c.id}.tried', null);
      found.addAll({for (final r in readings) r.id: r});
      await take(c.id, readings);
      await _remember(c.id, readings);
      if (!same) await store.setLocal('${c.id}.part', jsonEncode([plan, b]));
    }
    if (same) {
      _latest[c.id]?.$2.addAll(found);
    } else if (resumed) {
      _latest.remove(c.id);
    } else {
      _latest[c.id] = (since, found);
    }
    await _keep(c, now.millisecondsSinceEpoch, plan);
    for (final key in ['part', 'wait', 'error']) {
      await store.setLocal('${c.id}.$key', null);
    }
  }

  Future<void> _keep(Connector c, int at, String plan) =>
      store.setLocal('${c.id}.last', jsonEncode({'at': at, 'plan': plan}));

  /// Keeps [key] on this device and gets everything for the first time.
  Future<void> connect(String id, String key) async {
    if (ref.read(sinceProvider(id)) == null) {
      await store.write([
        SettingsCompanion(id: Value('since:$id'), value: Value(_monthAgo())),
      ]);
    }
    await store.setLocal('$id.key', key);
    await store.setLocal('$id.wait', null);
    await run(only: id, all: true);
  }

  /// Entries and links stay.
  Future<void> disconnect(String id) =>
      (db.delete(db.locals)..where((l) => l.key.like('$id.%'))).go();

  static String _monthAgo() => addDays(dayOf(DateTime.now()), -30);

  Future<String> _since(String id) async =>
      (await (db.select(
        db.settings,
      )..where((s) => s.id.equals('since:$id'))).getSingleOrNull())?.value ??
      _monthAgo();

  Future<Map<String, Link>> _links() async => {
    for (final l in await (db.select(
      db.links,
    )..where((l) => l.deleted.not())).get())
      l.id: l,
  };

  /// The link of a better source to the same total of a day. Two of them would
  /// count every step twice.
  static Link? betterThan(Map<String, Link> links, Link link) {
    final [source, stat] = link.id.split(':');
    const day = '${Reading.dayKind}.';
    if (!stat.startsWith(day)) return null;
    for (final better in _ranks.takeWhile((r) => r != source)) {
      for (final l in links.values) {
        if (l.id.startsWith('$better:$day') &&
            l.activityId == link.activityId &&
            l.metricId == link.metricId) {
          return l;
        }
      }
    }
    return null;
  }

  /// Makes the entries of [readings] equal to what the links say. Whatever was
  /// changed or deleted by hand stays that way.
  Future<void> take(String source, Iterable<Reading> readings) async {
    if (readings.isEmpty) return;
    final links = await _links();
    final present = {
      for (final a in await (db.select(
        db.activities,
      )..where((a) => a.deleted.not() & a.archived.not())).get())
        a.id,
    };
    final olds =
        await (db.select(db.entries)..where(
              (e) =>
                  e.source.isIn([for (final r in readings) '$source:${r.id}']),
            ))
            .get();
    final entries = {for (final e in olds) e.id: e};
    final bySource = groupBy(olds, (e) => e.source);
    final values = await _values(entries.keys);
    final hosts = (await _parts(entries.keys)).keys;
    final startHour = ref.read(dayStartProvider);

    final rows = <Insertable>[];
    for (final r in readings) {
      final wanted = <String, Values>{};
      for (final MapEntry(key: stat, :value) in r.values.entries) {
        final link = links['$source:${r.kind}.${stat.name}'];
        if (link == null || betterThan(links, link) != null) continue;
        (wanted[link.activityId] ??= {})[link.metricId] = value;
      }
      final key = '$source:${r.id}';
      final start = r.day == null
          ? r.start
          : DateTime.parse(r.day!)
                .copyWith(hour: startHour)
                .millisecondsSinceEpoch;
      final end = r.day == null ? r.end : start;
      for (final activity in {
        ...wanted.keys,
        for (final e in bySource[key] ?? <Entry>[]) ?e.activityId,
      }) {
        final id = const Uuid().v5(Namespace.url.value, '$key:$activity');
        final old = entries[id], own = values[id] ?? const [];
        if (old == null ? !present.contains(activity) : _removed(old, own)) {
          continue;
        }
        final byHand = _byHand(own);
        final next = {...?wanted[activity]}
          ..removeWhere((metric, _) => byHand.contains(metric));
        final hidden = old?.mergedInto != null;
        final empty = next.isEmpty && byHand.isEmpty;
        final linked = _linked(links, source, activity);
        final kept = {
          ...byHand,
          // Came from another source.
          if (!empty && hosts.contains(id))
            ..._live(own).keys.whereNot(linked.contains),
        };
        final changes = _fill(id, own, next, kept);
        final gone = hidden || empty;
        if (old != null && old.deleted == gone && changes.isEmpty) continue;
        rows
          ..add(
            old == null
                ? EntriesCompanion(
                    id: Value(id),
                    activityId: Value(activity),
                    startedAt: Value(start),
                    endedAt: Value(end),
                    day: Value(
                      todayAt(
                        DateTime.fromMillisecondsSinceEpoch(start),
                        startHour,
                      ),
                    ),
                    source: Value(key),
                    note: Value(r.note),
                  )
                : EntriesCompanion(id: Value(id), deleted: Value(gone)),
          )
          ..addAll(changes)
          ..addAll(
            gone
                ? await ref.read(ledgerProvider).revoke([id])
                : await _book(id, activity, own, next, kept, end),
          );
      }
    }
    await store.write(rows, auto: true);
    final times = [
      for (final r in readings)
        if (r.day == null) r.start,
    ];
    if (times.isNotEmpty) await settle(times.min, times.max);
  }

  /// Merges what was recorded at the same time. Entries made here come first,
  /// then the better source. The other one is hidden, and its values fill what
  /// the first one lacks.
  Future<Change> settle(int from, int to) async {
    final e = db.entries;
    final near = e.startedAt.isBetweenValues(from - _day, to + _day);
    var change = await _follow(near);
    change = change.then(await _hide(near));
    change = change.then(await _follow(near));
    return change.then(await _complete(near));
  }

  /// Entries merged into one that is hidden itself belong to where that one
  /// went. If it lost its links they are shown again.
  Future<Change> _follow(Expression<bool> near) async {
    final host = db.alias(db.entries, 'host');
    final pairs =
        await (db.select(db.entries).join([
              innerJoin(host, host.id.equalsExp(db.entries.mergedInto)),
            ])..where(near & host.deleted & host.source.equals('').not()))
            .map((row) => (row.readTable(db.entries), row.readTable(host)))
            .get();
    if (pairs.isEmpty) return store.write(const []);
    final values = await _values([
      for (final (e, host) in pairs) ...[e.id, host.id],
    ]);
    final rows = <Insertable>[];
    for (final (e, host) in pairs) {
      if (_removed(host, values[host.id] ?? const [])) continue;
      final own = _live(values[e.id] ?? const []);
      final shown = host.mergedInto == null && own.isNotEmpty;
      rows
        ..add(
          EntriesCompanion(
            id: Value(e.id),
            mergedInto: Value(host.mergedInto),
            deleted: Value(!shown),
          ),
        )
        ..addAll(
          shown
              ? await ref
                    .read(ledgerProvider)
                    .ofEntry(e.id, e.activityId, own, at: e.endedAt)
              : const [],
        );
    }
    return store.write(rows, auto: true);
  }

  Future<Change> _hide(Expression<bool> near) async {
    final e = db.entries, other = db.alias(db.entries, 'other');
    final pairs =
        await (db.select(e).join([
              innerJoin(
                other,
                other.activityId.equalsExp(e.activityId) &
                    other.id.equalsExp(e.id).not() &
                    other.deleted.not() &
                    other.startedAt.isBiggerThan(
                      e.startedAt - const Constant(_day),
                    ) &
                    other.startedAt.isSmallerThan(
                      e.endedAt + const Constant(_day),
                    ) &
                    // Not the total of a day.
                    (other.source.equals('') |
                        other.endedAt.isBiggerThan(other.startedAt)),
              ),
            ])..where(
              near &
                  e.source.equals('').not() &
                  e.deleted.not() &
                  e.endedAt.isBiggerThan(e.startedAt),
            ))
            .map((row) => (row.readTable(e), row.readTable(other)))
            .get();
    // The best match first.
    pairs.sort(
      (a, b) => [
        _rank(a.$2).compareTo(_rank(b.$2)),
        overlap(
          _moment(b.$1),
          _moment(b.$2),
        ).compareTo(overlap(_moment(a.$1), _moment(a.$2))),
        (a.$1.startedAt - a.$2.startedAt).abs().compareTo(
          (b.$1.startedAt - b.$2.startedAt).abs(),
        ),
        a.$2.id.compareTo(b.$2.id),
      ].firstWhere((c) => c != 0, orElse: () => 0),
    );
    // What was entered without a length stands for one workout only.
    final taken = {
      for (final MapEntry(key: id, value: parts) in (await _parts({
        for (final (_, host) in pairs) host.id,
      })).entries)
        for (final p in parts) (id, _source(p)): _workout(p),
    };
    final hosts = <String, String>{};
    for (final (own, host) in pairs) {
      if (hosts.containsKey(own.id) ||
          !_better(host, own) ||
          _workout(host) == _workout(own) ||
          !sameTime(_moment(own), _moment(host))) {
        continue;
      }
      if (host.endedAt == host.startedAt &&
          taken.putIfAbsent((host.id, _source(own)), () => _workout(own)) !=
              _workout(own)) {
        continue;
      }
      hosts[own.id] = host.id;
    }
    return store.write(auto: true, [
      for (final MapEntry(key: id, value: host) in hosts.entries)
        EntriesCompanion(
          id: Value(id),
          deleted: const Value(true),
          mergedInto: Value(host),
        ),
      ...await ref.read(ledgerProvider).revoke([...hosts.keys]),
    ]);
  }

  /// Gives entries what those merged into them know in addition.
  Future<Change> _complete(Expression<bool> near) async {
    final part = db.alias(db.entries, 'part');
    final hosts =
        await (db.select(db.entries)..where(
              (e) =>
                  near &
                  e.deleted.not() &
                  existsQuery(
                    db.select(part)
                      ..where((p) => part.mergedInto.equalsExp(e.id)),
                  ),
            ))
            .get();
    if (hosts.isEmpty) return store.write(const []);
    final parts = await _parts([for (final e in hosts) e.id]);
    final values = await _values([
      for (final e in [...hosts, ...parts.values.expand((all) => all)]) e.id,
    ]);
    final links = await _links();
    final rows = <Insertable>[];
    for (final e in hosts) {
      final own = values[e.id] ?? const <EntryValue>[];
      final kept = {
        ..._byHand(own),
        ..._linked(links, _source(e), e.activityId),
      };
      // From the best source, which may know several parts.
      final next = <String, double>{};
      final ranked = groupBy(parts[e.id]!, _rank);
      for (final rank in ranked.keys.sorted((a, b) => a - b)) {
        final all = ref.read(trackingActions).combine([
          for (final p in ranked[rank]!) _live(values[p.id] ?? const []),
        ]);
        for (final MapEntry(:key, :value) in all.entries) {
          if (!kept.contains(key)) next.putIfAbsent(key, () => value);
        }
      }
      final changes = _fill(e.id, own, next, kept);
      if (changes.isEmpty) continue;
      rows
        ..addAll(changes)
        ..addAll(await _book(e.id, e.activityId, own, next, kept, e.endedAt));
    }
    return store.write(rows, auto: true);
  }

  static Moment _moment(Entry e) => (start: e.startedAt, end: e.endedAt);

  static String _source(Entry e) => e.source.split(':').first;

  /// Below 0 for entries made here.
  static int _rank(Entry e) => _ranks.indexOf(_source(e));

  static bool _better(Entry a, Entry b) =>
      _rank(a) < _rank(b) || _rank(a) == _rank(b) && a.id.compareTo(b.id) < 0;

  /// Parts of one workout, such as its exercises, belong next to each other.
  static String _workout(Entry e) =>
      e.source.isEmpty ? e.id : e.source.split('/').first;

  /// Whether somebody deleted [e]. What is hidden for other reasons has either
  /// a host or no values.
  static bool _removed(Entry e, List<EntryValue> own) =>
      e.deleted && e.mergedInto == null && _live(own).isNotEmpty;

  /// Metrics of [activity] that [source] is responsible for.
  static Set<String> _linked(
    Map<String, Link> links,
    String source,
    String? activity,
  ) => {
    for (final l in links.values)
      if (l.activityId == activity && l.id.startsWith('$source:')) l.metricId,
  };

  /// What was merged into the entries [ids].
  Future<Map<String, List<Entry>>> _parts(Iterable<String> ids) async =>
      groupBy(
        await (db.select(db.entries)
              ..where((e) => e.mergedInto.isIn(ids))
              ..orderBy([(e) => OrderingTerm(expression: e.startedAt)]))
            .get(),
        (e) => e.mergedInto!,
      );

  Future<Map<String, List<EntryValue>>> _values(Iterable<String> ids) async =>
      groupBy(
        await (db.select(
          db.entryValues,
        )..where((v) => v.entryId.isIn(ids))).get(),
        (v) => v.entryId,
      );

  /// Metrics somebody entered, changed or removed.
  static Set<String> _byHand(List<EntryValue> own) => {
    for (final v in own)
      if (!Store.isAuto(v.meta, 'value') || !Store.isAuto(v.meta, 'deleted'))
        v.metricId,
  };

  static Values _live(List<EntryValue> own) => {
    for (final v in own)
      if (!v.deleted) v.metricId: v.value,
  };

  /// The differences between [own] and [next], leaving out what is [kept].
  static List<EntryValuesCompanion> _fill(
    String id,
    List<EntryValue> own,
    Values next,
    Set<String> kept,
  ) {
    final live = _live(own);
    return [
      for (final metric in {...next.keys, ...live.keys}.difference(kept))
        if (next[metric] != live[metric])
          EntryValuesCompanion(
            id: Value('$id:$metric:0'),
            entryId: Value(id),
            metricId: Value(metric),
            value: Value.absentIfNull(next[metric]),
            deleted: Value(next[metric] == null),
          ),
    ];
  }

  Future<List<Insertable>> _book(
    String id,
    String? activityId,
    List<EntryValue> own,
    Values next,
    Set<String> kept,
    int at,
  ) => ref
      .read(ledgerProvider)
      .ofEntry(
        id,
        activityId,
        ref.read(trackingActions).combine([
          for (final v in own)
            if (!v.deleted && kept.contains(v.metricId)) {v.metricId: v.value},
          next,
        ]),
        at: at,
      );

  /// Keeps the latest value of each kind, so the user sees what to link.
  Future<void> _remember(String id, List<Reading> readings) async {
    final found = _found(await store.local('$id.found'));
    for (final r in readings) {
      final day = r.day ?? dayOf(DateTime.fromMillisecondsSinceEpoch(r.start));
      for (final MapEntry(key: stat, :value) in r.values.entries) {
        final key = '${r.kind}.${stat.name}', old = found[key];
        if (old == null || day.compareTo(old.$2) >= 0) {
          found[key] = (value, day);
        }
      }
    }
    await store.setLocal(
      '$id.found',
      jsonEncode({
        for (final MapEntry(:key, value: (value, day)) in found.entries)
          key: [value, day],
      }),
    );
  }
}
