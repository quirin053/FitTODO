import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/period.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/sharing.dart';
import '../data/task_stats.dart';
import 'history.dart';
import 'space_stats_page.dart';
import 'task_tile.dart';

/// The tasks of one list, with one tag or of one person, null for those
/// without.
typedef _Only = ({_Group group, String? id});

enum _Group { list, tag, person }

/// What was done, missed and put off, and how good the plans were.
class TaskStatsView extends ConsumerStatefulWidget {
  const TaskStatsView({super.key});

  @override
  ConsumerState<TaskStatsView> createState() => _TaskStatsViewState();
}

class _TaskStatsViewState extends ConsumerState<TaskStatsView> {
  static const _count = 12, _shown = 50;

  var _period = Period.week;
  var _figure = TaskFigure.done;
  int _ago = 0;
  _Only? _only;

  /// A shared folder or profile, or empty for everything. Null for what is not
  /// up to others.
  String? _space;

  String _write(TaskStats stats, TaskFigure f, List<Task> tasks) =>
      switch ((f, stats.value(f, tasks))) {
        (_, null) => '–',
        (TaskFigure.onTime, final v?) => '${(v * 100).round()} %',
        (TaskFigure.effort, final v?) => '${_times(v)} ×',
        (_, final v?) => '${v.round()}',
      };

  static String _times(double v) => formatNumber((v * 10).round() / 10);

