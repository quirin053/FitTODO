import 'dart:async';
import 'dart:math' show max;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/derived.dart';
import '../core/routine.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/routines.dart';
import '../data/store.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../main.dart';
import '../platform/notifications.dart';
import '../platform/publisher.dart';
import '../platform/system.dart';
import 'activity_page.dart';
import 'common.dart';
import 'fields.dart';

/// The session on the open page, it needs no place in the bar.
final inTraining = ValueNotifier<String?>(null);

/// Whether the lower volume key takes one away instead of finishing a set.
final volumeSubtractsProvider = Provider(
  (ref) => ref.watch(settingsProvider).value?['volumeDown'] == 'minus',
);

/// Returns true once the session is finished or discarded.
Future<bool> openTraining(BuildContext context, String sessionId) async =>
    inTraining.value != sessionId &&
    (await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => TrainingPage(sessionId)),
        ) ??
        false);

/// Starts [r] or goes on with it.
Future<void> startRoutine(
  BuildContext context,
  WidgetRef ref,
  Routine r, {
  String? taskId,
}) async {
  final notifications = ref.read(notificationsProvider);
  final publish = ref.read(publisher);
  final id = await ref.read(routineActions).start(r, taskId: taskId);
  if (!context.mounted) return;
  if (id == null) {
    return showMessage(context, 'Füge zuerst eine Activity hinzu');
  }
  unawaited(openTraining(context, id));
  if (await notifications?.askPermission() ?? false) await publish.run();
}

void toggleSession(WidgetRef ref, Session s) => s.running
    ? ref.read(trackingActions).pause(s)
    : s.routineId == null
    ? ref.read(trackingActions).start(s.id)
    : ref.read(routineActions).resume(s.id);

/// Saves [s]. After a suspiciously long time it asks how much of that counts,
/// null if nobody answers.
Future<Change?> finishSession(
  BuildContext context,
  WidgetRef ref,
  Session s,
) async {
  final tracking = ref.read(trackingActions), elapsed = s.counted(tracking.now);
  final time = (ref.read(measuresProvider)[s.activityId] ?? <Measure>[])
      .where((m) => m.isTime)
      .firstOrNull;
  if (time == null ||
      s.routineId != null ||
      elapsed <= ref.read(longSessionProvider) * 3600) {
    return tracking.finish(s);
  }
  final text = await askText(
    context,
    'Lange Sitzung: Wie viele ${time.unit} zählen?',
    initial: formatNumber(time.toShown(elapsed)),
    keyboard: const TextInputType.numberWithOptions(decimal: true),
  );
  if (text == null) return null;
  final value = parseNumber(text);
  return tracking.finish(s, seconds: value == null ? null : time.toBase(value));
}

/// A session in large letters. The screen stays on and the volume keys count.
/// Routines are always shown here.
class TrainingPage extends ConsumerStatefulWidget {
  const TrainingPage(this.id, {super.key});

  final String id;

  @override
  ConsumerState<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends ConsumerState<TrainingPage> {
  late final RoutineActions _routines = ref.read(routineActions);
  late final Timer _clock;

  /// As last seen, a finished one is gone from the database.
  Session? _session;
  bool _leaving = false;

  TrackingActions get _tracking => ref.read(trackingActions);
  int get _now => _tracking.now;

  @override
  void initState() {
    super.initState();
    _session = (ref.read(sessionsProvider).value ?? <Session>[])
        .where((s) => s.id == widget.id)
        .firstOrNull;
    // Looking at a routine of another device does not take it over.
    if (_session?.routineId == null) _routines.attend(widget.id);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => inTraining.value = widget.id,
    );
    HardwareKeyboard.instance.addHandler(_key);
    if (isAndroid) WakelockPlus.enable();
    _clock = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
  }

