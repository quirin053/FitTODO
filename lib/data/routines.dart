import 'dart:math' show max, min;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/routine.dart';
import 'db.dart';
import 'importer.dart';
import 'ledger.dart';
import 'providers.dart';
import 'store.dart';
import 'task_actions.dart';
import 'tracking.dart';

final routinesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.routines)
        ..where((r) => r.deleted.not())
        ..orderBy([(r) => OrderingTerm(expression: r.sort)]))
      .watch();
});

/// Those of the present profile.
final ownRoutinesProvider = Provider((ref) {
  final tree = ref.watch(hereProvider);
  return [
    for (final r in ref.watch(routinesProvider).value ?? <Routine>[])
      if (tree.shows(r.profiles)) r,
  ];
});

/// In order, by routine.
final routineStepsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.routineSteps)
        ..where((s) => s.deleted.not())
        ..orderBy([(s) => OrderingTerm(expression: s.sort)]))
      .watch()
      .map((all) {
        final result = <String, List<RoutineStep>>{};
        for (final s in all) {
          (result[s.routineId] ??= []).add(s);
        }
        return result;
      });
});

/// The session this device guides through: it speaks, and saves a routine once
/// that is over. Others only show it.
final guidedProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.equals('guided')))
      .watchSingleOrNull()
      .map((l) => l?.value);
});

/// What is heard: words, only tones, or nothing.
enum Voice {
  words('Sprache'),
  tones('Nur Töne'),
  off('Aus');

  const Voice(this.label);
  final String label;
}

typedef VoiceOptions = ({Voice voice, bool always, List<int> warnings});

final voiceProvider = Provider<VoiceOptions>((ref) {
  final s = ref.watch(settingsProvider).value ?? const {};
  return (
    voice: Voice.values.asNameMap()[s['voice']] ?? Voice.words,
    // Otherwise only routines and the training mode are heard.
    always: s['voiceAlways'] == '1',
    warnings: [
      for (final w in (s['voiceWarnings'] ?? '60 10').split(' '))
        ?int.tryParse(w),
    ],
  );
});

/// A session that follows a routine. Its clock counts from the start of
/// [Session.phase]. Everything after that follows from the time, so nothing has
/// to run while the app is closed.
extension Run on Session {
  List<Phase> get phases => Phase.decode(plan);

  Position positionAt(int now) => positionIn(phases, phase, elapsed(now));

  bool isOver(int now) =>
      routineId != null && positionAt(now).index >= phases.length;

  /// When [Session.phase] began, as if it had never been paused.
  int get _anchor => (runningSince ?? createdAt) - collected;

  /// When the phase at [index] begins, null if that depends on somebody.
  int? startOf(int index) {
    if (runningSince == null || index < phase) return null;
    var at = _anchor;
    for (final p in phases.take(index).skip(phase)) {
      if (p.seconds == null) return null;
      at += p.seconds! * 1000;
    }
    return at;
  }

  /// Everything done until [now], also what went by on its own.
  Map<int, Done> doneAt(int now) {
    final all = phases, here = positionAt(now), result = decodeLog(log);
    var at = running ? _anchor : now - (elapsed(now) * 1000).round();
    for (var i = phase; i < all.length && i <= here.index; i++) {
      final seconds = i < here.index ? all[i].seconds! * 1.0 : here.since;
      if (all[i].isWork) {
        result[i] = (
          at: at,
          seconds: seconds,
          values: result[i]?.values ?? const {},
        );
      }
      at += (seconds * 1000).round();
    }
    return result;
  }

  /// Stopped where it is [now].
  SessionsCompanion fixed(int now) {
    final here = positionAt(now);
    return SessionsCompanion(
      id: Value(id),
      phase: Value(here.index),
      collected: Value((here.since * 1000).round()),
      runningSince: const Value(null),
      log: Value(encodeLog(doneAt(now))),
    );
  }

  /// The work that values belong to: the present one, or during a break what
  /// was just done.
  int? workAt(int now) {
    final all = phases, i = positionAt(now).index;
    return i < all.length && all[i].isWork ? i : workBefore(all, i);
  }
}

final routineActions = Provider(RoutineActions.new);

class RoutineActions {
  RoutineActions(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);
  TrackingActions get _tracking => ref.read(trackingActions);
  int get now => DateTime.now().millisecondsSinceEpoch;

  String nameOf(String routineId) =>
      (ref.read(routinesProvider).value ?? <Routine>[])
          .where((r) => r.id == routineId)
          .firstOrNull
          ?.name ??
      'Routine';

  /// The activity, or the task if only time is taken.
  String workName(Session s, Phase work) => work.activity == null
      ? ref.read(treeProvider).byId[s.taskId]?.title ?? 'Arbeit'
      : (ref.read(activitiesProvider).value ?? <Activity>[])
                .where((a) => a.id == work.activity)
                .firstOrNull
                ?.name ??
            'Gelöschte Activity';

