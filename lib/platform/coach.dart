import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../core/routine.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/routines.dart';
import '../data/tracking.dart';
import 'notifications.dart';
import 'system.dart';

/// How a notification shows a phase. Its clock counts to the end, or from the
/// start of what ends by hand.
typedef Stage = ({String title, String text, int when, bool down});

final coach = Provider(Coach.new);

/// Plans what is heard during a training, and the changes of the notification
/// from one phase to the next. Coach.kt carries it out on time, even while the
/// phone is locked and the app closed.
class Coach {
  Coach(this.ref);
  final Ref ref;

  /// Sessions that were still short of their target in this run of the app.
  final _short = <String>{};
  final _reached = <String, int>{};
  String? _sent;

  Future<void> run() async {
    if (!isAndroid) return;
    final planned = await plan(), data = jsonEncode(planned);
    if (data == _sent) return;
    _sent = data;
    await HomeWidget.saveWidgetData('coach', data);
    // Coach.kt goes on with what Android shows by then.
    if (planned case {'note': final int id}) {
      await ref.read(notificationsProvider)?.settled(id);
    }
    await HomeWidget.updateWidget(
      qualifiedAndroidName: 'app.fittodo.CoachReceiver',
    );
  }

  /// The notification to go on with and everything planned for it. Without
  /// "note" the session is gone.
  Future<Map<String, Object?>> plan() async {
    final options = ref.read(voiceProvider);
    final guided = await ref.read(storeProvider).local('guided');
    final heard = [
      for (final s in ref.read(sessionsProvider).value ?? <Session>[])
        if (s.id == guided || options.always && s.routineId == null) s,
    ];
    // Only one clock runs at a time.
    final s =
        heard.where((s) => s.running).firstOrNull ??
        heard.where((s) => s.restUntil != null).firstOrNull ??
        heard.firstOrNull;
    if (s == null) return {'cues': const <Object>[]};
    final cues = <int, Map<String, Object?>>{};
    void add(int at, Map<String, Object?> cue) => (cues[at] ??= {}).addAll(cue);
    void hear(Iterable<Cue> all) {
      for (final (:at, :say) in all) {
        add(at, switch (options.voice) {
          Voice.words when say != null => {'say': say},
          Voice.off => const {},
          _ => {'tone': say == null ? 'short' : 'long'},
        });
      }
    }

    if (s.routineId != null) {
      hear(_routine(s, options, add));
    } else {
      hear(_single(s, options));
    }
    return {
      'note': Note.idOf('run:${s.id}'),
      'cues': [
        for (final at in cues.keys.toList()..sort())
          if (cues[at]!.isNotEmpty) {'at': at, ...cues[at]!},
      ],
    };
  }

  List<Cue> _routine(
    Session s,
    VoiceOptions options,
    void Function(int at, Map<String, Object?> cue) add,
  ) {
    final start = s.startOf(s.phase), plan = s.phases;
    if (start == null) return const [];
    for (var i = s.phase; i <= plan.length; i++) {
      final at = s.startOf(i);
      if (at == null) break;
      if (i == plan.length) {
        add(at, {'run': 'over:${s.id}'});
      } else {
        final stage = stageOf(s, i, at);
        add(at, {
          'title': stage.title,
          'text': stage.text,
          'when': stage.when,
          'down': stage.down,
        });
      }
    }
    return cuesOf(
      plan,
      s.phase,
      start,
      (work) => ref.read(routineActions).workName(s, work),
      options.warnings,
    );
  }

  /// "Kniebeugen", "2 von 3 · danach Pause · Zirkel".
  Stage stageOf(Session s, int i, int at) {
    final routines = ref.read(routineActions), plan = s.phases, p = plan[i];
    final seconds = p.seconds, next = workFrom(plan, i + 1);
    return (
      title: routines.phaseName(s, p),
      text: [
        if (p.isWork) countOf(plan, i),
        if (next != null && !p.isWork)
          'Danach ${routines.workName(s, plan[next])}',
        routines.nameOf(s.routineId!),
      ].where((t) => t.isNotEmpty).join(' · '),
      when: seconds == null ? at : at + seconds * 1000,
      down: seconds != null,
    );
  }

  List<Cue> _single(Session s, VoiceOptions options) {
    final tracking = ref.read(trackingActions), now = tracking.now;
    final result = <Cue>[];
    if (s.restUntil case final end? when s.resting(now)) {
      final rest = tracking.restOf(s.activityId) ?? 0;
      result
        ..addAll(
          countdown(end, max(rest, (end - now) / 1000), options.warnings),
        )
        ..add((at: end, say: 'Pause vorbei. Satz ${s.doneSets.length + 1}'));
    }
    if (s.running && s.mode == TimeMode.timer && s.target != null) {
      final end = s.runningSince! - s.collected + (s.target! * 1000).round();
      result
        ..addAll(countdown(end, s.target!, options.warnings))
        ..add((at: end, say: 'Zeit ist um'));
    }
    final counter = tracking.counterOf(s);
    if (counter == null) return result;
    if (tracking.reachedOf(s, counter) case final r?) {
      if (r.done < r.of) {
        _short.add(s.id);
        _reached.remove(s.id);
      } else if (_short.remove(s.id)) {
        _reached[s.id] = now;
      }
      if (_reached[s.id] case final at?) {
        result.add((at: at, say: 'Ziel erreicht: ${counter.format(r.of)}'));
      }
    }
    return result;
  }
}
