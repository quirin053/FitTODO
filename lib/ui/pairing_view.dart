import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../core/correlation.dart';
import '../core/period.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/stats.dart';
import '../data/tracking.dart';
import 'common.dart';
import 'history.dart';
import 'measure_picker.dart';

/// Two metrics against each other, such as sleep and training.
class PairingView extends ConsumerStatefulWidget {
  const PairingView({super.key, this.activityId, required this.onDay});

  /// Comes first, unless it is compared already.
  final String? activityId;
  final ValueChanged<String> onDay;

  @override
  ConsumerState<PairingView> createState() => _PairingViewState();
}

class _PairingViewState extends ConsumerState<PairingView> {
  late Pairing _p = () {
    final last = ref.read(pairingProvider), id = widget.activityId;
    return id == null || last.a?.activityId == id || last.b?.activityId == id
        ? last
        : last.copyWith(a: firstSide(ref, id));
  }();
  Point? _chosen;

  /// Stays for the next time.
  void _change(Pairing p) {
    setState(() {
      _p = p;
      _chosen = null;
    });
    ref.read(storeProvider).write([
      SettingsCompanion(id: const Value('pairing'), value: Value(p.encode())),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final a = measureOf(ref, _p.a), b = measureOf(ref, _p.b);
    final points = a == null || b == null
        ? null
        : ref.watch(pointsProvider(_p));
    Widget side(String hint, Side? s, bool known, void Function(Side) set) =>
        Card(
          child: ListTile(
            title: Text(
              s == null || !known ? 'Wert wählen' : sideLabel(ref, s),
            ),
            subtitle: Text(hint),
            trailing: const Icon(Icons.expand_more),
            onTap: () async {
              final next = await pickSide(context, ref);
              if (next != null) set(next);
            },
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        side(
          'Wenn das steigt …',
          _p.a,
          a != null,
          (s) => _change(_p.copyWith(a: s)),
        ),
        side(
          '… was macht dann das?',
          _p.b,
          b != null,
          (s) => _change(_p.copyWith(b: s)),
        ),
        SegmentedButton<Period>(
          showSelectedIcon: false,
          segments: [
            for (final p in const [Period.day, Period.week, Period.month])
              ButtonSegment(value: p, label: Text(p.per)),
          ],
          selected: {_p.period},
          onSelectionChanged: (s) => _change(_p.copyWith(period: s.single)),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (days, label) in const [
              (90, '3 Monate'),
              (365, '1 Jahr'),
              (0, 'Alles'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _p.days == days,
                onSelected: (_) => _change(_p.copyWith(days: days)),
              ),
            FilterChip(
              label: Text(switch (_p.period) {
                Period.day => 'Zweites am Tag danach',
                Period.week => 'Zweites eine Woche danach',
                _ => 'Zweites einen Monat danach',
              }),
              selected: _p.later != 0,
              onSelected: (on) => _change(_p.copyWith(later: on ? 1 : 0)),
            ),
            FilterChip(
              label: const Text('Ohne Eintrag zählt 0'),
              selected: _p.zero,
              onSelected: (on) => _change(_p.copyWith(zero: on)),
            ),
          ],
        ),
        if (_p.a == null || _p.b == null)
          const EmptyHint(
            Icons.scatter_plot_outlined,
            'Wähle zwei Werte, zum Beispiel Schlaf und die Distanz beim '
            'Laufen.',
          )
        else if (points != null && a != null && b != null)
          _result(context, points, a, b),
      ],
    );
  }

  Widget _result(
    BuildContext context,
    List<Point> points,
    Measure a,
    Measure b,
  ) {
    final theme = Theme.of(context), n = points.length;
    final spans = '$n ${n == 1 ? _p.period.label : _p.period.many}';
    if (points.isEmpty) {
      return EmptyHint(
        Icons.scatter_plot_outlined,
        '0 ${_p.period.many}, an denen beides erfasst ist.',
      );
    }
    final found = relate(points), few = n < fewPoints;
    final what = '${sideLabel(ref, _p.a!)} und ${sideLabel(ref, _p.b!)}';
    final verdict = few
        ? 'Nur $spans mit beiden Werten. Das ist zu wenig für eine Aussage, '
              'es sollten mindestens $fewPoints sein.'
        : found == null
        ? 'Einer der beiden Werte ist immer gleich.'
        : !isClear(found.r, n)
        ? 'Kein klarer Zusammenhang. So könnten die Punkte auch zufällig '
              'liegen.'
        : '${switch (found.r.abs()) {
                >= .7 => 'Starker',
                >= .4 => 'Deutlicher',
                _ => 'Schwacher',
              }} Zusammenhang: Je mehr ${sideLabel(ref, _p.a!)}, '
              'desto ${found.r > 0 ? 'mehr' : 'weniger'} ${sideLabel(ref, _p.b!)}.';
    final chosen = points.contains(_chosen) ? _chosen : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                if (few)
                  Icon(Icons.warning_amber, color: theme.colorScheme.error),
                Expanded(
                  child: Text(verdict, style: theme.textTheme.titleSmall),
                ),
              ],
            ),
            Semantics(
              label: 'Punktwolke: $what, $spans',
              child: ScatterChart(
                points,
                a,
                b,
                // A line through a handful of points would promise too much.
                line: few ? null : found,
                chosen: chosen,
                onChosen: (p) => setState(() => _chosen = p),
              ),
            ),
            if (chosen != null)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_p.period == Period.day ? DateFormat('E, d.M.yyyy', 'de').format(DateTime.parse(chosen.span)) : _p.period.title(chosen.span, ref.watch(todayProvider))}: '
                      '${a.show(chosen.x)} · ${b.show(chosen.y)}',
                    ),
                  ),
                  if (_p.period == Period.day)
                    TextButton(
                      onPressed: () => widget.onDay(chosen.span),
                      child: const Text('Zeitachse'),
                    ),
                ],
              ),
            if (found != null && !few)
              Text(
                'Ab ${a.show(found.middle)}: Ø ${b.show(_round(b, found.above))}. '
                'Darunter: Ø ${b.show(_round(b, found.below))}.',
              ),
            Text(
              [
                spans,
                if (found != null)
                  'r = ${found.r.toStringAsFixed(2).replaceFirst('.', ',')}',
                'Ein Zusammenhang ist noch keine Ursache.',
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  /// Means have more digits than anybody measured.
  static double _round(Measure m, double base) {
    if (m.isTime) return base.roundToDouble();
    final factor = m.toShown(1);
    final shown = base * factor, digits = shown.abs() >= 100 ? 1 : 10;
    return (shown * digits).round() / digits / factor;
  }
}

/// One dot for each span, a tap chooses the nearest.
class ScatterChart extends StatelessWidget {
  const ScatterChart(
    this.points,
    this.a,
    this.b, {
    super.key,
    this.line,
    this.chosen,
    required this.onChosen,
  });

  final List<Point> points;
  final Measure a, b;
  final Relation? line;
  final Point? chosen;
  final ValueChanged<Point> onChosen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final painter = _ScatterPainter(
      this,
      ink: colors.primary,
      grid: colors.outlineVariant,
      surface: theme.cardTheme.color ?? colors.surface,
      text: theme.textTheme.labelSmall!.copyWith(
        color: colors.onSurfaceVariant,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('↑ ${painter.y.title}', style: painter.text),
        LayoutBuilder(
          builder: (_, box) {
            final size = Size(box.maxWidth, 260);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                double far(Point p) =>
                    (painter.place(p, size) - d.localPosition).distance;
                onChosen(points.reduce((a, b) => far(a) <= far(b) ? a : b));
              },
              child: CustomPaint(size: size, painter: painter),
            );
          },
        ),
        Text(
          '${painter.x.title} →',
          textAlign: TextAlign.end,
          style: painter.text,
        ),
      ],
    );
  }
}