  @override
  void dispose() {
    _clock.cancel();
    HardwareKeyboard.instance.removeHandler(_key);
    if (isAndroid) WakelockPlus.disable();
    if (_session?.routineId == null) _routines.leave(widget.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (inTraining.value == widget.id) inTraining.value = null;
    });
    super.dispose();
  }

  void _tick() {
    final s = _session;
    if (s == null) return;
    if (s.isOver(_now) && ref.read(guidedProvider).value == s.id) {
      _finish();
    }
    if (s.running || s.restUntil != null) setState(() {});
  }

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    final s = _session!;
    final change = await finishSession(context, ref, s);
    if (!mounted) return;
    if (change == null) {
      _leaving = false;
      return;
    }
    // A routine shows what it became first.
    if (s.routineId == null) Navigator.pop(context, true);
    showUndo(context, 'Gespeichert', change);
  }

  Future<void> _discard() async {
    _leaving = true;
    Navigator.pop(context, true);
    final change = await _tracking.discard(_session!);
    showUndo(navigatorKey.currentContext!, 'Verworfen', change);
  }

  /// Leaves when the session ended elsewhere, such as in the notification.
  void _close() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, true);
    });
  }

  /// Counts with the upper key. The lower one finishes what ends by hand,
  /// otherwise it takes one away. With nothing to count they set the volume.
  bool _key(KeyEvent e) {
    final up = e.logicalKey == LogicalKeyboardKey.audioVolumeUp;
    if (!up && e.logicalKey != LogicalKeyboardKey.audioVolumeDown) return false;
    final s = _session;
    if (!mounted || s == null || !(ModalRoute.isCurrentOf(context) ?? false)) {
      return false;
    }
    final now = _now, at = s.routineId == null ? null : s.workAt(now);
    if (s.routineId != null && at == null) return false;
    final activity = at == null ? s.activityId : s.phases[at].activity;
    final counter = _tracking.counterIn(activity);
    if (counter == null) return false;
    if (e is! KeyDownEvent) return true;
    final step = counter.toBase(counter.steps.first);
    HapticFeedback.mediumImpact();
    if (up) {
      _count(s, at, counter, step);
    } else if (ref.read(volumeSubtractsProvider)) {
      _count(s, at, counter, -step);
    } else if (at != null) {
      final here = s.positionAt(now).index;
      here == at && s.phases[at].seconds == null
          ? _routines.next(s.id)
          : _count(s, at, counter, -step);
    } else if (s.resting(now)) {
      _tracking.rest(s);
    } else if (_tracking.hasOpenSet(s) && _inSets(s)) {
      _tracking.addSet(s);
    } else {
      _count(s, at, counter, -step);
    }
    return true;
  }

  bool _inSets(Session s) => usesSets(
    _tracking.activityOf(s),
    ref.read(measuresProvider)[s.activityId] ?? const [],
  );

  Future<void> _count(Session s, int? at, Measure m, double by) => at == null
      ? _tracking.count(s.id, m.id, by)
      : _routines.setValue(s.id, at, m.id, (old) => (old ?? 0) + by);

  Future<void> _set(Session s, int? at, Measure m, double? value) => at == null
      ? _tracking.answer(s.id, m.id, value)
      : _routines.setValue(s.id, at, m.id, (_) => value);

  @override
  Widget build(BuildContext context) {
    final present = (ref.watch(sessionsProvider).value ?? <Session>[])
        .where((s) => s.id == widget.id)
        .firstOrNull;
    ref
      ..watch(guidedProvider)
      ..watch(routinesProvider)
      ..watch(activitiesProvider)
      ..watch(measuresProvider);
    if (present != null) _session = present;
    if (present == null && _session?.routineId == null && _session != null) {
      _close();
    }
    final s = _session;
    if (s == null) return const Scaffold();
    final routine = s.routineId != null;
    if (present == null && routine) return _summary(context, s);
    final now = _now, over = routine && s.isOver(now);
    final at = routine && !over ? s.workAt(now) : null;
    final low = _isLow(context);
    final sets = describeSets(
      s.doneSets,
      ref.read(measuresProvider)[s.activityId] ?? const [],
    );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: low ? 48 : null,
        title: Text(
          [_tracking.titleOf(s), if (low && sets.isNotEmpty) sets].join(' · '),
        ),
        actions: [
          IconButton(
            tooltip: 'Verwerfen',
            icon: const Icon(Icons.delete_outline),
            onPressed: _discard,
          ),
          IconButton(
            tooltip: 'Speichern',
            icon: const Icon(Icons.check),
            onPressed: _finish,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, low ? 8 : 16),
          child: Column(
            spacing: low ? 8 : 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (routine)
                LinearProgressIndicator(
                  value: s.positionAt(now).index / s.phases.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              Expanded(
                child: _areas(
                  routine
                      ? _stage(context, s, now)
                      : _tracking.isTimed(s) || s.resting(now)
                      ? _time(context, s, now)
                      : null,
                  _values(context, s, at),
                ),
              ),
              if (!low && sets.isNotEmpty)
                Text(sets, textAlign: TextAlign.center),
              _buttons(context, s, now, over),
            ],
          ),
        ),
      ),
    );
  }

  /// A phone on its side.
  bool _isLow(BuildContext context) => MediaQuery.sizeOf(context).height < 500;

  /// Fills the screen, side by side if that is wide, even all values if they
  /// would be too low otherwise. What does not fit is reached by scrolling.
  Widget _areas(Widget? clock, List<Widget> values) => LayoutBuilder(
    builder: (context, size) {
      final wide = size.maxWidth > size.maxHeight;
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final row = wide && values.length * 120 * scale > size.maxHeight;
      final first = clock == null ? 0 : 150;
      final second = (row ? 1 : values.length) * 120;
      final least = (wide ? max(first, second) : first + second) * scale;
      return SingleChildScrollView(
        child: SizedBox(
          height: max(size.maxHeight, least),
          child: Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (clock != null) Expanded(flex: 2, child: clock),
              if (values.isNotEmpty)
                Expanded(
                  flex: 3,
                  child: Flex(
                    direction: row ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final v in values)
                        row && v is! Expanded ? Expanded(child: v) : v,
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _large(BuildContext context, String text, {Color? color}) => FittedBox(
    child: Text(
      text,
      style: TextStyle(
        fontSize: 96,
        height: 1.1,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
      ),
    ),
  );

  /// The present phase of a routine and what follows.
  Widget _stage(BuildContext context, Session s, int now) {
    final theme = Theme.of(context), plan = s.phases;
    final (:index, :since) = s.positionAt(now);
    if (index >= plan.length) {
      return Center(child: _large(context, 'Fertig'));
    }
    final p = plan[index], seconds = p.seconds;
    final next = workFrom(plan, index + 1);
    final color = p.isWork
        ? theme.colorScheme.primary
        : theme.colorScheme.tertiary;
    return Card(
      color: color.withValues(alpha: .12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _routines.phaseName(s, p),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineMedium,
            ),
            if (p.isWork && countOf(plan, index).isNotEmpty)
              Text(countOf(plan, index), style: theme.textTheme.titleMedium),
            Expanded(
              child: _large(
                context,
                formatDuration(
                  seconds == null ? since : (seconds - since).ceil(),
                ),
                color: color,
              ),
            ),
            Text(
              next == null
                  ? 'Zum Schluss'
                  : 'Danach ${_routines.workName(s, plan[next])}'
                        '${plan[next].seconds == null ? '' : ' · ${shortTime(plan[next].seconds!)}'}',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }

  /// The clock, or how long the break after a set still takes.
  Widget _time(BuildContext context, Session s, int now) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    if (s.resting(now)) {
      return Card(
        color: scheme.tertiary.withValues(alpha: .12),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _tracking.rest(s),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text('Satzpause', style: theme.textTheme.titleLarge),
                Expanded(
                  child: _large(
                    context,
                    formatDuration(((s.restUntil! - now) / 1000).ceil()),
                    color: scheme.tertiary,
                  ),
                ),
                const Text('Tippen beendet sie'),
              ],
            ),
          ),
        ),
      );
    }
    final timer = s.mode == TimeMode.timer && s.target != null;
    final left = timer ? s.target! - s.counted(now) : s.elapsed(now);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => toggleSession(ref, s),
      child: _large(
        context,
        formatDuration(timer && left > 0 ? left.ceil() : left),
        color: left < 0 ? scheme.error : null,
      ),
    );
  }

  List<Widget> _values(BuildContext context, Session s, int? at) {
    final routine = s.routineId != null;
    if (routine && at == null) return const [];
    final activity = routine ? s.phases[at!].activity : s.activityId;
    final values = routine ? _routines.valuesAt(s, at!) : s.values;
    final suggested = ref.watch(suggestionsProvider(activity));
    return [
      for (final m in ref.read(measuresProvider)[activity] ?? <Measure>[])
        if (m.answers != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.name),
              AnswerChips(m, values[m.id], (v) => _set(s, at, m, v)),
            ],
          )
        else if (!m.isTime)
          Expanded(
            child: _BigValue(
              m,
              values[m.id] ?? 0,
              suggestion: s.doneSets.isEmpty ? suggested[m.id] : null,
              onStep: (by) => _count(s, at, m, by),
              onSet: (v) => _set(s, at, m, v),
            ),
          ),
    ];
  }

  Widget _buttons(BuildContext context, Session s, int now, bool over) {
    Widget button(
      IconData icon,
      String label,
      VoidCallback? onTap, {
      bool main = false,
      int flex = 1,
    }) => Expanded(
      flex: flex,
      child: Semantics(
        label: label,
        button: true,
        excludeSemantics: true,
        child: Tooltip(
          message: label,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: Size.fromHeight(_isLow(context) ? 56 : 88),
              backgroundColor: main
                  ? null
                  : Theme.of(context).colorScheme.secondaryContainer,
              foregroundColor: main
                  ? null
                  : Theme.of(context).colorScheme.onSecondaryContainer,
            ),
            onPressed: onTap,
            child: Icon(icon, size: 40),
          ),
        ),
      ),
    );

    final play = button(
      s.running ? Icons.pause : Icons.play_arrow,
      s.running ? 'Pause' : 'Start',
      () => toggleSession(ref, s),
      main: s.routineId == null || !s.running,
      flex: 2,
    );
    if (over) {
      return Row(
        children: [button(Icons.check, 'Speichern', _finish, main: true)],
      );
    }
    if (s.routineId != null) {
      return Row(
        spacing: 12,
        children: [
          button(Icons.skip_previous, 'Zurück', () => _routines.back(s.id)),
          play,
          button(
            Icons.skip_next,
            'Weiter',
            () => _routines.next(s.id),
            main: s.running,
            flex: 2,
          ),
        ],
      );
    }
    final sets = _inSets(s), open = _tracking.hasOpenSet(s);
    return Row(
      spacing: 12,
      children: [
        if (_tracking.isTimed(s)) play,
        if (sets)
          button(
            open || s.doneSets.isEmpty ? Icons.check : Icons.replay,
            open || s.doneSets.isEmpty ? 'Satz fertig' : 'Satz wiederholen',
            open || s.doneSets.isNotEmpty ? () => _tracking.addSet(s) : null,
            main: true,
            flex: 3,
          ),
      ],
    );
  }

  /// What the routine became, each entry can be corrected.
  Widget _summary(BuildContext context, Session s) {
    final db = ref.read(storeProvider).db;
    final ids = {
      for (final p in s.phases)
        if (p.isWork) TaskActions.copyId(s.id, p.activity ?? ''),
    };
    return Scaffold(
      appBar: AppBar(title: Text(_tracking.titleOf(s))),
      body: StreamBuilder(
        stream: _entries ??= watchTracked(db, db.entries.id.isIn(ids)),
        builder: (context, found) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Icon(
              Icons.check_circle,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Geschafft',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            if (found.data case final all?)
              Card(child: EntryList(all.reversed.toList(), const [])),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Schließen'),
            ),
          ],
        ),
      ),
    );
  }

  Stream<List<Tracked>>? _entries;
}

