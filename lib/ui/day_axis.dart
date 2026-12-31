import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/timeline.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/stats.dart';
import '../data/tracking.dart';
import 'activity_page.dart';
import 'common.dart';
import 'history.dart';
import 'icons.dart';
import 'tracking_sheet.dart';

/// Everything of one day on an axis, also the time that nobody tracked.
class DayAxis extends ConsumerStatefulWidget {
  const DayAxis({super.key, this.day});

  /// Null for today.
  final String? day;

  @override
  ConsumerState<DayAxis> createState() => _DayAxisState();
}

class _DayAxisState extends ConsumerState<DayAxis> {
  /// Pixels per hour.
  static const _scales = [32.0, 64.0, 128.0, 256.0];
  static const _left = 48.0, _least = 20.0;

  /// Shorter gaps are only the way from one thing to the next.
  static const _shortest = 5 * 60000;

  late String _day = widget.day ?? ref.read(todayProvider);
  var _scale = 1;
  late final Timer _timer;
  final _scroll = ScrollController();

  /// The day that is scrolled to where it begins.
  String? _placed;

  @override
  void initState() {
    super.initState();
    // The end of today moves on.
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _move(int days) => setState(() => _day = addDays(_day, days));

  void _zoom(int by) {
    final next = (_scale + by).clamp(0, _scales.length - 1);
    if (next == _scale) return;
    // The middle stays where it is.
    final p = _scroll.position, half = p.viewportDimension / 2;
    final at = (p.pixels + half) * _scales[next] / _scales[_scale] - half;
    setState(() => _scale = next);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scroll.jumpTo(at.clamp(0, _scroll.position.maxScrollExtent)),
    );
  }