/// An axis with round numbers around everything in [values].
class _Axis {
  _Axis(Measure m, Iterable<double> values)
    : unit = AxisUnit(m, values.reduce(max)) {
    final shown = values.map(unit.shown);
    final least = shown.reduce(min), most = shown.reduce(max);
    step = most > least ? niceStep(most - least) : max(1, most.abs() / 2);
    low = (least / step).floor() * step;
    count = max(1, ((most - low) / step).ceil());
  }

  final AxisUnit unit;
  late final double step, low;
  late final int count;

  String get title => unit.title;

  /// From 0 to 1, for a value in the base unit.
  double at(double base) => (unit.shown(base) - low) / (step * count);
  Iterable<String> get labels => [
    for (var i = 0; i <= count; i++)
      (unit.format ?? formatNumber)(low + i * step),
  ];
}

class _ScatterPainter extends CustomPainter {
  _ScatterPainter(
    this.chart, {
    required this.ink,
    required this.grid,
    required this.surface,
    required this.text,
  }) : x = _Axis(chart.a, chart.points.map((p) => p.x)),
       y = _Axis(chart.b, chart.points.map((p) => p.y)) {
    _rows = [for (final l in y.labels) _label(l)];
    _left = _rows.map((t) => t.width).reduce(max) + 8;
  }