  /// What stands behind the number.
  String _detail(TaskStats stats, TaskFigure f, List<Task> tasks) {
    switch (f) {
      case TaskFigure.onTime:
        return '${tasks.where(stats.isOnTime).length} von ${tasks.length}';
      case TaskFigure.effort:
        final (:expected, :spent) = stats.effort(tasks);
        return '${durationLabel(spent.round())} statt '
            '${durationLabel(expected.round())}';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), today = ref.watch(todayProvider);
    final stats = ref.watch(taskStatsProvider);
    if (stats == null) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final present = _period.startOf(today), page = _ago ~/ _count;
    final starts = [
      for (var i = _count - 1; i >= 0; i--)
        _period.shift(present, -page * _count - i),
    ];
    final chosen = _period.shift(present, -_ago);
    final spaces = ref.watch(spacesProvider);
    // It may have been left in the meantime.
    final space = _space == '' || spaces.containsKey(_space) ? _space : null;
    List<Task> every(TaskFigure f, String start) => [
      for (final t in stats.of(f, _period, start))
        if (switch (space) {
          null => stats.tree.isMine(t),
          '' => true,
          final id => t.space == id,
        })
          t,
    ];
    List<Task> some(TaskFigure f, String start) {
      final all = every(f, start), only = _only;
      if (only == null) return all;
      final groups = switch (only.group) {
        _Group.list => stats.byList(all),
        _Group.tag => stats.byTag(all),
        _Group.person => stats.byPerson(all),
      };
      return groups[only.id] ?? const [];
    }

    final all = every(_figure, chosen);
    final inside = some(_figure, chosen);
    final isRate = _figure == TaskFigure.onTime || _figure == TaskFigure.effort;
    String write(double v) => switch (_figure) {
      TaskFigure.onTime => '${v.round()} %',
      TaskFigure.effort => '${_times(v)} ×',
      _ => formatNumber(v),
    };
    void earlier() => setState(() => _ago = (page + 1) * _count);
    void later() => setState(() => _ago = page * _count - 1);

    Widget parts(
      String title,
      Map<String?, List<Task>> groups,
      String? Function(String?) name, {
      required _Group group,
      Color? Function(String?)? color,
    }) {
      final rows = [
        for (final MapEntry(key: id, value: tasks) in groups.entries)
          if (stats.value(_figure, tasks) case final v?)
            (id: id, tasks: tasks, value: v),
      ]..sort((a, b) => b.value.compareTo(a.value));
      if (rows.isEmpty || rows.length == 1 && rows.single.id == null) {
        return const SizedBox.shrink();
      }
      final most = _figure == TaskFigure.onTime
          ? 1.0
          : rows.map((r) => r.value).reduce(max);
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(title, style: theme.textTheme.titleSmall),
              ),
              for (final r in rows)
                ShareRow(
                  name(r.id) ?? '',
                  [
                    _detail(stats, _figure, r.tasks),
                    _write(stats, _figure, r.tasks),
                  ].where((s) => s.isNotEmpty).join(' · '),
                  most == 0 ? 0 : r.value / most,
                  color: color?.call(r.id) ?? theme.colorScheme.primary,
                  selected: _only == (group: group, id: r.id),
                  onTap: () => setState(() {
                    final next = (group: group, id: r.id);
                    _only = _only == next ? null : next;
                  }),
                ),
            ],
          ),
        ),
      );
    }

    final lists = {for (final l in stats.tree.lists) l.id: l.name};
    final people = stats.tree.people;
    String nameOf(_Only o) => switch (o.group) {
      _Group.tag => stats.tree.tags[o.id]?.name ?? 'Ohne Tags',
      _Group.list => lists[o.id] ?? 'Ohne Liste',
      _Group.person => people[o.id]?.name ?? 'Ohne Person',
    };
    final unique = {for (final t in inside) t.id: t}.values.toList()
      ..sort((a, b) => (b.closedAt ?? 0).compareTo(a.closedAt ?? 0));
    final times = <String, int>{};
    for (final t in inside) {
      times[t.id] = (times[t.id] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (spaces.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final (id, name) in [
                  (null, 'Meine'),
                  ('', 'Alle'),
                  for (final s in spaces.values) (s.id, s.name),
                ])
                  ChoiceChip(
                    label: Text(name),
                    selected: space == id,
                    onSelected: (_) => setState(() {
                      _space = id;
                      _only = null;
                    }),
                  ),
              ],
            ),
          ),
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
        SpanSwitch(
          _period.title(chosen, today),
          onEarlier: () => setState(() => _ago++),
          onLater: _ago == 0 ? null : () => setState(() => _ago--),
        ),
        LayoutBuilder(
          builder: (_, box) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in TaskFigure.values)
                SizedBox(
                  width: (box.maxWidth - 16) / 3 - .01,
                  child: _Tile(
                    f.label,
                    _write(stats, f, some(f, chosen)),
                    selected: f == _figure,
                    onTap: () => setState(() => _figure = f),
                  ),
                ),
            ],
          ),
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
                        '${_figure.label} ${_period.per}',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (_only case final only?)
                      InputChip(
                        label: Text(nameOf(only)),
                        deleteButtonTooltipMessage: 'Alle zeigen',
                        onDeleted: () => setState(() => _only = null),
                      ),
                  ],
                ),
                SpanSwipe(
                  onEarlier: earlier,
                  onLater: page == 0 ? null : later,
                  child: HistoryChart(
                    values: [
                      for (final s in starts)
                        switch (stats.value(_figure, some(_figure, s))) {
                          final v? when _figure == TaskFigure.onTime => v * 100,
                          final v => v,
                        },
                    ],
                    labels: [for (final s in starts) shortSpan(_period, s)],
                    hints: [
                      for (final s in starts)
                        '${_period.title(s, today)}: '
                            '${_write(stats, _figure, some(_figure, s))}',
                    ],
                    chosen: starts.indexOf(chosen),
                    line: isRate,
                    format: write,
                    goals: [
                      if (_figure == TaskFigure.effort) (1, 'Wie geschätzt'),
                    ],
                    onChosen: (i) =>
                        setState(() => _ago = page * _count + _count - 1 - i),
                  ),
                ),
                Text(_hint(_figure), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        parts(
          'Nach Listen',
          stats.byList(all),
          (id) => lists[id] ?? 'Ohne Liste',
          group: _Group.list,
        ),
        parts(
          'Nach Tags',
          stats.byTag(all),
          (id) => stats.tree.tags[id]?.name ?? 'Ohne Tags',
          group: _Group.tag,
        ),
        if (space != null)
          parts(
            'Nach Personen',
            stats.byPerson(all),
            (id) => people[id]?.name ?? 'Ohne Person',
            group: _Group.person,
            color: (id) => switch (people[id]) {
              final p? => Color(p.color),
              _ => null,
            },
          ),
        if (space != null && space != '')
          Card(
            child: ListTile(
              leading: const Icon(Icons.group_outlined),
              title: const Text('Statistik je Person'),
              subtitle: const Text('Wer was übernimmt, mit Verlauf'),
              onTap: () => openSpaceStats(context, space),
            ),
          ),
        if (unique.isNotEmpty)
          Card(
            child: Column(
              children: [
                for (final t in unique.take(_shown))
                  ListTile(
                    dense: true,
                    title: Text(t.title),
                    subtitle: Text(_about(stats, t, times[t.id]!)),
                    onTap: () => openTask(context, t.id),
                  ),
                if (unique.length > _shown)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('und ${unique.length - _shown} weitere'),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  String _about(TaskStats stats, Task t, int times) => switch (_figure) {
    TaskFigure.moved =>
      times == 1 ? 'Einmal verschoben' : '$times × verschoben',
    TaskFigure.onTime => () {
      final late = daysBetween(
        t.due!,
        todayAt(
          DateTime.fromMillisecondsSinceEpoch(t.closedAt!),
          stats.startHour,
        ),
      );
      return stats.isOnTime(t)
          ? 'Pünktlich'
          : late < 1
          ? 'Am selben Tag zu spät'
          : '$late ${late == 1 ? 'Tag' : 'Tage'} zu spät';
    }(),
    TaskFigure.effort => effortLabel(stats.tree.spent[t.id] ?? 0, t.estimate),
    TaskFigure.missed when (t.due ?? t.occurrence) != null => whenLabel(
      dayPart(t.due ?? t.occurrence!),
      stats.tree.today,
    ),
    _ => DateFormat(
      'E, d.M.yyyy HH:mm',
      'de',
    ).format(DateTime.fromMillisecondsSinceEpoch(t.closedAt!)),
  };

  static String _hint(TaskFigure f) => switch (f) {
    TaskFigure.done => 'Jeder Subtask zählt einzeln.',
    TaskFigure.missed =>
      'Wiederholte Tasks, die ersetzt wurden, bevor sie '
          'erledigt waren.',
    TaskFigure.dropped => 'Mit „Wird nicht erledigt“ geschlossen.',
    TaskFigure.moved =>
      'Geplanter Tag oder Frist nach hinten verlegt, soweit dieses Gerät es '
          'im Verlauf der Tasks kennt.',
    TaskFigure.onTime => 'Erledigte Tasks mit einer Frist.',
    TaskFigure.effort =>
      'Erfasste Zeit im Vergleich zur geschätzten, bei erledigten Tasks mit '
          'beidem.',
  };
}

class _Tile extends StatelessWidget {
  const _Tile(
    this.label,
    this.value, {
    required this.selected,
    required this.onTap,
  });

  final String label, value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    return Semantics(
      selected: selected,
      child: Card(
        color: selected ? scheme.secondaryContainer : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.titleLarge),
                Text(label, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
