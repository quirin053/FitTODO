import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proximity_sensor/proximity_sensor.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/derived.dart';
import '../core/rep_counter.dart';
import '../core/routine.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/routines.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import '../main.dart';
import '../platform/notifications.dart';
import '../platform/publisher.dart';
import '../platform/system.dart';
import 'common.dart';
import 'fields.dart';
import 'icons.dart';
import 'tags.dart';
import 'training_page.dart';

/// Parts of the tracking window.
enum TrackArea {
  tags('Tags'),
  mode('Stoppuhr oder Timer'),
  clock('Zeit'),
  records('Letzter Wert und Rekord'),
  start('Start und Pause'),
  steps('Schnelltasten'),
  overflow('Über null weiterlaufen'),
  others('Weitere Metriken'),
  sets('Sätze');

  const TrackArea(this.label);
  final String label;
}

typedef TrackLayout = ({
  double scale,
  List<TrackArea> order,
  Set<TrackArea> hidden,
});

/// Stored as "1.0,mode,clock,-records", new areas are added at the end.
final trackLayoutProvider = Provider<TrackLayout>((ref) {
  final [scale, ...parts] =
      (ref.watch(settingsProvider).value?['tracking'] ?? '1').split(',');
  final names = TrackArea.values.asNameMap();
  final order = {
    for (final p in parts) ?names[p.replaceFirst('-', '')],
    ...TrackArea.values,
  };
  return (
    scale: double.tryParse(scale) ?? 1,
    order: [...order],
    hidden: {
      for (final p in parts)
        if (p.startsWith('-')) ?names[p.substring(1)],
    },
  );
});

final _open = <(String?, String?, String?)>{};

/// The sessions in the bar when the window opened. A new one joins once it is
/// closed, otherwise the buttons would move away under the finger.
final _barred = ValueNotifier<Set<String>?>(null);

/// The one tracking window, no matter where it is opened from.
Future<void> showTracking(
  BuildContext context, {
  String? activityId,
  String? taskId,
  String? rewardId,
}) async {
  final origin = (activityId, taskId, rewardId);
  if (!_open.add(origin)) return;
  final sessions = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(sessionsProvider).value;
  _barred.value ??= {...?sessions?.map((s) => s.id)};
  await showSheet<void>(
    context,
    title: 'Tracken',
    builder: (_) => TrackingSheet(activityId, taskId, rewardId: rewardId),
  );
  _open.remove(origin);
  if (_open.isEmpty) _barred.value = null;
}

/// True while something is near the phone, null without such a sensor.
final proximityProvider = FutureProvider<Stream<bool>?>(
  (_) async => isAndroid && await ProximitySensor.isProximitySensorAvailable()
      ? ProximitySensor.events.map((e) => e > 0)
      : null,
);

class TrackingSheet extends ConsumerStatefulWidget {
  const TrackingSheet(this.activityId, this.taskId, {super.key, this.rewardId});

  final String? activityId, taskId;

  /// For the time of a reward, which has a session of its own.
  final String? rewardId;

  @override
  ConsumerState<TrackingSheet> createState() => _TrackingSheetState();
}

class _TrackingSheetState extends ConsumerState<TrackingSheet> {
  /// Applies until the first action creates a session.
  late SessionsCompanion _initial;
  late Set<String> _tags;
  Session? _session;

  /// Metric that the proximity sensor counts at the moment.
  String? _sensing;
  StreamSubscription<bool>? _sensor;

  List<Measure> get _measures =>
      ref.read(measuresProvider)[widget.activityId] ?? const [];

  /// Time of a reward that counts for nothing leaves no entry.
  bool get _bare => widget.rewardId != null && widget.activityId == null;
  Measure? get _time => _measures.where((m) => m.isTime).firstOrNull;
  TrackingActions get _actions => ref.read(trackingActions);

  @override
  void initState() {
    super.initState();
    // A time target always opens the timer with the remaining time.
    final tree = ref.read(treeProvider), task = tree.byId[widget.taskId];
    final target = _left(tree, _time?.id);
    _tags = task == null ? const {} : tree.tagsOf(task);
    _initial = newSession(widget.activityId, widget.taskId, _time, target);
  }

