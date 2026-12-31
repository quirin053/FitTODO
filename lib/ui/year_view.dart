import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/period.dart';
import '../data/providers.dart';
import '../data/stats.dart';
import '../data/tracking.dart';
import 'activity_page.dart';
import 'history.dart';
import 'measure_picker.dart';

/// How much of its color a day gets, from little to much.
const _steps = [.35, .5, .66, .83, 1.0];

/// The days of a year by month, darker with more. Sums come from the same
/// entries in the same way as those of the [HistorySection].
class YearView extends ConsumerStatefulWidget {
  const YearView({super.key, this.activityId, required this.onDay});

  final String? activityId;

  /// Opens the axis of a day.
  final ValueChanged<String> onDay;

  @override
  ConsumerState<YearView> createState() => _YearViewState();
}

class _YearViewState extends ConsumerState<YearView> {
  late var _side = firstSide(ref, widget.activityId);
  var _ago = 0;
  String? _day;

  /// Below all months, so a tap on a day has to scroll there.
  final _entries = GlobalKey();

  void _move(int by) => setState(() {
    _ago += by;
    _day = null;
  });

  void _choose(String day) {
    setState(() => _day = day == _day ? null : day);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final entries = _entries.currentContext;
      if (entries == null) return;
      Scrollable.ensureVisible(
        entries,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), today = ref.watch(todayProvider);
    final measure = measureOf(ref, _side);
    if (measure == null) return const SizedBox();
    final start = Period.year.shift(Period.year.startOf(today), -_ago);
    final entries =
        ref.watch(
          shownSpanProvider((
            activityId: _side.activityId,
            from: start,
            to: Period.year.shift(start, 1),
          )),
        ) ??
        const <Tracked>[];
    final days = totalsOf(entries, measure, Period.day);
    final months = totalsOf(entries, measure, Period.month);
    final total = totalsOf(entries, measure, Period.year)[start];
    final sorted = days.values.toList()..sort();
    // By rank, a single long day would make all others look alike.
    double strength(double v) {
      var low = 0, high = sorted.length;
      while (low < high) {
        final middle = (low + high) ~/ 2;
        sorted[middle] <= v ? low = middle + 1 : high = middle;
      }
      return _steps[(low * _steps.length / sorted.length).ceil() - 1];
    }

    final chosen = _day;
    final later = _ago == 0 ? null : () => _move(-1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ActionChip(
            avatar: const Icon(Icons.expand_more, size: 18),
            label: Text(sideLabel(ref, _side)),
            onPressed: () async {
              final next = await pickSide(context, ref);
              if (next != null) setState(() => _side = next);
            },
          ),
        ),
        SpanSwitch(
          start.substring(0, 4),
          onEarlier: () => _move(1),
          onLater: later,
        ),
        Text(
          total == null
              ? 'Keine Einträge'
              : '${measure.show(total)} an ${days.length} '
                    '${days.length == 1 ? 'Tag' : 'Tagen'}',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall,
        ),
        SpanSwipe(
          onEarlier: () => _move(1),
          onLater: later,
          child: LayoutBuilder(
            builder: (_, box) {
              final columns = box.maxWidth < 480 ? 3 : 4;
              const space = 14.0;
              final width = (box.maxWidth - (columns - 1) * space) / columns;
              return Wrap(
                spacing: space,
                runSpacing: space,
                children: [
                  for (var m = 0; m < 12; m++)
                    if (Period.month.shift(start, m) case final month)
                      SizedBox(
                        // Rounding must not break the row.
                        width: width - .01,
                        child: _Month(
                          month,
                          sum: switch (months[month]) {
                            final v? => measure.show(v),
                            null => '–',
                          },
                          today: today,
                          chosen: chosen,
                          colorOf: (day) => switch (days[day]) {
                            final v? => theme.colorScheme.primary.withValues(
                              alpha: strength(v),
                            ),
                            null => null,
                          },
                          labelOf: (day) => switch (days[day]) {
                            final v? => measure.show(v),
                            null => 'nichts',
                          },
                          onTap: _choose,
                        ),
                      ),
                ],
              );
            },
          ),
        ),
        if (sorted.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Text(
                measure.show(sorted.first),
                style: theme.textTheme.bodySmall,
              ),
              for (final s in _steps)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: s),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              Text(measure.show(sorted.last), style: theme.textTheme.bodySmall),
            ],
          ),
        if (chosen != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    DateFormat(
                      'EEEE, d. MMMM',
                      'de',
                    ).format(DateTime.parse(chosen)),
                    if (days[chosen] case final v?) measure.show(v),
                  ].join(' · '),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () => widget.onDay(chosen),
                child: const Text('Zeitachse'),
              ),
            ],
          ),
          EntryList(key: _entries, [
            for (final t in entries)
              if (t.entry.day == chosen) t,
          ], const []),
        ],
      ],
    );
  }
}

class _Month extends StatelessWidget {
  const _Month(
    this.start, {
    required this.sum,
    required this.today,
    required this.chosen,
    required this.colorOf,
    required this.labelOf,
    required this.onTap,
  });

  final String start, sum, today;
  final String? chosen;
  final Color? Function(String day) colorOf;
  final String Function(String day) labelOf;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    final first = DateTime.parse(start), next = Period.month.shift(start, 1);
    final before = first.weekday - 1;
    final cells = [
      for (var i = 0; i < before; i++) null,
      for (var d = start; d != next; d = addDays(d, 1)) d,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          DateFormat('MMMM', 'de').format(first),
          style: theme.textTheme.labelLarge,
        ),
        Text(
          sum,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        // Always six weeks, so that the months stand in line.
        for (var week = 0; week < 6; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: switch (cells.elementAtOrNull(week * 7 + i)) {
                      final day? when day.compareTo(today) <= 0 => Semantics(
                        label:
                            '${DateFormat('d. MMMM', 'de').format(DateTime.parse(day))}: '
                            '${labelOf(day)}',
                        button: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onTap(day),
                          child: Container(
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color:
                                  colorOf(day) ??
                                  scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(3),
                              border: day == chosen
                                  ? Border.all(
                                      color: scheme.onSurface,
                                      width: 2,
                                    )
                                  : day == today
                                  ? Border.all(color: scheme.outline)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      _ => null,
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
