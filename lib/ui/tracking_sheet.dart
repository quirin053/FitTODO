import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import '../main.dart';
import '../platform/notifications.dart';
import '../platform/publisher.dart';
import 'common.dart';
import 'icons.dart';

final _open = <Origin>{};

/// The one tracking window, no matter where it is opened from.
Future<void> showTracking(
  BuildContext context, {
  String? activityId,
  String? taskId,
}) async {
  final origin = (activityId: activityId, taskId: taskId);
  if (!_open.add(origin)) return;
  await showSheet<void>(
    context,
    title: 'Tracken',
    builder: (_) => TrackingSheet(activityId, taskId),
  );
  _open.remove(origin);
}

class TrackingSheet extends ConsumerStatefulWidget {
  const TrackingSheet(this.activityId, this.taskId, {super.key});

  final String? activityId, taskId;

  @override
  ConsumerState<TrackingSheet> createState() => _TrackingSheetState();
}

class _TrackingSheetState extends ConsumerState<TrackingSheet> {
  /// Applies until the first action creates a session.
  late SessionsCompanion _initial;
  Session? _session;

  List<Measure> get _measures =>
      ref.read(measuresProvider)[widget.activityId] ?? const [];
  Measure? get _time => _measures.where((m) => m.isTime).firstOrNull;
  TrackingActions get _actions => ref.read(trackingActions);

  @override
  void initState() {
    super.initState();
    // A time target always opens the timer with the remaining time.
    final target = _left(ref.read(treeProvider), _time?.id);
    _initial = SessionsCompanion(
      activityId: Value(widget.activityId),
      taskId: Value(widget.taskId),
      mode: Value(
        target == null ? _time?.mode ?? TimeMode.stopwatch : TimeMode.timer,
      ),
      target: Value(target ?? 600),
      overflow: Value(_time?.overflow ?? true),
    );
  }

  /// What is left of the task's target for a metric.
  double? _left(Tree tree, String? metricId) {
    final task = tree.byId[widget.taskId];
    if (task == null) return null;
    for (final t in tree.targetsOf(task)) {
      final left = t.value - (tree.tracked[t.id] ?? 0);
      if (t.activityId == widget.activityId &&
          t.metricId == metricId &&
          left > 0) {
        return left;
      }
    }
    return null;
  }

  Future<Session> _open() async {
    if (_session case final s?) return s;
    final id = await _actions.open(_initial);
    final db = ref.read(storeProvider).db;
    return _session = await (db.select(
      db.sessions,
    )..where((s) => s.id.equals(id))).getSingle();
  }

  Future<void> _change(SessionsCompanion changes) async {
    if (_session case final s?) {
      await _actions.save(s, changes);
    } else {
      setState(
        () => _initial = _initial.copyWith(
          mode: changes.mode.present ? changes.mode : null,
          target: changes.target.present ? changes.target : null,
          overflow: changes.overflow.present ? changes.overflow : null,
        ),
      );
    }
  }

  Future<void> _toggle() async {
    final s = await _open();
    if (s.running) return _actions.pause(s);
    await _actions.start(s.id);
    if (await ref.read(notificationsProvider)?.askPermission() ?? false) {
      await ref.read(publisher).run();
    }
  }

  Future<void> _finish() async {
    final s = _session;
    if (s == null) return;
    double? seconds;
    final elapsed = s.counted(_actions.now);
    if (_time case final time?
        when elapsed > ref.read(longSessionProvider) * 3600) {
      final text = await askText(
        context,
        'Lange Sitzung: Wie viele ${time.unit} zählen?',
        initial: formatNumber(time.toShown(elapsed)),
        keyboard: const TextInputType.numberWithOptions(decimal: true),
      );
      if (text == null) return;
      final value = parseNumber(text);
      if (value != null) seconds = time.toBase(value);
    }
    final change = await _actions.finish(s, seconds: seconds);
    if (!mounted) return;
    Navigator.pop(context);
    showUndo(navigatorKey.currentContext!, 'Gespeichert', change);
  }

