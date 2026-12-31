import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/period.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/ledger.dart';
import '../data/providers.dart';
import '../data/sharing.dart';
import '../data/space_stats.dart';
import 'common.dart';
import 'history.dart';
import 'people.dart';
import 'task_tile.dart';

Future<void> openSpaceStats(BuildContext context, String space) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => SpaceStatsPage(space)),
    );

/// Who does what in a shared folder or profile.
class SpaceStatsPage extends ConsumerStatefulWidget {
  const SpaceStatsPage(this.id, {super.key});

  final String id;

  @override
  ConsumerState<SpaceStatsPage> createState() => _SpaceStatsPageState();
}

class _SpaceStatsPageState extends ConsumerState<SpaceStatsPage> {
  static const _count = 12, _shown = 30;

  var _period = Period.week;
  var _figure = PeopleFigure.done;
  int _ago = 0;

  /// Null for everybody.
  String? _person;

  String _write(double v) =>
      _figure.isTime ? durationLabel(v.round()) : formatNumber(v);

  @override
  Widget build(BuildContext context) {
    final space = ref.watch(spacesProvider)[widget.id];
    final stats = ref.watch(spaceStatsProvider(widget.id));
    return Scaffold(
      appBar: AppBar(title: Text(space?.name ?? 'Statistik')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: space == null
              ? const EmptyHint(Icons.group_off_outlined, 'Nicht mehr geteilt')
              : stats == null
              ? const Center(child: CircularProgressIndicator())
              : _content(context, space, stats),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Space space, SpaceStats stats) {
    final theme = Theme.of(context), today = ref.watch(todayProvider);
    final tree = stats.tree, people = stats.people;
    final present = _period.startOf(today);
    final chosen = _period.shift(present, -_ago);
    // The course of everything goes by years.
    final step = _period == Period.total ? Period.year : _period;
    final page = _ago ~/ _count, last = step.startOf(today);
    final starts = [
      for (var i = _count - 1; i >= 0; i--)
        step.shift(last, -page * _count - i),
    ];
    if (_period == Period.total) {
      final first = Period.year.startOf(stats.first ?? today);
      starts.removeWhere((s) => s.compareTo(first) < 0);
    }
    List<Part> only(Iterable<Part> parts) => [
      for (final p in parts)
        if (_person == null || p.person == _person) p,
    ];
    final all = stats.of(_figure, _period, chosen), parts = only(all);
    final sums = SpaceStats.byPerson(all);
    final most = sums.values.fold<double>(0, max);
    String who(String id) =>
        tree.roles.isMe(id) ? 'Du' : tree.people[id]?.name ?? '?';
    String each(Map<String, double> values) => [
      for (final p in people)
        if ((values[p.id] ?? 0) > 0) '${who(p.id)} ${_write(values[p.id]!)}',
    ].join(' · ');

    Widget card(String title, List<Widget> children, {String? hint}) => Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(title, style: theme.textTheme.titleSmall),
            ),
            ...children,
            if (hint != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Text(hint, style: theme.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );

    /// One bar for each row, divided by person.
    List<Widget> divided(Iterable<(String, Map<String, double>)> rows) {
      final highest = rows
          .map((r) => r.$2.values.fold<double>(0, (a, b) => a + b))
          .fold<double>(0, max);
      return [
        for (final (name, values) in rows)
          _DividedRow(name, each(values), [
            for (final p in people)
              (color: Color(p.color), value: values[p.id] ?? 0),
          ], highest),
      ];
    }

    final lists = {for (final l in tree.lists) l.id: l.name};
    final byList = [
      for (final MapEntry(:key, :value) in stats.byList(parts).entries)
        (lists[key] ?? 'Ohne Liste', SpaceStats.byPerson(value)),
    ]..sort((a, b) => _sum(b.$2).compareTo(_sum(a.$2)));
    final duties = stats.duties(_period, chosen);
    final timely = stats.punctuality(_period, chosen);
    final turns = stats.turns(_period, chosen);
    final done = only(stats.of(PeopleFigure.done, _period, chosen))
      ..sort((a, b) => b.task.closedAt!.compareTo(a.task.closedAt!));
    void earlier() => setState(() => _ago = (page + 1) * _count);
    void later() => setState(() => _ago = page * _count - 1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        SegmentedButton<Period>(
          showSelectedIcon: false,
          segments: [
            for (final p in Period.values)
              if (p != Period.day)
                ButtonSegment(
                  value: p,
                  label: Text(p == Period.total ? 'Alles' : p.label),
                ),
          ],
          selected: {_period},
          onSelectionChanged: (s) => setState(() {
            _period = s.single;
            _ago = 0;
          }),
        ),
        if (_period != Period.total)
          SpanSwitch(
            _period.title(chosen, today),
            onEarlier: () => setState(() => _ago++),
            onLater: _ago == 0 ? null : () => setState(() => _ago--),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final f in PeopleFigure.values)
              ChoiceChip(
                label: Text(f.label),
                selected: f == _figure,
                onSelected: (_) => setState(() => _figure = f),
              ),
          ],
        ),
        const SizedBox(height: 8),
        card('${_figure.label} je Person', [
          for (final p in people)
            ShareRow(
              who(p.id),
              _write(sums[p.id] ?? 0),
              most == 0 ? 0 : (sums[p.id] ?? 0) / most,
              color: Color(p.color),
              selected: p.id == _person,
              onTap: () =>
                  setState(() => _person = p.id == _person ? null : p.id),
            ),
        ], hint: _hint(_figure)),
        const SizedBox(height: 12),
        card('Verlauf', [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
            child: SpanSwipe(
              onEarlier: _period == Period.total ? () {} : earlier,
              onLater: page == 0 ? null : later,
              child: _StackedChart(
                people: [
                  for (final p in people)
                    if (_person == null || p.id == _person) p,
                ],
                values: [
                  for (final s in starts)
                    SpaceStats.byPerson(only(stats.of(_figure, step, s))),
                ],
                labels: [for (final s in starts) shortSpan(step, s)],
                hints: [
                  for (final s in starts)
                    [
                      step.title(s, today),
                      each(
                        SpaceStats.byPerson(only(stats.of(_figure, step, s))),
                      ),
                    ].where((t) => t.isNotEmpty).join('\n'),
                ],
                chosen: _period == Period.total ? -1 : starts.indexOf(chosen),
                isTime: _figure.isTime,
                onChosen: _period == Period.total
                    ? (_) {}
                    : (i) =>
                          setState(() => _ago = page * _count + _count - 1 - i),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Wrap(
              spacing: 14,
              children: [
                for (final p in people)
                  if (_person == null || p.id == _person)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Icon(Icons.circle, size: 10, color: Color(p.color)),
                        Text(who(p.id), style: theme.textTheme.bodySmall),
                      ],
                    ),
              ],
            ),
          ),
        ]),
        if (parts.isNotEmpty) ...[
          const SizedBox(height: 12),
          card('Nach Listen', divided(byList)),
          const SizedBox(height: 12),
          card(
            'Nach Wochentag',
            divided([
              for (final MapEntry(:key, :value) in SpaceStats.byWeekday(
                parts,
              ).entries)
                (
                  DateFormat.EEEE('de').format(DateTime(2024, 1, key)),
                  SpaceStats.byPerson(value),
                ),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        card('Zugewiesen und erledigt', [
          for (final p in people)
            _PersonRow(p, who(p.id), _duty(duties[p.id]!)),
        ]),
        const SizedBox(height: 12),
        card('Pünktlich', [
          for (final p in people)
            _PersonRow(p, who(p.id), switch (timely[p.id]) {
              null => 'Nichts mit Frist erledigt',
              (:final inTime, :final all) =>
                '$inTime von $all · ${(inTime / all * 100).round()} %',
            }),
        ]),
        const SizedBox(height: 12),
        card('Jetzt offen', [
          for (final p in people)
            _PersonRow(p, who(p.id), _open(stats.open[p.id])),
          if (stats.open[null] case final free?)
            _PersonRow(null, 'Niemandem zugewiesen', _open(free)),
        ]),
        if (turns.isNotEmpty) ...[
          const SizedBox(height: 12),
          card('Wiederholte Tasks', [
            for (final t in turns)
              ListTile(
                dense: true,
                title: Text(t.template.title),
                subtitle: Text(
                  [
                    'Zuletzt ${who(t.last)} · ${whenLabel(_day(stats, t.at), today)}',
                    if (t.counts.isNotEmpty)
                      [
                        for (final p in people)
                          if (t.counts[p.id] case final n?) '${who(p.id)} $n ×',
                      ].join(' · '),
                  ].join('\n'),
                ),
                onTap: () => openTask(context, t.template.id),
              ),
          ]),
        ],
        if (space.isProfile) ...[
          const SizedBox(height: 12),
          _Purses(space, who),
          const SizedBox(height: 12),
          _Bought(space, who, _period, chosen),
        ],
        if (done.isNotEmpty) ...[
          const SizedBox(height: 12),
          card('Erledigte Tasks', [
            for (final p in done.take(_shown))
              ListTile(
                dense: true,
                leading: switch (tree.people[p.person]) {
                  final x? => PersonBadge(x, radius: 12),
                  _ => null,
                },
                title: Text(p.task.title),
                subtitle: Text('${who(p.person)} · ${whenLabel(p.day, today)}'),
                onTap: () => openTask(context, p.task.id),
              ),
            if (done.length > _shown)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text('und ${done.length - _shown} weitere'),
              ),
          ]),
        ],
      ],
    );
  }

  static double _sum(Map<String, double> values) =>
      values.values.fold(0, (a, b) => a + b);

  static String _day(SpaceStats stats, int at) =>
      todayAt(DateTime.fromMillisecondsSinceEpoch(at), stats.startHour);

  static String _duty(Duty d) {
    final text = [
      if (d.own > 0) '${d.own} eigene',
      if (d.free > 0) '${d.free} ohne Zuweisung',
      if (d.forOthers > 0) '${d.forOthers} für andere übernommen',
      if (d.byOthers > 0) '${d.byOthers} haben andere erledigt',
    ].join(' · ');
    return text.isEmpty ? 'Nichts' : text;
  }

  static String _open(({int open, int overdue})? o) => o == null
      ? 'Nichts'
      : [
          '${o.open} offen',
          if (o.overdue > 0) '${o.overdue} überfällig',
        ].join(' · ');

  static String _hint(PeopleFigure f) => switch (f) {
    PeopleFigure.done =>
      'Haben mehrere einen Task erledigt, zählt er für jede Person. Gezählt '
          'wird ab dem Teilen.',
    PeopleFigure.xp =>
      'XP der erledigten Tasks, gleich wer die Belohnung bekommt.',
    PeopleFigure.effort => 'Was für die erledigten Tasks geschätzt war.',
    PeopleFigure.time =>
      'Von allen, die ihre Zeit zeigen. Sie zählt an dem Tag, an dem der Task '
          'erledigt war.',
  };
}

class _PersonRow extends StatelessWidget {
  const _PersonRow(this.person, this.name, this.text);