  String phaseName(Session s, Phase p) => switch (p.kind) {
    PhaseKind.lead => 'Bereit machen',
    PhaseKind.work => workName(s, p),
    PhaseKind.rest => 'Pause',
  };

  List<Phase> planFor(Routine r) => _planOf(r, _stepsOf(r));

  static List<Phase> _planOf(Routine r, List<RoutineStep> steps) => planOf(
    [
      for (final s in steps)
        (
          activity: s.activityId,
          sets: s.sets,
          seconds: s.seconds,
          rest: s.rest,
        ),
    ],
    rounds: r.rounds,
    lead: r.lead,
    roundRest: r.roundRest,
  );

  /// Starts [r], or goes back to where it was left. Null without any steps.
  Future<String?> start(Routine r, {String? taskId}) async {
    final open = (ref.read(sessionsProvider).value ?? <Session>[])
        .where((s) => s.routineId == r.id && s.taskId == taskId)
        .firstOrNull;
    if (open != null) return open.id;
    final plan = _planOf(
      r,
      await (store.db.select(store.db.routineSteps)
            ..where((s) => s.routineId.equals(r.id) & s.deleted.not())
            ..orderBy([(s) => OrderingTerm(expression: s.sort)]))
          .get(),
    );
    if (plan.isEmpty) return null;
    final id = newId();
    await store.setLocal('guided', id);
    // In one step, nobody should see it paused.
    await store.db.transaction(() async {
      await store.write([
        SessionsCompanion(
          id: Value(id),
          routineId: Value(r.id),
          taskId: Value(taskId),
          plan: Value(Phase.encode(plan)),
          createdAt: Value(now),
        ),
      ]);
      await _tracking.start(id);
    });
    return id;
  }

  /// Lets this device speak for a session in training mode. A routine that it
  /// guides at the moment keeps that.
  Future<void> attend(String id) async {
    final guided = await store.local('guided');
    final sessions = ref.read(sessionsProvider).value ?? <Session>[];
    if (!sessions.any((s) => s.id == guided && s.routineId != null)) {
      await store.setLocal('guided', id);
    }
  }

  Future<void> leave(String id) async {
    final store = this.store; // the app may be closing
    if (await store.local('guided') == id) {
      await store.setLocal('guided', null);
    }
  }

  Future<void> resume(String id) async {
    await store.setLocal('guided', id);
    await _tracking.start(id);
  }

  /// Goes on by hand. The clock runs afterwards.
  Future<void> next(String id) => _move(id, (s) => s.positionAt(now).index + 1);

  /// Begins the phase again, or shortly after its start the one before.
  Future<void> back(String id) => _move(id, (s) {
    final here = s.positionAt(now);
    return here.since > 3 || here.index == 0 ? here.index : here.index - 1;
  });

  Future<void> _move(String id, int Function(Session s) to) async {
    await store.setLocal('guided', id);
    await store.db.transaction(() async {
      final s = await _tracking.stored(id);
      if (s.deleted) return;
      final index = min(to(s), s.phases.length);
      final log = s.doneAt(now);
      await store.write([
        SessionsCompanion(
          id: Value(id),
          phase: Value(index),
          collected: const Value(0),
          runningSince: Value(s.running ? now : null),
          log: Value(
            encodeLog({
              for (final MapEntry(key: i, value: d) in log.entries)
                // What comes again is timed again, counted values stay.
                i: i < index ? d : (at: d.at, seconds: 0, values: d.values),
            }),
          ),
        ),
      ]);
      await _tracking.start(id);
    });
  }

  /// Values of the work at [i]. A weight stays the same until it is changed.
  Values valuesAt(Session s, int i) => _valuesAt(s.phases, decodeLog(s.log), i);

  Values _valuesAt(List<Phase> plan, Map<int, Done> log, int i) {
    final perSet = _tracking.perSet(plan[i].activity);
    final before = [
      for (var j = 0; j < i; j++)
        if (plan[j].isWork && plan[j].activity == plan[i].activity)
          ...?log[j]?.values.entries,
    ];
    return {
      for (final MapEntry(:key, :value) in before)
        if (!perSet.contains(key)) key: value,
      ...?log[i]?.values,
    };
  }

  /// Changes a value of the work at [i], null removes it.
  Future<void> setValue(
    String id,
    int i,
    String metricId,
    double? Function(double? old) change,
  ) => store.db.transaction(() async {
    final s = await _tracking.stored(id), log = decodeLog(s.log);
    final done = log[i] ?? nothingDone;
    final value = change(valuesAt(s, i)[metricId]);
    await store.write([
      SessionsCompanion(
        id: Value(id),
        log: Value(
          encodeLog({
            ...log,
            i: (
              at: done.at,
              seconds: done.seconds,
              values: {
                for (final MapEntry(:key, :value) in done.values.entries)
                  if (key != metricId) key: value,
                metricId: ?(value == null ? null : max(0.0, value)),
              },
            ),
          }),
        ),
      ),
    ]);
  });

