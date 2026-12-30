import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/derived.dart';
import '../core/period.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/goals.dart';
import '../data/providers.dart';
import '../data/tracking.dart';
import 'activity_page.dart';
import 'icons.dart';
import 'tags.dart';

/// Everything that was tracked, over all activities.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verlauf')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: const [HistorySection(null)],
        ),
      ),
    ),
  );
}

/// Chart over several days, weeks, months or years, and what the chosen one contains.
/// Bars, totals and entries come from the same rows.
class HistorySection extends ConsumerStatefulWidget {
  const HistorySection(this.activityId, {super.key});

  /// Null for the time of all activities.
  final String? activityId;

  @override
  ConsumerState<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends ConsumerState<HistorySection> {
  var _period = Period.week;
  String? _metric;

  /// Only entries with this tag, null for all.
  String? _tag;

  /// Chosen span, counted back from the present one.
  int _ago = 0;

  int get _count => switch (_period) {
    Period.day => 14,
    Period.year => 6,
    _ => 12,
  };

  /// How many spans the trend takes the mean of, none for years.
  int get _window => switch (_period) {
    Period.day => 7,
    Period.week => 4,
    Period.month => 3,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), today = ref.watch(todayProvider);
    final measures =
        ref.watch(shownMeasuresProvider)[widget.activityId] ??
        const <Measure>[];
    if (measures.isEmpty) return const SizedBox();
    final measure = measures.firstWhere(
      (m) => m.id == _metric,
      orElse: () => measures.first,
    );
    final present = _period.startOf(today), page = _ago ~/ _count;
    final starts = [
      for (var i = _count - 1; i >= 0; i--)
        _period.shift(present, -page * _count - i),
    ];
    // The trend begins before the first column.
    final before = [
      for (var i = _window - 1; i > 0; i--) _period.shift(starts.first, -i),
    ];
    final here = ref.watch(hereProvider);
    final own = {for (final a in ref.watch(ownActivitiesProvider)) a.id};
    final all = [
      for (final t
          in ref
                  .watch(
                    spanProvider((
                      activityId: widget.activityId,
                      from: before.firstOrNull ?? starts.first,
                      to: _period.shift(starts.last, 1),
                    )),
                  )
                  .value ??
              const <Tracked>[])
        if (widget.activityId != null ||
            own.contains(t.entry.activityId) ||
            t.entry.activityId == null &&
                here.home(t.task?.profile ?? mainProfile) == here.profile)
          t,
    ];
    final tag = here.tags[_tag];
    final entries = [
      for (final t in all)
        if (tag == null || t.tags.contains(tag.id)) t,
    ];
    final spans = <String, List<Tracked>>{};
    for (final t in entries.reversed) {
      (spans[_period.startOf(t.entry.day)] ??= []).add(t);
    }
    final totals = {
      for (final MapEntry(:key, :value) in spans.entries)
        key: ?amountOf(value, measure),
    };
    final chosen = _period.shift(present, -_ago);
    bool isInside(Tracked t) => _period.startOf(t.entry.day) == chosen;
    final inside = entries.where(isInside).toList();
    final byTags = _byTags(all.where(isInside).toList(), measure);
    final goal =
        (ref.watch(goalsProvider).value?[widget.activityId] ?? <Goal>[])
            .where(
              (g) =>
                  g.counts == GoalCount.value &&
                  g.metricId == measure.id &&
                  g.period == _period &&
                  g.tagId == tag?.id,
            )
            .firstOrNull;
    final trend = _window == 0
        ? const <double?>[]
        : trendOf([
            for (final s in [...before, ...starts])
              // The present span is not over yet.
              if (s == present)
                null
              else if (measure.metric.aggregation == Aggregation.sum)
                totals[s] ?? 0
              else
                totals[s],
          ], _window).skip(before.length).toList();

    // Long times are easier to read in hours.
    final highest = [
      for (final s in starts) totals[s] ?? 0.0,
      ...trend.nonNulls,
    ].fold(goal?.most ?? goal?.value ?? 0.0, max);
    final unit = measure.isTime
        ? (highest >= 7200 ? 'h' : 'min')
        : measure.unit;
    double shown(double base) => measure.isTime
        ? base / measure.dimension.factor(unit)
        : measure.toShown(base);
    final paced = measure is DerivedMeasure && measure.derived == Derived.pace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SegmentedButton<Period>(
          showSelectedIcon: false,
          segments: [
            for (final p in Period.values)
              if (p != Period.total)
                ButtonSegment(value: p, label: Text(p.label)),
          ],
          selected: {_period},
          onSelectionChanged: (s) => setState(() {
            _period = s.single;
            _ago = 0;
          }),
        ),
        if (measures.length > 1)
          Wrap(
            spacing: 8,
            children: [
              for (final m in measures)
                ChoiceChip(
                  label: Text(m.name),
                  selected: m.id == measure.id,
                  onSelected: (_) => setState(() => _metric = m.id),
                ),
            ],
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${measure.name} in $unit ${_period.per}',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (tag != null)
                      TagChip(
                        tag,
                        selected: true,
                        onDeleted: () => setState(() => _tag = null),
                      ),
                  ],
                ),
                GestureDetector(
                  onHorizontalDragEnd: (d) {
                    final back = (d.primaryVelocity ?? 0) > 0;
                    if (!back && page == 0) return;
                    setState(
                      () =>
                          _ago = back ? (page + 1) * _count : page * _count - 1,
                    );
                  },
                  child: HistoryChart(
                    values: [for (final s in starts) shown(totals[s] ?? 0)],
                    labels: [for (final s in starts) _short(s)],
                    hints: [
                      for (final s in starts)
                        [
                          '${_period.title(s, today)}: '
                              '${measure.show(totals[s] ?? 0)}',
                          if (trend.elementAtOrNull(starts.indexOf(s))
                              case final v?)
                            'Ø ${measure.show(v)}',
                        ].join(' · '),
                    ],
                    chosen: starts.indexOf(chosen),
                    format: paced
                        ? (v) => formatDuration((v * 60).round())
                        : null,
                    line: measure.metric.aggregation != Aggregation.sum,
                    goals: [
                      if (goal != null && goal.value > 0)
                        (
                          shown(goal.value),
                          'Goal ${formatNumber(shown(goal.value))}',
                        ),
                      if (goal?.most case final most?)
                        (shown(most), 'Höchstens ${formatNumber(shown(most))}'),
                    ],
                    trend: [for (final v in trend) v == null ? null : shown(v)],
                    onChosen: (i) =>
                        setState(() => _ago = page * _count + _count - 1 - i),
                  ),
                ),
                if (trend.any((v) => v != null && v > 0))
                  Row(
                    spacing: 6,
                    children: [
                      Container(
                        width: 16,
                        height: 2,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      Text(
                        'Durchschnitt über $_window ${_period.many}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Früher',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _ago++),
            ),
            Expanded(
              child: Text(
                _period.title(chosen, today),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Später',
              icon: const Icon(Icons.chevron_right),
              onPressed: _ago == 0 ? null : () => setState(() => _ago--),
            ),
          ],
        ),
        if (byTags.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: byTags,
              ),
            ),
          ),
        if (inside.isNotEmpty)
          Card(
            child: Column(
              children: widget.activityId == null
                  ? _byActivity(inside)
                  : [
                      for (final m in measures)
                        if (_total(inside, m) case final v?)
                          ListTile(
                            dense: true,
                            title: Text(m.name),
                            trailing: Text(
                              m.show(v),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                    ],
            ),
          ),
        EntryList(inside, widget.activityId == null ? const [] : measures),
      ],
    );
  }

  /// The entries come latest first.
  double? _total(Iterable<Tracked> entries, Measure m) =>
      amountOf(entries.toList().reversed, m);

  /// How the chosen span is made up. An entry with two tags counts for both. A
  /// tap shows one tag alone.
  List<Widget> _byTags(List<Tracked> inside, Measure measure) {
    final theme = Theme.of(context), tags = ref.watch(treeProvider).tags;
    List<Tracked> of(bool Function(Tracked) test) =>
        inside.where(test).toList();
    final parts = [
      for (final t in tags.values)
        if (_total(of((e) => e.tags.contains(t.id)), measure) case final v?)
          (tag: t as Tag?, value: v),
    ]..sort((a, b) => b.value.compareTo(a.value));
    if (parts.isEmpty) return const [];
    final rest = _total(of((e) => !e.tags.any(tags.containsKey)), measure);
    if (rest != null) parts.add((tag: null, value: rest));
    final highest = parts.map((p) => p.value).reduce(max);
    final sum = measure.metric.aggregation == Aggregation.sum
        ? _total(inside, measure)!
        : null;
    return [
      for (final (:tag, :value) in parts)
        InkWell(
          onTap: tag == null
              ? null
              : () => setState(() => _tag = _tag == tag.id ? null : tag.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              spacing: 4,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(tag?.name ?? 'Ohne Tags')),
                    Text(
                      [
                        measure.show(value),
                        if (sum != null && sum > 0)
                          '${(value / sum * 100).round()} %',
                      ].join(' · '),
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: highest == 0 ? 0 : value / highest,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: tag == null
                      ? theme.colorScheme.outline
                      : Color(tag.color),
                ),
              ],
            ),
          ),
        ),
    ];
  }

  List<Widget> _byActivity(List<Tracked> inside) {
    final all = ref.watch(shownMeasuresProvider);
    final activities = {
      for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
        a.id: a,
    };
    final groups = <String?, List<Tracked>>{};
    for (final t in inside) {
      (groups[t.entry.activityId] ??= []).add(t);
    }
    return [
      if (_total(inside, all[null]!.first) case final time?)
        ListTile(
          leading: const Icon(Icons.schedule),
          title: const Text('Zeit zusammen'),
          trailing: Text(
            all[null]!.first.show(time),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      for (final MapEntry(key: id, value: entries) in groups.entries)
        ListTile(
          leading: switch (activities[id]) {
            final a? => IconBadge(a.icon, a.color),
            null => const Icon(Icons.task_alt),
          },
          title: Text(activities[id]?.name ?? 'Tasks ohne Activity'),
          subtitle: Text(
            [
              for (final m in all[id] ?? const <Measure>[])
                if (_total(entries, m) case final v?) m.show(v),
            ].join(' · '),
          ),
          trailing: Text('${entries.length} ×'),
          onTap: activities[id] == null
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => ActivityPage(id!)),
                ),
        ),
    ];
  }

  String _short(String start) {
    final d = DateTime.parse(start);
    return switch (_period) {
      Period.day => DateFormat('E', 'de').format(d).substring(0, 2),
      Period.month => DateFormat('MMM', 'de').format(d).replaceAll('.', ''),
      Period.year => '${d.year}',
      _ => 'KW ${weekOf(start)}',
    };
  }
}