  final Person? person;
  final String name, text;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    leading: person == null
        ? const CircleAvatar(
            radius: 12,
            child: Icon(Icons.person_off_outlined, size: 14),
          )
        : PersonBadge(person!, radius: 12),
    title: Text(name),
    subtitle: Text(text),
  );
}

/// A bar with a piece for each person, and what each has beside the name.
class _DividedRow extends StatelessWidget {
  const _DividedRow(this.name, this.text, this.pieces, this.highest);

  final String name, text;
  final List<({Color color, double value})> pieces;

  /// The value of the longest bar.
  final double highest;

  @override
  Widget build(BuildContext context) {
    final seen = [
      for (final p in pieces)
        if (p.value > 0) p,
    ];
    final rest = highest - seen.fold<double>(0, (sum, p) => sum + p.value);
    int flex(double v) => max(1, (v / highest * 1000).round());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(child: Text(name)),
              Expanded(child: Text(text, textAlign: TextAlign.end)),
            ],
          ),
          SizedBox(
            height: 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: [
                for (final p in seen)
                  Expanded(
                    flex: flex(p.value),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                if (highest > 0 && rest > 0) Spacer(flex: flex(rest)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What everybody has on the shared accounts now.
class _Purses extends ConsumerWidget {
  const _Purses(this.space, this.who);

  final Space space;
  final String Function(String) who;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final own = ref.watch(balancesProvider).value ?? const <String, double>{};
    final others = ref.watch(othersProvider).value ?? const {};
    double has(Person p, String account) =>
        tree.roles.isMe(p.id) ? own[account] ?? 0 : others[account]?[p.id] ?? 0;
    final shared = [
      for (final a in tree.purses)
        if (a.space == space.id) a,
    ];
    final xp = [
      generalXp(space.id),
      for (final a in shared)
        if (a.kind == AccountKind.skill) a.id,
    ];
    String level(double v) =>
        'Level ${ref.watch(levelProvider(v)).level} · ${formatNumber(v)} XP';
    return Card(
      child: Column(
        children: [
          const ListTile(dense: true, title: Text('Level und Guthaben')),
          for (final p in space.people)
            ListTile(
              dense: true,
              leading: PersonBadge(p, radius: 12),
              title: Text(who(p.id)),
              subtitle: Text(
                [
                  level(xp.fold(0, (sum, a) => sum + has(p, a))),
                  for (final a in shared)
                    '${a.name}: ${a.kind == AccountKind.skill ? level(has(p, a.id)) : formatNumber(has(p, a.id))}',
                ].join('\n'),
              ),
            ),
        ],
      ),
    );
  }
}

/// Shared rewards that were bought in a span.
class _Bought extends ConsumerWidget {
  const _Bought(this.space, this.who, this.period, this.start);

  final Space space;
  final String Function(String) who;
  final Period period;
  final String start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(shopRowsProvider).value;
    final startHour = ref.watch(dayStartProvider), me = space.me?.id;
    bool inside(int at) =>
        period.startOf(
          todayAt(DateTime.fromMillisecondsSinceEpoch(at), startHour),
        ) ==
        start;
    final counts = <String, Map<String, int>>{};
    void add(String reward, String person) {
      final of = counts[reward] ??= {};
      of[person] = (of[person] ?? 0) + 1;
    }

    if (rows != null) {
      for (final p in rows.purchases) {
        if (me != null && !p.isGift && inside(p.at)) add(p.rewardId, me);
      }
      for (final p in rows.shared) {
        if (p.personId != me && inside(p.at)) add(p.rewardId, p.personId);
      }
    }
    final rewards = [
      for (final r in rows?.rewards ?? const <Reward>[])
        if (r.space == space.id && counts.containsKey(r.id)) r,
    ];
    if (rewards.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Column(
        children: [
          const ListTile(dense: true, title: Text('Gekaufte Rewards')),
          for (final r in rewards)
            ListTile(
              dense: true,
              title: Text(r.name),
              subtitle: Text(
                [
                  for (final p in space.people)
                    if (counts[r.id]![p.id] case final n?) '${who(p.id)} $n ×',
                ].join(' · '),
              ),
            ),
        ],
      ),
    );
  }
}

/// Columns with a piece for each person.
class _StackedChart extends StatelessWidget {
  const _StackedChart({
    required this.people,
    required this.values,
    required this.labels,
    required this.hints,
    required this.chosen,
    required this.isTime,
    required this.onChosen,
  });

  final List<Person> people;
  final List<Map<String, double>> values;
  final List<String> labels, hints;
  final int chosen;
  final bool isTime;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final painter = _StackPainter(
      this,
      text: theme.textTheme.labelSmall!.copyWith(
        color: colors.onSurfaceVariant,
      ),
      grid: colors.outlineVariant,
      band: colors.surfaceContainerHighest,
    );
    return SizedBox(
      height: 190,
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

class _StackPainter extends CustomPainter {
  _StackPainter(
    this.chart, {
    required this.text,
    required this.grid,
    required this.band,
  }) {
    final highest = chart.values
        .map((v) => v.values.fold<double>(0, (a, b) => a + b))
        .fold<double>(0, max);
    // Seconds are hard to read along an axis.
    unit = !chart.isTime
        ? 1
        : highest >= 7200
        ? 3600
        : 60;
    step = highest == 0 ? 1 : max(niceStep(highest / unit), 1);
    lines = max(1, (highest / unit / step).ceil());
    final suffix = !chart.isTime
        ? ''
        : unit == 60
        ? ' min'
        : ' h';
    ticks = [
      for (var i = 0; i <= lines; i++)
        _label('${formatNumber(i * step)}$suffix'),
    ];
    left = ticks.map((t) => t.width).reduce(max) + 8;
  }

  final _StackedChart chart;
  final TextStyle text;
  final Color grid, band;
  late final double unit, step, left;
  late final int lines;
  late final List<TextPainter> ticks;

  static const _top = 12.0, _bottom = 20.0;

  TextPainter _label(String s) => TextPainter(
    text: TextSpan(text: s, style: text),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height - _bottom, count = chart.values.length;
    final slot = (size.width - left) / count;
    double height(double v) => (base - _top) * v / unit / (step * lines);
    if (chart.chosen >= 0) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          left + slot * chart.chosen,
          0,
          left + slot * (chart.chosen + 1),
          size.height,
          const Radius.circular(6),
        ),
        Paint()..color = band,
      );
    }
    final hairline = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final (i, tick) in ticks.indexed) {
      final at = base - height(i * step * unit);
      canvas.drawLine(Offset(left, at), Offset(size.width, at), hairline);
      tick.paint(canvas, Offset(left - 8 - tick.width, at - tick.height / 2));
    }
    final width = min(slot * .6, 24.0);
    var free = 0.0;
    for (var i = 0; i < count; i++) {
      final center = left + slot * (i + .5);
      var at = base;
      final seen = [
        for (final p in chart.people)
          if ((chart.values[i][p.id] ?? 0) > 0) p,
      ];
      for (final p in seen) {
        final top = at - height(chart.values[i][p.id]!);
        final round = p == seen.last ? const Radius.circular(4) : Radius.zero;
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            center - width / 2,
            // A gap tells the pieces apart where the colors do not.
            p == seen.last ? top : min(top + 2, at - 1),
            center + width / 2,
            at,
            topLeft: round,
            topRight: round,
          ),
          Paint()..color = Color(p.color),
        );
        at = top;
      }
      final label = _label(chart.labels[i]);
      final x = center - label.width / 2;
      if (x >= free) {
        label.paint(canvas, Offset(x, size.height - label.height));
        free = x + label.width + 6;
      }
    }
  }

  @override
  bool shouldRepaint(_StackPainter old) => true;
}