  Future<void> _pickDay() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_day),
      firstDate: DateTime(2000),
      lastDate: DateTime.parse(ref.read(todayProvider)),
    );
    if (d != null) setState(() => _day = dayOf(d));
  }

  /// Asks what took place from [from] to [to], to whole minutes.
  Future<void> _fill(int from, int to) async {
    final start = DateTime.fromMillisecondsSinceEpoch(
      (from / 60000).ceil() * 60000,
    );
    final end = DateTime.fromMillisecondsSinceEpoch(to ~/ 60000 * 60000);
    final clock = DateFormat.Hm('de');
    final activities = [
      for (final a in ref.read(ownActivitiesProvider))
        if (!a.archived) a,
    ];
    final chosen = await showSheet<Activity>(
      context,
      title: 'Was war von ${clock.format(start)} bis ${clock.format(end)}?',
      builder: (context) => activities.isEmpty
          ? const Text('Lege zuerst unter „Activities“ eine Activity an.')
          : Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final a in activities)
                  ActionChip(
                    avatar: Icon(
                      appIcons[a.icon] ?? Icons.bolt,
                      size: 18,
                      color: Color(a.color),
                    ),
                    label: Text(a.name),
                    onPressed: () => Navigator.pop(context, a),
                  ),
              ],
            ),
    );
    if (chosen == null || !mounted) return;
    await editEntry(
      context,
      ref,
      activityId: chosen.id,
      when: start,
      until: end,
    );
  }

  void _menu(Tracked t) => showSheet<void>(
    context,
    title: _nameOf(t),
    builder: (_) => Column(
      children: [
        SheetAction(
          Icons.edit_outlined,
          'Ändern …',
          () => editEntry(context, ref, old: t),
        ),
        if (t.entry.activityId case final id?)
          SheetAction(
            Icons.bolt,
            'Activity öffnen',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => ActivityPage(id)),
            ),
          ),
        SheetAction(Icons.delete_outline, 'Löschen', () async {
          final change = await ref.read(trackingActions).deleteEntry(t.entry);
          if (mounted) showUndo(context, 'Eintrag gelöscht', change);
        }),
      ],
    ),
  );

  Activity? _activityOf(String? id) =>
      (ref.read(activitiesProvider).value ?? <Activity>[])
          .where((a) => a.id == id)
          .firstOrNull;

  /// The color already tells the activity.
  String _nameOf(Tracked t) =>
      t.task?.title ?? _activityOf(t.entry.activityId)?.name ?? 'Eintrag';

  String _describe(Tracked t) => [
    t.describe(ref.read(shownMeasuresProvider)[t.entry.activityId] ?? const []),
    if (t.task != null) ?_activityOf(t.entry.activityId)?.name,
  ].where((s) => s.isNotEmpty).join(' · ');

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(activitiesProvider)
      ..watch(shownMeasuresProvider);
    final today = ref.watch(todayProvider), theme = Theme.of(context);
    final now = DateTime.now().millisecondsSinceEpoch;
    final (from, dayEnd) = boundsOf(_day, ref.watch(dayStartProvider));
    final to = min(dayEnd, max(now, from));
    final times = ref.watch(timeMetricsProvider);
    final loaded = ref.watch(dayEntriesProvider(_day));
    final all = loaded ?? const <Tracked>[];
    final own = {for (final a in ref.watch(ownActivitiesProvider)) a.id};
    final sessions = [
      for (final s in ref.watch(sessionsProvider).value ?? <Session>[])
        if (s.createdAt < to &&
            now > from &&
            (s.activityId == null || own.contains(s.activityId)))
          s,
    ];
    (int, int) spanFor(Object o) => o is Session
        ? (o.createdAt, max(o.createdAt, now))
        : (o as Tracked).span(times);
    final items = <Object>[...all.where((t) => !t.isWholeDay), ...sessions];
    final scale = _scales[_scale];
    double y(int at) => (at - from) * scale / 3600000;
    (int, int) inside(Object o) {
      final (start, end) = spanFor(o);
      return (max(start, from), min(end, to));
    }

    final slots = layOut(
      items,
      span: inside,
      least: (_least * 3600000 / scale).round(),
    );
    final gaps = [
      for (final g in gapsIn(items.map(inside), from, to))
        if (g.$2 - g.$1 >= _shortest) g,
    ];
    final free = gaps.fold(0, (sum, g) => sum + g.$2 - g.$1);
    final height = y(to);

    if (loaded != null && _placed != _day) {
      _placed = _day;
      // Nobody wants to begin at midnight.
      final first = [
        for (final i in items)
          if (spanFor(i).$1 > from) spanFor(i).$1,
      ].fold(from + 7 * 3600000, min);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        _scroll.jumpTo(
          (y(first) - 24).clamp(0, _scroll.position.maxScrollExtent),
        );
      });
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SpanSwitch(
            [
              whenLabel(_day, today),
              if (daysBetween(today, _day) >= -1)
                DateFormat('E, d.M.', 'de').format(DateTime.parse(_day)),
            ].join(' · '),
            onTitle: _pickDay,
            onEarlier: () => _move(-1),
            onLater: _day.compareTo(today) < 0 ? () => _move(1) : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${durationLabel((to - from - free) ~/ 1000)} belegt · '
                  '${durationLabel(free ~/ 1000)} frei',
                ),
              ),
              IconButton(
                tooltip: 'Kleiner',
                icon: const Icon(Icons.zoom_out),
                onPressed: _scale == 0 ? null : () => _zoom(-1),
              ),
              IconButton(
                tooltip: 'Größer',
                icon: const Icon(Icons.zoom_in),
                onPressed: _scale == _scales.length - 1 ? null : () => _zoom(1),
              ),
            ],
          ),
        ),
        if (all.where((t) => t.isWholeDay).toList() case final whole
            when whole.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final t in whole)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text('${_nameOf(t)}: ${_describe(t)}'),
                      onPressed: () => editEntry(context, ref, old: t),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: SpanSwipe(
            onEarlier: () => _move(-1),
            onLater: _day.compareTo(today) < 0 ? () => _move(1) : null,
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: LayoutBuilder(
                builder: (context, box) {
                  final width = box.maxWidth - _left;
                  return SizedBox(
                    // Room for something that has only just begun.
                    height: height + _least,
                    child: Stack(
                      // The first hour stands half above it.
                      clipBehavior: Clip.none,
                      children: [
                        for (final (at, label) in _hours(from, to))
                          Positioned(
                            top: y(at),
                            left: 0,
                            right: 0,
                            child: _HourLine(label),
                          ),
                        for (final (start, end) in gaps)
                          Positioned(
                            top: y(start) + 1,
                            left: _left,
                            right: 0,
                            height: y(end) - y(start) - 2,
                            child: _Gap(
                              (end - start) ~/ 1000,
                              () => _fill(start, end),
                            ),
                          ),
                        for (final s in slots)
                          Positioned(
                            top: y(s.from),
                            left: _left + width * s.lane / s.lanes,
                            width: width / s.lanes - (s.lanes > 1 ? 2 : 0),
                            height: max(_least, y(s.to) - y(s.from)) - 1,
                            child: switch (s.item) {
                              final Session session => _Block(
                                name: ref
                                    .read(trackingActions)
                                    .titleOf(session),
                                text: session.running ? 'läuft' : 'pausiert',
                                color: _activityOf(session.activityId)?.color,
                                onTap: () => openSession(context, session),
                              ),
                              final item => _Block(
                                name: _nameOf(item as Tracked),
                                text: _describe(item),
                                color: _activityOf(item.entry.activityId)
                                    ?.color,
                                onTap: () => editEntry(context, ref, old: item),
                                onHold: () => _menu(item),
                              ),
                            },
                          ),
                        if (now >= from && now < dayEnd)
                          Positioned(
                            top: y(now),
                            left: _left - 6,
                            right: 0,
                            child: Container(
                              height: 2,
                              color: theme.colorScheme.error,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Every full hour, also when clocks change.
  Iterable<(int, String)> _hours(int from, int to) sync* {
    final step = _scale == 0 ? 2 : 1;
    for (var at = from; at <= to; at += step * 3600000) {
      yield (
        at,
        DateFormat.Hm('de').format(DateTime.fromMillisecondsSinceEpoch(at)),
      );
    }
  }
}

class _HourLine extends StatelessWidget {
  const _HourLine(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(left: 42),
          height: 1,
          color: theme.colorScheme.outlineVariant,
        ),
        Positioned(
          top: -7,
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap(this.seconds, this.onTap);

  final int seconds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = '${durationLabel(seconds)} frei';
    return Semantics(
      label: '$label, nachtragen',
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: LayoutBuilder(
          builder: (_, box) => box.maxHeight < 16
              ? const SizedBox.expand()
              : Center(
                  // Covers the line of an hour behind it.
                  child: Container(
                    color: colors.surface,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '+ $label',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.1,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.name,
    required this.text,
    required this.color,
    required this.onTap,
    this.onHold,
  });

  final String name, text;

  /// Null without an activity.
  final int? color;
  final VoidCallback onTap;
  final VoidCallback? onHold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    final own = color == null ? scheme.outline : Color(color!);
    return Material(
      color: Color.alphaBlend(own.withValues(alpha: .22), scheme.surface),
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: HoldAction(
        onHold,
        (menu) => InkWell(
          onTap: onTap,
          onLongPress: menu,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(color: own, child: const SizedBox(width: 4)),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) {
                    final tall = box.maxHeight >= 38;
                    return Padding(
                      padding: EdgeInsets.fromLTRB(6, tall ? 4 : 1, 4, 0),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (text.isNotEmpty)
                              TextSpan(text: tall ? '\n$text' : ' · $text'),
                          ],
                        ),
                        maxLines: tall ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.2,
                          color: scheme.onSurface,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