/// A tap anywhere adds the first step, a long press takes it away.
class _BigValue extends StatelessWidget {
  const _BigValue(
    this.measure,
    this.value, {
    required this.suggestion,
    required this.onStep,
    required this.onSet,
  });

  final Measure measure;
  final double value;
  final Suggestion? suggestion;
  final ValueChanged<double> onStep, onSet;

  @override
  Widget build(BuildContext context) {
    final m = measure;
    final step = m.toBase(m.steps.firstOrNull ?? 1);
    return HoldAction(
      () => onStep(-step),
      (subtract) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.lightImpact();
            onStep(step);
          },
          onLongPress: subtract,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 4, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(m.name, overflow: TextOverflow.ellipsis),
                    ),
                    if (suggestion case final s? when value == 0)
                      SuggestionChip(m, s, onSet, short: true),
                    IconButton(
                      tooltip: '${m.name} eingeben',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () async {
                        final text = await askText(
                          context,
                          m.title,
                          initial: value == 0
                              ? ''
                              : formatNumber(m.toShown(value)),
                          keyboard: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        );
                        final number = parseNumber(text ?? '');
                        if (number != null) onSet(m.toBase(number));
                      },
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      child: Text(
                        m.format(value),
                        style: const TextStyle(
                          fontSize: 72,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Vorschlag 22,5 kg", taken over with a tap.
class SuggestionChip extends StatelessWidget {
  const SuggestionChip(
    this.measure,
    this.suggestion,
    this.onTaken, {
    super.key,
    this.short = false,
  });

  final Measure measure;
  final Suggestion suggestion;
  final ValueChanged<double> onTaken;

  /// Only the value.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final kind = suggestion.raised ? 'Vorschlag' : 'Wie zuletzt';
    final value = measure.format(suggestion.value);
    return ActionChip(
      avatar: Icon(
        suggestion.raised ? Icons.trending_up : Icons.history,
        size: 18,
      ),
      tooltip: kind,
      label: Text(short ? value : '$kind $value'),
      onPressed: () => onTaken(suggestion.value),
    );
  }
}

/// Asks for seconds, "1:30" or "25 min".
Future<int?> askTime(BuildContext context, String title, int? initial) async =>
    parseTime(
      await askText(
            context,
            title,
            initial: initial == null
                ? ''
                : shortTime(initial)
                      .replaceAll(RegExp(r' s$|(?<=:\d\d) min$'), ''),
            hint: 'Sekunden, oder zum Beispiel 1:30 und 25 min',
          ) ??
          '',
    );

/// The break after each set of an activity.
Future<void> editRest(BuildContext context, WidgetRef ref, Activity a) async {
  final rest = await askTime(context, 'Satzpause, 0 für keine', a.rest);
  if (rest == null) return;
  await ref.read(storeProvider).write([
    ActivitiesCompanion(id: Value(a.id), rest: Value(rest == 0 ? null : rest)),
  ]);
}