  final ScatterChart chart;
  final Color ink, grid, surface;
  final TextStyle text;
  final _Axis x, y;
  late final List<TextPainter> _rows;
  late final double _left;

  static const _top = 8.0, _bottom = 20.0, _right = 10.0;

  TextPainter _label(String s) => TextPainter(
    text: TextSpan(text: s, style: text),
    textDirection: TextDirection.ltr,
  )..layout();

  Offset _at(double fx, double fy, Size size) => Offset(
    _left + (size.width - _left - _right) * fx,
    size.height - _bottom - (size.height - _bottom - _top) * fy,
  );

  Offset place(Point p, Size size) => _at(x.at(p.x), y.at(p.y), size);

  @override
  void paint(Canvas canvas, Size size) {
    final hairline = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final (i, l) in _rows.indexed) {
      final from = _at(0, i / y.count, size), to = _at(1, i / y.count, size);
      canvas.drawLine(from, to, hairline);
      l.paint(canvas, Offset(_left - 8 - l.width, from.dy - l.height / 2));
    }
    var free = double.negativeInfinity;
    for (final (i, s) in x.labels.indexed) {
      final from = _at(i / x.count, 0, size), l = _label(s);
      canvas.drawLine(from, _at(i / x.count, 1, size), hairline);
      final left = (from.dx - l.width / 2).clamp(0.0, size.width - l.width);
      if (left < free) continue;
      free = left + l.width + 6;
      l.paint(canvas, Offset(left, size.height - _bottom + 4));
    }

    if (chart.line case final line?) {
      final xs = chart.points.map((p) => p.x);
      Offset on(double v) =>
          _at(x.at(v), y.at(line.start + line.slope * v), size);
      canvas
        ..save()
        ..clipRect(Rect.fromPoints(_at(0, 0, size), _at(1, 1, size)))
        ..drawLine(
          on(xs.reduce(min)),
          on(xs.reduce(max)),
          Paint()
            ..color = text.color!
            ..strokeWidth = 2,
        )
        ..restore();
    }
    for (final p in chart.points) {
      canvas
        ..drawCircle(place(p, size), 5, Paint()..color = surface)
        ..drawCircle(
          place(p, size),
          4,
          Paint()..color = ink.withValues(alpha: .7),
        );
    }
    if (chart.chosen case final p?) {
      canvas
        ..drawCircle(place(p, size), 9, Paint()..color = text.color!)
        ..drawCircle(place(p, size), 7, Paint()..color = surface)
        ..drawCircle(place(p, size), 5, Paint()..color = ink);
    }
  }

  @override
  bool shouldRepaint(_ScatterPainter old) => true;
}