  Future<void> _discard() async {
    final s = _session;
    Navigator.pop(context);
    if (s == null) return;
    final change = await _actions.discard(s);
    showUndo(navigatorKey.currentContext!, 'Verworfen', change);
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsProvider).value ?? [];
    _session = sessions
        .where(
          (s) => s.activityId == widget.activityId && s.taskId == widget.taskId,
        )
        .firstOrNull;
    final measures = ref.watch(measuresProvider)[widget.activityId] ?? const [];
    final activity = (ref.watch(activitiesProvider).value ?? [])
        .where((a) => a.id == widget.activityId)
        .firstOrNull;
    final tree = ref.watch(treeProvider), task = tree.byId[widget.taskId];
    final values = _session?.values ?? const {};
    final records = ref.watch(recordsProvider(widget.activityId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 12,
          children: [
            if (activity != null) IconBadge(activity.icon, activity.color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity?.name ?? task?.title ?? '',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (activity != null && task != null)
                    Text('für ${task.title}'),
                ],
              ),
            ),
          ],
        ),
        if (_time case final time?) _clock(context, time, records[time.id]),
        for (final m in measures)
          if (m != _time)
            _ValueCard(
              measure: m,
              value: values[m.id] ?? 0,
              left: _left(tree, m.id),
              record: records[m.id],
              onChanged: (v) async => _actions.setValue(await _open(), m.id, v),
            ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _discard,
                child: Text(_session == null ? 'Schließen' : 'Verwerfen'),
              ),
            ),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: _session == null ? null : _finish,
                child: const Text('Speichern'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _clock(
    BuildContext context,
    Measure time,
    ({double last, double best})? record,
  ) {
    final theme = Theme.of(context);
    final s = _session;
    final mode = s?.mode ?? _initial.mode.value;
    final target = s?.target ?? _initial.target.value!;
    final overflow = s?.overflow ?? _initial.overflow.value;
    final timer = mode == TimeMode.timer;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          spacing: 12,
          children: [
            SegmentedButton<TimeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: TimeMode.stopwatch,
                  label: Text('Stoppuhr'),
                ),
                ButtonSegment(value: TimeMode.timer, label: Text('Timer')),
              ],
              selected: {mode},
              onSelectionChanged: (m) =>
                  _change(SessionsCompanion(mode: Value(m.single))),
            ),
            InkWell(
              onTap: () async {
                final text = await askText(
                  context,
                  timer ? 'Timer in ${time.unit}' : 'Zeit in ${time.unit}',
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                );
                final value = parseNumber(text ?? '');
                if (value == null) return;
                if (timer) {
                  await _change(
                    SessionsCompanion(target: Value(time.toBase(value))),
                  );
                } else {
                  final s = await _open();
                  await _actions.addTime(
                    s,
                    time.toBase(value) - s.elapsed(_actions.now),
                  );
                }
              },
              child: SessionClock(
                session: s,
                builder: (seconds) {
                  final shown = timer
                      ? overflow
                            ? target - seconds
                            : (target - seconds).clamp(0, target)
                      : seconds;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      if (timer)
                        SizedBox.square(
                          dimension: 180,
                          child: CircularProgressIndicator(
                            value: (1 - seconds / target).clamp(0, 1),
                            strokeWidth: 10,
                            strokeCap: StrokeCap.round,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      Text(
                        // A countdown shows each second until it has passed.
                        formatDuration(
                          timer && shown > 0 ? shown.ceil() : shown,
                        ),
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: shown < 0 ? theme.colorScheme.error : null,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            if (record != null) _Record(time, record),
            FilledButton.tonalIcon(
              onPressed: _toggle,
              icon: Icon(s?.running ?? false ? Icons.pause : Icons.play_arrow),
              label: Text(s?.running ?? false ? 'Pause' : 'Start'),
            ),
            _StepButtons(
              measure: time,
              onStep: (step) async => timer
                  ? _change(
                      SessionsCompanion(
                        target: Value(
                          (target + step).clamp(1, double.infinity),
                        ),
                      ),
                    )
                  : _actions.addTime(await _open(), step),
            ),
            if (timer)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Über null weiterlaufen'),
                value: overflow,
                onChanged: (v) =>
                    _change(SessionsCompanion(overflow: Value(v))),
              ),
          ],
        ),
      ),
    );
  }
}

