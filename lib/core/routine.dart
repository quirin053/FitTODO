import 'dart:convert';

import 'derived.dart';

enum PhaseKind { lead, work, rest }

/// One stretch of a routine.
class Phase {
  const Phase(this.kind, {this.activity, this.seconds});

  final PhaseKind kind;

  /// What is done, null if only the time counts.
  final String? activity;

  /// Null until somebody goes on by hand.
  final int? seconds;

  bool get isWork => kind == PhaseKind.work;

  static String encode(List<Phase> plan) => jsonEncode([
    for (final p in plan) [p.kind.name, p.activity, p.seconds],
  ]);

  static List<Phase> decode(String plan) => [
    for (final p in (jsonDecode(plan) as List).cast<List<dynamic>>())
      Phase(
        PhaseKind.values.byName(p[0] as String),
        activity: p[1] as String?,
        seconds: p[2] as int?,
      ),
  ];
}

/// Rounds and sets have to stay few enough to plan them all.
const maxRepeats = 100;

typedef Step = ({String? activity, int sets, int? seconds, int rest});

/// All phases from first to last. Nobody rests after the last work.
List<Phase> planOf(
  List<Step> steps, {
  int rounds = 1,
  int lead = 0,
  int? roundRest,
}) {
  final result = <Phase>[];
  for (var round = 1; round <= rounds; round++) {
    for (final (i, s) in steps.indexed) {
      for (var set = 1; set <= s.sets; set++) {
        result.add(
          Phase(PhaseKind.work, activity: s.activity, seconds: s.seconds),
        );
        final ends = i == steps.length - 1 && set == s.sets;
        final rest = ends ? roundRest ?? s.rest : s.rest;
        if (rest > 0) result.add(Phase(PhaseKind.rest, seconds: rest));
      }
    }
  }
  while (result.isNotEmpty && !result.last.isWork) {
    result.removeLast();
  }
  return [
    if (lead > 0 && result.isNotEmpty) Phase(PhaseKind.lead, seconds: lead),
    ...result,
  ];
}

/// Seconds of all timed phases.
int lengthOf(List<Phase> plan) =>
    plan.fold(0, (sum, p) => sum + (p.seconds ?? 0));

/// Which phase it is, and the seconds since it began.
typedef Position = ({int index, double since});

/// Where a routine is, [elapsed] seconds after the phase [from] began. At the
/// end the index is that behind the last phase.
Position positionIn(List<Phase> plan, int from, double elapsed) {
  var i = from, since = elapsed;
  while (i < plan.length) {
    final seconds = plan[i].seconds;
    if (seconds == null || since < seconds) break;
    since -= seconds;
    i++;
  }
  return (index: i, since: since);
}

/// What was done in a phase: when it began, its seconds, and what was counted.
typedef Done = ({int at, double seconds, Values values});

const nothingDone = (at: 0, seconds: 0.0, values: <String, double>{});

String encodeLog(Map<int, Done> log) => jsonEncode({
  for (final MapEntry(key: i, value: d) in log.entries)
    '$i': {'at': d.at, 's': d.seconds, 'v': d.values},
});

Map<int, Done> decodeLog(String log) => {
  for (final MapEntry(key: i, value: d) in (jsonDecode(log) as Map).entries)
    int.parse(i as String): (
      at: (d as Map)['at'] as int,
      seconds: (d['s'] as num).toDouble(),
      values: {
        for (final MapEntry(:key, :value) in (d['v'] as Map).entries)
          key as String: (value as num).toDouble(),
      },
    ),
};

/// Something to be heard at a moment. Without words it is a short tone.
typedef Cue = ({int at, String? say});

/// "Noch 10 Sekunden" and the tones before something ends at [end], after it
/// has lasted [seconds]. Every one of [warnings] needs as much time before it.
List<Cue> countdown(int end, num seconds, Iterable<int> warnings) => [
  for (final w in warnings)
    if (w > 3 && seconds >= 2 * w)
      (at: end - w * 1000, say: 'Noch ${spoken(w)}'),
  if (seconds >= 6)
    for (final w in [3, 2, 1]) (at: end - w * 1000, say: null),
];

/// Everything to be heard from the phase [from] on, which begins at [start].
/// Ends where somebody has to go on by hand.
List<Cue> cuesOf(
  List<Phase> plan,
  int from,
  int start,
  String Function(Phase work) nameOf,
  Iterable<int> warnings,
) {
  final result = <Cue>[];
  var at = start;
  for (var i = from; i < plan.length; i++) {
    final p = plan[i], seconds = p.seconds;
    final next = workFrom(plan, i + 1);
    final before = workBefore(plan, i);
    result.add((
      at: at,
      say: switch (p.kind) {
        PhaseKind.lead when next != null => 'Gleich: ${nameOf(plan[next])}',
        PhaseKind.lead => 'Gleich geht es los',
        PhaseKind.work => [
          nameOf(p),
          if (seconds != null) spoken(seconds),
        ].join(', '),
        PhaseKind.rest
            when next != null &&
                before != null &&
                plan[next].activity == plan[before].activity =>
          'Pause',
        PhaseKind.rest => 'Pause. Danach ${nameOf(plan[next!])}',
      },
    ));
    if (seconds == null) return result;
    at += seconds * 1000;
    result.addAll(countdown(at, seconds, warnings));
  }
  return result..add((at: at, say: 'Fertig'));
}

/// The first work at [i] or later.
int? workFrom(List<Phase> plan, int i) {
  final found = plan.indexWhere((p) => p.isWork, i.clamp(0, plan.length));
  return found < 0 ? null : found;
}

/// The last work before [i].
int? workBefore(List<Phase> plan, int i) {
  if (i <= 0) return null;
  final found = plan.lastIndexWhere((p) => p.isWork, i - 1);
  return found < 0 ? null : found;
}

/// "2 von 3" for the work at [i], among all of the same activity. Empty if it
/// is the only one.
String countOf(List<Phase> plan, int i) {
  bool same(Phase p) => p.isWork && p.activity == plan[i].activity;
  final all = plan.where(same).length;
  return all < 2 ? '' : '${plan.take(i + 1).where(same).length} von $all';
}

/// "40 Sekunden", "1 Minute", "1 Minute 30 Sekunden".
String spoken(int seconds) {
  final m = seconds ~/ 60, s = seconds % 60;
  return [
    if (m > 0) m == 1 ? '1 Minute' : '$m Minuten',
    if (s > 0 || m == 0) s == 1 ? '1 Sekunde' : '$s Sekunden',
  ].join(' ');
}

/// "40 s", "1:30 min" or "25 min".
String shortTime(int seconds) => seconds < 60
    ? '$seconds s'
    : seconds % 60 == 0
    ? '${seconds ~/ 60} min'
    : '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')} min';

/// Understands "90", "1:30" and "25 min".
int? parseTime(String text) {
  final match = RegExp(r'^(?:(\d+):(\d\d)|(\d+)\s*(s|min|m)?)$')
      .firstMatch(text.trim().toLowerCase());
  if (match == null) return null;
  if (match[1] case final m?) return int.parse(m) * 60 + int.parse(match[2]!);
  return int.parse(match[3]!) * (match[4]?.startsWith('m') ?? false ? 60 : 1);
}