/// Columns for sums, a line for everything else.
class HistoryChart extends StatelessWidget {
  const HistoryChart({
    super.key,
    required this.values,
    required this.labels,
    required this.hints,
    required this.chosen,
    required this.line,
    required this.goals,
    required this.onChosen,
    this.trend = const [],
    this.format,
  });

  final List<double> values;

  /// A thin line above everything else, with a place for each value or empty.
  final List<double?> trend;

  /// Instead of plain numbers, such as "5:00".
  final String Function(double value)? format;

  /// Shown below the axis and on hover, one for each value.
  final List<String> labels, hints;
  final int chosen;
  final bool line;
  final List<(double, String)> goals;
  final ValueChanged<int> onChosen;

  static const _height = 190.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final painter = _ChartPainter(
      this,
      ink: colors.primary,
      text: theme.textTheme.labelSmall!.copyWith(
        color: colors.onSurfaceVariant,
      ),
      grid: colors.outlineVariant,
      band: colors.surfaceContainerHighest,
      surface: theme.cardTheme.color ?? colors.surface,
    );
    return SizedBox(
      height: _height,
      child: CustomPaint(
        painter: painter,
        child: Padding(
          padding: EdgeInsets.only(left: painter.left),
          child: Row(
            children: [
              for (final (i, hint) in hints.indexed)
                Expanded(
                  child: Tooltip(
                    message: hint,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChosen(i),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Distance between grid lines: 1, 2 or 5 times a power of ten.
double niceStep(double highest) {
  final power = pow(10, (log(highest / 4) / ln10).floor()).toDouble();
  return [
    1,
    2,
    5,
    10,
  ].map((f) => f * power).firstWhere((s) => s * 4 >= highest);
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(
    this.chart, {
    required this.ink,
    required this.text,
    required this.grid,
    required this.band,
    required this.surface,
  }) {
    final all = [
      ...chart.values,
      ...chart.trend.nonNulls,
      for (final (goal, _) in chart.goals) goal,
    ];
    final highest = all.reduce(max);
    // Columns need a base of zero, a line shows changes better close up.
    final present = all.where((v) => v > 0);
    final lowest = chart.line && present.isNotEmpty ? present.reduce(min) : 0.0;
    step = highest > lowest ? niceStep(highest - lowest) : highest / 2;
    if (step == 0) step = 1;
    low = lowest == highest ? 0 : (lowest / step).floor() * step;
    lines = max(1, ((highest - low) / step).ceil());
    ticks = [
      for (var i = 0; i <= lines; i++)
        _label((chart.format ?? formatNumber)(low + i * step)),
    ];
    left = ticks.map((t) => t.width).reduce(max) + 8;
  }

  final HistoryChart chart;
  final Color ink, grid, band, surface;
  final TextStyle text;
  late double step;
  late final double low, left;
  late final int lines;
  late final List<TextPainter> ticks;

  static const _top = 20.0, _bottom = 20.0;

  TextPainter _label(String s, [TextStyle? style]) => TextPainter(
    text: TextSpan(text: s, style: style ?? text),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final values = chart.values;
    final base = size.height - _bottom,
        slot = (size.width - left) / values.length;
    double x(int i) => left + slot * (i + .5);
    double y(double v) => base - (base - _top) * (v - low) / (step * lines);

    canvas.drawRRect(
      RRect.fromLTRBR(
        x(chart.chosen) - slot / 2,
        0,
        x(chart.chosen) + slot / 2,
        size.height,
        const Radius.circular(6),
      ),
      Paint()..color = band,
    );
    final hairline = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final (i, tick) in ticks.indexed) {
      final at = y(low + i * step);
      canvas.drawLine(Offset(left, at), Offset(size.width, at), hairline);
      tick.paint(canvas, Offset(left - 8 - tick.width, at - tick.height / 2));
    }

    final fill = Paint()..color = ink;
    if (chart.line) {
      final points = [
        for (final (i, v) in values.indexed)
          if (v > 0) Offset(x(i), y(v)),
      ];
      canvas.drawPath(
        Path()..addPolygon(points, false),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      for (final p in points) {
        canvas
          ..drawCircle(p, 6, Paint()..color = surface)
          ..drawCircle(p, 4, fill);
      }
    } else {
      final width = min(24, slot * .62) / 2;
      for (final (i, v) in values.indexed) {
        if (v <= 0) continue;
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            x(i) - width,
            min(y(v), base - 1),
            x(i) + width,
            base,
            topLeft: const Radius.circular(4),
            topRight: const Radius.circular(4),
          ),
          fill,
        );
      }
    }

    // Stands apart from the columns by a border in the color behind them.
    if (chart.trend.any((v) => v != null && v > 0)) {
      final path = Path();
      var drawing = false;
      for (final (i, v) in chart.trend.indexed) {
        if (v == null) continue;
        drawing ? path.lineTo(x(i), y(v)) : path.moveTo(x(i), y(v));
        drawing = true;
      }
      for (final (color, width) in [(surface, 5.0), (text.color!, 2.0)]) {
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    for (final (value, name) in chart.goals) {
      final at = y(value),
          dash = Paint()
            ..color = text.color!
            ..strokeWidth = 1.5;
      for (var from = left; from < size.width; from += 10) {
        canvas.drawLine(
          Offset(from, at),
          Offset(min(from + 6, size.width), at),
          dash,
        );
      }
      final label = _label(name);
      canvas.drawRect(
        Rect.fromLTWH(
          left + 2,
          at - label.height - 3,
          label.width + 4,
          label.height + 1,
        ),
        Paint()..color = surface.withValues(alpha: .85),
      );
      label.paint(canvas, Offset(left + 4, at - label.height - 2));
    }

    // Only the chosen value is written out, the others follow on demand.
    if (values[chart.chosen] case final v when v > 0) {
      final label = _label(
        chart.format?.call(v) ??
            formatNumber(v >= 10 ? (v * 10).round() / 10 : v),
        text.copyWith(fontWeight: FontWeight.w700),
      );
      label.paint(
        canvas,
        Offset(
          (x(chart.chosen) - label.width / 2).clamp(
            left,
            size.width - label.width,
          ),
          max(0, y(v) - label.height - (chart.line ? 8 : 3)),
        ),
      );
    }

    // As many labels as fit, counted from the latest.
    final below = [for (final l in chart.labels) _label(l)];
    final every = ((below.map((l) => l.width).reduce(max) + 6) / slot).ceil();
    for (var i = below.length - 1; i >= 0; i -= every) {
      below[i].paint(
        canvas,
        Offset(
          (x(i) - below[i].width / 2).clamp(0, size.width - below[i].width),
          base + 4,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