  /// What is left of the task's target for a metric. Only a sum gets closer to
  /// it with every entry.
  double? _left(Tree tree, String? metricId) {
    final task = tree.byId[widget.taskId];
    if (task == null) return null;
    for (final t in tree.targetsOf(task)) {
      final left = t.value - (tree.tracked[t.id] ?? 0);
      if (t.activityId == widget.activityId &&
          t.metricId == metricId &&
          left > 0) {
        return _measures.any(
              (m) =>
                  m.id == metricId && m.metric.aggregation == Aggregation.sum,
            )
            ? left
            : t.value;
      }
    }
    return null;
  }

  /// Set until the new session arrives from the database. Two quick taps must
  /// not open two of them.
  Future<Session>? _opening;

  Future<Session> _open() async => _session ?? await (_opening ??= _create());

  Future<Session> _create() async {
    final id = await _actions.open(_initial, tags: _tags);
    final db = ref.read(storeProvider).db;
    return (db.select(db.sessions)..where((s) => s.id.equals(id))).getSingle();
  }

  Future<void> _change(SessionsCompanion changes) async {
    if (_session ?? await _opening case final s?) {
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

  /// Counts whenever something comes near the phone, such as the chest during
  /// push-ups. The screen has to stay on, the sensor sleeps with it.
  Future<void> _sense(String metricId, Stream<bool> proximity) async {
    await _sensor?.cancel();
    if (_sensing == metricId) return _stopSensing();
    final session = await _open(), counter = RepCounter();
    if (!mounted) return;
    setState(() => _sensing = metricId);
    _sensor = proximity.listen((near) {
      final at = DateTime.now().millisecondsSinceEpoch;
      if (!counter.add(near: near, at: at)) return;
      _actions.count(session.id, metricId, 1);
      HapticFeedback.mediumImpact();
      SystemSound.play(SystemSoundType.click);
    });
    await _keepScreenOn(true);
  }

  Future<void> _stopSensing() async {
    if (mounted) setState(() => _sensing = null);
    await _keepScreenOn(false);
  }

  static Future<void> _keepScreenOn(bool on) async {
    if (isAndroid) await WakelockPlus.toggle(enable: on);
  }

  @override
  void dispose() {
    if (_sensing != null) {
      _sensor?.cancel();
      _keepScreenOn(false);
    }
    super.dispose();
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
    final change = await finishSession(context, ref, s);
    if (change == null || !mounted) return;
    Navigator.pop(context);
    showUndo(
      navigatorKey.currentContext!,
      _bare ? 'Beendet' : 'Gespeichert',
      change,
    );
  }

  /// The alarm at the end of the break needs a permission.
  Future<void> _finishSet(Session s) async {
    await _actions.addSet(s);
    if (_actions.restOf(s.activityId) == null) return;
    if (await ref.read(notificationsProvider)?.askPermission() ?? false) {
      await ref.read(publisher).run();
    }
  }

  Future<void> _train() async {
    final s = await _open();
    if (!mounted) return;
    final ended = await openTraining(context, s.id);
    if (!mounted) return;
    if (ended) return Navigator.pop(context);
    // That page let the screen sleep again.
    if (_sensing != null) await _keepScreenOn(true);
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
          (s) =>
              s.routineId == null &&
              s.activityId == widget.activityId &&
              s.taskId == widget.taskId &&
              s.rewardId == widget.rewardId,
        )
        .firstOrNull;
    if (_session != null) _opening = null;
    final measures = ref.watch(measuresProvider)[widget.activityId] ?? const [];
    final activity = (ref.watch(activitiesProvider).value ?? [])
        .where((a) => a.id == widget.activityId)
        .firstOrNull;
    final tree = ref.watch(treeProvider), task = tree.byId[widget.taskId];
    final values = _session?.values ?? const {};
    final done = _session?.doneSets ?? const <Values>[];
    final proximity = ref.watch(proximityProvider).value;
    final layout = ref.watch(trackLayoutProvider);
    final shown = [
      for (final a in layout.order)
        if (!layout.hidden.contains(a)) a,
    ];
    final records = shown.contains(TrackArea.records)
        ? ref.watch(recordsProvider(widget.activityId))
        : const <String, ({double last, double best})>{};
    final suggested = ref.watch(suggestionsProvider(widget.activityId));
    final clock = [
      if (_time case final time?)
        if (_clock(context, time, records[time.id], layout.scale, shown)
            case final areas when areas.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(spacing: 12, children: areas),
            ),
          ),
    ];
    final cards = <Widget>[
      if (shown.contains(TrackArea.others))
        for (final m in measures)
          if (m.answers != null)
            _AnswerCard(
              m,
              values[m.id],
              (v) async => _actions.answer((await _open()).id, m.id, v),
            )
          else if (m != _time)
            _ValueCard(
              measure: m,
              value: values[m.id] ?? 0,
              left: switch (_left(tree, m.id)) {
                final left? when m.metric.aggregation == Aggregation.sum =>
                  left - done.fold(0, (sum, s) => sum + (s[m.id] ?? 0)),
                final left => left,
              },
              record: records[m.id],
              suggestion: done.isEmpty ? suggested[m.id] : null,
              scale: layout.scale,
              steps: shown.contains(TrackArea.steps),
              onChanged: (v) async => _actions.setValue(await _open(), m.id, v),
              onStep: (v) async => _actions.count((await _open()).id, m.id, v),
              sensing: _sensing == m.id,
              onSense: m.dimension == Dimension.count && proximity != null
                  ? () => _sense(m.id, proximity)
                  : null,
            ),
    ];
    if (shown.contains(TrackArea.sets) && usesSets(activity, measures)) {
      cards.insert(
        layout.order.indexOf(TrackArea.sets) <
                layout.order.indexOf(TrackArea.others)
            ? 0
            : cards.length,
        _sets(activity, measures),
      );
    }
    // The clock is one card, so the other values come before or after it. Tags
    // stand above or below both.
    final [tagsAt, clockAt, othersAt] = [
      TrackArea.tags,
      TrackArea.clock,
      TrackArea.others,
    ].map(layout.order.indexOf).toList();
    final tagsFirst = tagsAt < clockAt || tagsAt < othersAt;
    final tags = [
      if (shown.contains(TrackArea.tags))
        TagChoice(
          widget.activityId,
          _session == null ? _tags : tree.tagsOn(_session!.id),
          (tags) => _session == null
              ? setState(() => _tags = tags)
              : ref.read(taskActions).setTags(_session!.id, tags),
        ),
    ];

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
                    widget.rewardId != null && _session != null
                        ? _actions.titleOf(_session!)
                        : activity?.name ?? task?.title ?? '',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (activity != null && task != null)
                    Text('für ${task.title}'),
                  if (activity != null && widget.rewardId != null)
                    Text(activity.name),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Trainingsmodus',
              icon: const Icon(Icons.fullscreen),
              onPressed: _train,
            ),
            IconButton(
              tooltip: 'Fenster anpassen',
              icon: const Icon(Icons.tune),
              onPressed: () => showSheet<void>(
                context,
                title: 'Fenster anpassen',
                builder: (_) => const _LayoutForm(),
              ),
            ),
          ],
        ),
        if (tagsFirst) ...tags,
        if (othersAt < clockAt) ...[
          ...cards,
          ...clock,
        ] else ...[
          ...clock,
          ...cards,
        ],
        if (!tagsFirst) ...tags,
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
                child: Text(_bare ? 'Beenden' : 'Speichern'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sets(Activity? activity, List<Measure> measures) {
    final s = _session, done = s?.doneSets ?? const <Values>[];
    final open = s != null && _actions.hasOpenSet(s);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (done.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (i, set) in done.indexed)
                InputChip(
                  label: Text('${i + 1}. ${describeSets([set], measures)}'),
                  deleteButtonTooltipMessage: 'Satz entfernen',
                  onDeleted: () => _actions.removeSet(s!, i),
                ),
            ],
          ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: open || done.isNotEmpty
                    ? () => _finishSet(s!)
                    : null,
                icon: Icon(open || done.isEmpty ? Icons.check : Icons.replay),
                label: Text(
                  open || done.isEmpty ? 'Satz fertig' : 'Satz wiederholen',
                ),
              ),
            ),
            if (activity != null)
              Tooltip(
                message: 'Satzpause einstellen',
                child: TextButton.icon(
                  onPressed: () => editRest(context, ref, activity),
                  icon: const Icon(Icons.hourglass_bottom, size: 18),
                  label: Text(switch (activity.rest) {
                    final rest? => shortTime(rest),
                    null => 'Aus',
                  }),
                ),
              ),
          ],
        ),
        // Always there, otherwise the first tap would move everything.
        SessionClock(
          session: s,
          builder: (_) => s != null && s.resting(_actions.now)
              ? Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Text(
                        clockText(ref, s),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _actions.rest(s, 30),
                      child: const Text('+30 s'),
                    ),
                    TextButton(
                      onPressed: () => _actions.rest(s),
                      child: const Text('Beenden'),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  List<Widget> _clock(
    BuildContext context,
    Measure time,
    ({double last, double best})? record,
    double scale,
    List<TrackArea> shown,
  ) {
    final theme = Theme.of(context);
    final s = _session;
    final mode = s?.mode ?? _initial.mode.value;
    final target = s?.target ?? _initial.target.value!;
    final overflow = s?.overflow ?? _initial.overflow.value;
    final timer = mode == TimeMode.timer;
    return [
      for (final area in shown)
        ...switch (area) {
          TrackArea.mode => [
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
          ],
          TrackArea.clock => [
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
                    s.id,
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
                          dimension: 180 * scale,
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
                          fontSize: 45 * scale,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: shown < 0 ? theme.colorScheme.error : null,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
          TrackArea.records => [if (record != null) _Record(time, record)],
          TrackArea.start => [
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: Size(120 * scale, 44 * scale),
              ),
              onPressed: _toggle,
              icon: Icon(s?.running ?? false ? Icons.pause : Icons.play_arrow),
              label: Text(s?.running ?? false ? 'Pause' : 'Start'),
            ),
          ],
          TrackArea.steps => [
            _StepButtons(
              measure: time,
              scale: scale,
              onStep: (step) async => timer
                  ? _change(
                      SessionsCompanion(
                        target: Value(
                          (target + step).clamp(1, double.infinity),
                        ),
                      ),
                    )
                  : _actions.addTime((await _open()).id, step),
            ),
          ],
          TrackArea.overflow => [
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
          TrackArea.tags ||
          TrackArea.others ||
          TrackArea.sets => const <Widget>[],
        },
    ];
  }
}

/// Order, visibility and size of the parts.
class _LayoutForm extends ConsumerWidget {
  const _LayoutForm();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.watch(trackLayoutProvider);
    void save({double? scale, List<TrackArea>? order, Set<TrackArea>? hidden}) {
      final off = hidden ?? l.hidden;
      ref.read(storeProvider).write([
        SettingsCompanion(
          id: const Value('tracking'),
          value: Value(
            [
              '${scale ?? l.scale}',
              for (final a in order ?? l.order)
                '${off.contains(a) ? '-' : ''}${a.name}',
            ].join(','),
          ),
        ),
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<double>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: .75, label: Text('Klein')),
            ButtonSegment(value: 1, label: Text('Mittel')),
            ButtonSegment(value: 1.4, label: Text('Groß')),
          ],
          selected: {l.scale},
          onSelectionChanged: (s) => save(scale: s.single),
        ),
        const SizedBox(height: 8),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (from, to) => save(
            order: [...l.order]
              ..removeAt(from)
              ..insert(to, l.order[from]),
          ),
          children: [
            for (final (i, a) in l.order.indexed)
              Material(
                key: ValueKey(a),
                type: MaterialType.transparency,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_indicator),
                    ),
                  ),
                  title: Text(a.label),
                  value: !l.hidden.contains(a),
                  onChanged: (on) => save(
                    hidden: on ? ({...l.hidden}..remove(a)) : {...l.hidden, a},
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// What counts at the moment: a break, the phase of a routine, what is left of
/// a timer or the time so far.
String clockText(WidgetRef ref, Session s) {
  final now = ref.read(trackingActions).now;
  if (s.resting(now)) {
    return 'Pause ${formatDuration(((s.restUntil! - now) / 1000).ceil())}';
  }
  if (s.routineId != null) {
    final plan = s.phases;
    final (:index, :since) = s.positionAt(now);
    if (index >= plan.length) return 'Fertig';
    final seconds = plan[index].seconds;
    return formatDuration(seconds == null ? since : (seconds - since).ceil());
  }
  return formatDuration(
    s.mode == TimeMode.timer && s.target != null
        ? s.target! - s.counted(now)
        : s.elapsed(now),
  );
}

/// Opens a session where it belongs.
Future<void> openSession(BuildContext context, Session s) => s.routineId == null
    ? showTracking(
        context,
        activityId: s.activityId,
        taskId: s.taskId,
        rewardId: s.rewardId,
      )
    : openTraining(context, s.id);

/// Rebuilds while the session or a break runs.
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
    final s = widget.session, now = DateTime.now().millisecondsSinceEpoch;
    final running = s != null && (s.running || s.resting(now));
    if (running == (_timer != null)) return;
    _timer?.cancel();
    _timer = running
        ? Timer.periodic(const Duration(milliseconds: 200), (_) {
            setState(() {});
            _update();
          })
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
    required this.suggestion,
    required this.scale,
    required this.steps,
    required this.onChanged,
    required this.onStep,
    required this.sensing,
    required this.onSense,
  });

  final Measure measure;
  final double value;
  final double? left;
  final ({double last, double best})? record;
  final Suggestion? suggestion;
  final double scale;
  final bool steps;
  final ValueChanged<double> onChanged, onStep;

  /// Whether the sensor counts, and what switches it. Null if it cannot.
  final bool sensing;
  final VoidCallback? onSense;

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
                  measure.title,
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
                  if (onSense != null)
                    IconButton(
                      tooltip: sensing
                          ? 'Zählen per Sensor beenden'
                          : 'Per Sensor zählen',
                      isSelected: sensing,
                      icon: const Icon(Icons.sensors_off),
                      selectedIcon: Icon(
                        Icons.sensors,
                        color: theme.colorScheme.primary,
                      ),
                      onPressed: onSense,
                    ),
                  Text(
                    measure.format(value),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 28 * scale,
                    ),
                  ),
                ],
              ),
            ),
            if (suggestion case final s? when s.value != value)
              Align(
                alignment: Alignment.centerLeft,
                child: SuggestionChip(measure, s, onChanged),
              ),
            if (steps)
              _StepButtons(measure: measure, scale: scale, onStep: onStep),
          ],
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard(this.measure, this.value, this.onChosen);

  final Measure measure;
  final double? value;
  final ValueChanged<double?> onChosen;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [Text(measure.name), AnswerChips(measure, value, onChosen)],
      ),
    ),
  );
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
  const _StepButtons({
    required this.measure,
    required this.scale,
    required this.onStep,
  });

  final Measure measure;
  final double scale;
  final ValueChanged<double> onStep;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final step in measure.steps)
        Expanded(
          child: HoldAction(
            () => onStep(-measure.toBase(step)),
            (subtract) => OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14 * scale),
              ),
              onPressed: () => onStep(measure.toBase(step)),
              onLongPress: subtract,
              child: Text('+${formatNumber(step)}'),
            ),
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
    ref
      ..watch(treeProvider) // titles
      ..watch(routinesProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([_barred, inTraining]),
      builder: (context, _) => _build(context, ref, [
        for (final s in sessions)
          if (s.id != inTraining.value &&
              (_barred.value?.contains(s.id) ?? true))
            s,
      ]),
    );
  }

  /// A routine also says what it is at.
  static String _title(WidgetRef ref, Session s) {
    final title = ref.read(trackingActions).titleOf(s),
        actions = ref.read(routineActions);
    if (s.routineId == null) return title;
    final plan = s.phases, at = s.positionAt(actions.now).index;
    return at < plan.length
        ? '$title: ${actions.phaseName(s, plan[at])}'
        : title;
  }

  Widget _build(BuildContext context, WidgetRef ref, List<Session> sessions) {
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
                      onPressed: () => toggleSession(ref, s),
                    ),
                    title: SessionClock(
                      session: s,
                      builder: (_) => Text(_title(ref, s)),
                    ),
                    trailing: SessionClock(
                      session: s,
                      builder: (_) => Text(
                        clockText(ref, s),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                    onTap: () => openSession(navigatorKey.currentContext!, s),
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