  final _finishing = <String, Future<Change>>{};

  /// One entry for each activity, with the same ids on every device. The page
  /// and the service may both ask for it at the end.
  Future<Change> finish(Session s) =>
      _finishing[s.id] ??= _finish(s).whenComplete(() {
        _finishing.remove(s.id);
      });

  Future<Change> _finish(Session shown) async {
    final s = await _tracking.stored(shown.id);
    if (s.deleted) return store.write(const []);
    await leave(s.id);
    final plan = s.phases, log = s.doneAt(now);
    final work = <String?, List<int>>{};
    for (final i in log.keys.toList()..sort()) {
      (work[plan[i].activity] ??= []).add(i);
    }
    final task = ref.read(treeProvider).byId[s.taskId];
    final rows = <Insertable>[], starts = <int>[];
    for (final MapEntry(key: activity, value: all) in work.entries) {
      if (activity == null && s.taskId == null) continue;
      final seconds = all.fold(0.0, (sum, i) => sum + log[i]!.seconds);
      final sets = [
        for (final i in all)
          if (_tracking.counted(log[i]!.values).isNotEmpty)
            _tracking.counted(_valuesAt(plan, log, i)),
      ];
      final time = (ref.read(measuresProvider)[activity] ?? const <Measure>[])
          .where((m) => m.isTime)
          .firstOrNull;
      // Nothing else would be left of what was only done for a time.
      if (seconds >= 1 && (time != null || sets.isEmpty)) {
        if (sets.isEmpty) sets.add({});
        sets.first[time?.id ?? 'time'] = seconds.floorToDouble();
      }
      if (sets.isEmpty) continue;
      final id = TaskActions.copyId(s.id, activity ?? '');
      final timed = all.where((i) => log[i]!.seconds > 0);
      final first = log[timed.firstOrNull ?? all.first]!;
      final last = log[timed.lastOrNull ?? all.first]!;
      final at = first.at == 0 ? s.createdAt : first.at;
      starts.add(at);
      final tags = task == null ? null : ref.read(treeProvider).tagsOf(task);
      rows.addAll([
        ...await _tracking.entryRows(
          id: id,
          activityId: activity,
          taskId: s.taskId,
          startedAt: at,
          endedAt: max(at, last.at + (last.seconds * 1000).round()),
          sets: sets,
          tags: tags,
        ),
        for (final t in tags ?? const <String>{}) TaskActions.tag(id, t),
      ]);
    }
    final change = (await store.write([
      ...rows,
      SessionsCompanion(id: Value(s.id), deleted: const Value(true)),
    ]))..gain = ref.read(ledgerProvider).describe(rows);
    if (starts.isEmpty) return change;
    return change.then(
      await ref.read(importer).settle(starts.reduce(min), starts.reduce(max)),
    );
  }

  /// Saves what this device has guided to its end. Null if there is nothing.
  Future<Change?> finishOver() async {
    final id = await store.local('guided');
    if (id == null) return null;
    final s = await (store.db.select(
      store.db.sessions,
    )..where((s) => s.id.equals(id) & s.deleted.not())).getSingleOrNull();
    return s != null && s.isOver(now) ? finish(s) : null;
  }

  // Setting up

  /// A routine with one step for each of [activities].
  Future<String> add(
    String name,
    List<String?> activities, {
    int rounds = 1,
    int sets = 1,
    int? seconds = 40,
    int rest = 20,
  }) async {
    final id = newId();
    await store.write([
      RoutinesCompanion(
        id: Value(id),
        name: Value(name),
        rounds: Value(rounds),
        profiles: Value(ref.read(profileProvider)),
        sort: Value(now.toDouble()),
      ),
      for (final (i, a) in activities.indexed)
        RoutineStepsCompanion(
          id: Value(newId()),
          routineId: Value(id),
          activityId: Value(a),
          sets: Value(sets),
          seconds: Value(seconds),
          rest: Value(rest),
          sort: Value(i.toDouble()),
        ),
    ]);
    return id;
  }

  List<RoutineStep> _stepsOf(Routine r) =>
      ref.read(routineStepsProvider).value?[r.id] ?? const [];

  Future<Change> duplicate(Routine r) {
    final id = newId();
    return store.write([
      r
          .toCompanion(false)
          .copyWith(
            id: Value(id),
            name: Value('${r.name} (Kopie)'),
            sort: Value(now.toDouble()),
          ),
      for (final s in _stepsOf(r))
        s.toCompanion(false).copyWith(id: Value(newId()), routineId: Value(id)),
    ]);
  }

  Future<Change> remove(Routine r) => store.write([
    RoutinesCompanion(id: Value(r.id), deleted: const Value(true)),
    for (final s in _stepsOf(r))
      RoutineStepsCompanion(id: Value(s.id), deleted: const Value(true)),
  ]);
}