/// Rebuilds while the session runs.
class SessionClock extends StatefulWidget {
  const SessionClock({super.key, required this.session, required this.builder});

  final Session? session;
  final Widget Function(double seconds) builder;

  @override
  State<SessionClock> createState() => _SessionClockState();
}

class _SessionClockState extends State<SessionClock> {
  Timer? _timer;

  void _update() {
    final running = widget.session?.running ?? false;
    if (running == (_timer != null)) return;
    _timer?.cancel();
    _timer = running
        ? Timer.periodic(
            const Duration(milliseconds: 200),
            (_) => setState(() {}),
          )
        : null;
  }

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void didUpdateWidget(SessionClock old) {
    super.didUpdateWidget(old);
    _update();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    widget.session?.elapsed(DateTime.now().millisecondsSinceEpoch) ?? 0,
  );
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({
    required this.measure,
    required this.value,
    required this.left,
    required this.record,
    required this.onChanged,
  });

  final Measure measure;
  final double value;
  final double? left;
  final ({double last, double best})? record;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          spacing: 10,
          children: [
            InkWell(
              onTap: () async {
                final text = await askText(
                  context,
                  '${measure.name} in ${measure.unit}',
                  initial: value == 0
                      ? ''
                      : formatNumber(measure.toShown(value)),
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                );
                final number = parseNumber(text ?? '');
                if (number != null) onChanged(measure.toBase(number));
              },
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(measure.name),
                        if (left case final left?)
                          Text(
                            'Ziel: noch ${measure.format((left - value).clamp(0, left))}',
                            style: theme.textTheme.bodySmall,
                          ),
                        if (record case final record?) _Record(measure, record),
                      ],
                    ),
                  ),
                  Text(
                    measure.format(value),
                    style: theme.textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            _StepButtons(
              measure: measure,
              onStep: (step) => onChanged(value + step),
            ),
          ],
        ),
      ),
    );
  }
}

/// What was reached last time and at best.
class _Record extends StatelessWidget {
  const _Record(this.measure, this.record);

  final Measure measure;
  final ({double last, double best}) record;

  @override
  Widget build(BuildContext context) {
    String show(double v) =>
        measure.isTime ? formatDuration(v) : measure.format(v);
    return Text(
      'Zuletzt ${show(record.last)} · Rekord ${show(record.best)}',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

/// A tap adds, a long press takes away.
class _StepButtons extends StatelessWidget {
  const _StepButtons({required this.measure, required this.onStep});

  final Measure measure;
  final ValueChanged<double> onStep;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final step in measure.steps)
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => onStep(measure.toBase(step)),
            onLongPress: () => onStep(-measure.toBase(step)),
            child: Text('+${formatNumber(step)}'),
          ),
        ),
    ],
  );
}

/// Visible on every page while something is being tracked.
class SessionBar extends ConsumerWidget {
  const SessionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider).value ?? [];
    if (sessions.isEmpty) return child;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Material(
          color: scheme.secondaryContainer,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                for (final s in sessions)
                  ListTile(
                    dense: true,
                    textColor: scheme.onSecondaryContainer,
                    iconColor: scheme.onSecondaryContainer,
                    leading: IconButton(
                      icon: Icon(s.running ? Icons.pause : Icons.play_arrow),
                      onPressed: () => s.running
                          ? ref.read(trackingActions).pause(s)
                          : ref.read(trackingActions).start(s.id),
                    ),
                    title: Text(ref.read(trackingActions).titleOf(s)),
                    trailing: SessionClock(
                      session: s,
                      builder: (seconds) => Text(
                        formatDuration(
                          s.mode == TimeMode.timer && s.target != null
                              ? s.target! -
                                    s.counted(
                                      DateTime.now().millisecondsSinceEpoch,
                                    )
                              : seconds,
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                    onTap: () => showTracking(
                      navigatorKey.currentContext!,
                      activityId: s.activityId,
                      taskId: s.taskId,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            // Otherwise pages hide the bar from screen readers.
            child: Semantics(container: true, child: child),
          ),
        ),
      ],
    );
  }
}
