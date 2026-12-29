import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/period.dart';
import '../core/units.dart';
import '../data/amounts.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/tracking.dart';
import 'common.dart';

String _present(Period p) => switch (p) {
  Period.day => 'Heute',
  Period.week => 'Diese Woche',
  Period.month => 'Dieser Monat',
  Period.year => 'Dieses Jahr',
  Period.total => 'Insgesamt',
};

/// Name of what is stored as period.
String _label(String period) => period == AmountOptions.off
    ? 'Nur Namen'
    : _present(Period.values.byName(period));

final _choices = [for (final p in Period.values) p.name, AmountOptions.off];

/// "Heute  8432 Schritte  Distanz 5,2 km", or only the names of the metrics.
class AmountLine extends ConsumerWidget {
  const AmountLine(this.activity, this.measures, {super.key});

  final Activity activity;
  final List<Measure> measures;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = activity.archived
        ? null
        : ref.watch(amountPeriodProvider(activity.id));
    if (period == null || measures.isEmpty) {
      return Text(measures.map((m) => m.name).join(' · '));
    }
    final theme = Theme.of(context);
    final amounts = ref.watch(amountsProvider(period)).value;
    final shown = ref.watch(amountOptionsProvider(activity.id)).of(measures);
    String text(Measure m) => switch (amounts?[(activity.id, m.id)]) {
      final v? => m.show(v),
      // Only a sum is known without entries, no answer does not mean "Nein".
      null
          when amounts != null &&
              m.answers == null &&
              m.metric.aggregation == Aggregation.sum =>
        m.show(0),
      null => '–',
    };
    return Wrap(
      spacing: 12,
      children: [
        Text(
          period == Period.week
              ? '${_present(period)} · KW ${weekOf(ref.watch(todayProvider))}'
              : _present(period),
          style: TextStyle(color: theme.colorScheme.primary),
        ),
        for (final m in shown)
          Text.rich(
            TextSpan(
              children: [
                // "8432 Schritte" says it all.
                if (m.unit != m.name || text(m) == '–')
                  TextSpan(text: '${m.name} '),
                TextSpan(
                  text: text(m),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Chooses the span for all activities without a choice of their own.
class AmountButton extends ConsumerWidget {
  const AmountButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(amountPeriodProvider(null));
    return PopupMenuButton<String>(
      tooltip: 'Zeitraum der Werte',
      icon: const Icon(Icons.date_range),
      onSelected: (p) => ref.read(storeProvider).write([
        amountSetting(null, AmountOptions(period: p)),
      ]),
      itemBuilder: (_) => [
        for (final p in _choices)
          CheckedPopupMenuItem(
            value: p,
            checked: p == (period?.name ?? AmountOptions.off),
            child: Text(_label(p)),
          ),
      ],
    );
  }
}

/// Lets one activity differ in its span and hide metrics.
Future<void> editAmounts(
  BuildContext context,
  Activity activity,
) => showSheet<void>(
  context,
  title: 'Werte in der Liste',
  builder: (_) => Consumer(
    builder: (context, ref, _) {
      final measures =
          ref.watch(measuresProvider)[activity.id] ?? const <Measure>[];
      final options = ref.watch(amountOptionsProvider(activity.id));
      final common = ref.watch(amountPeriodProvider(null));
      final shown = {for (final m in options.of(measures)) m.id};
      void save(String? period, Set<String>? metrics) =>
          ref.read(storeProvider).write([
            amountSetting(
              activity.id,
              AmountOptions(period: period, metrics: metrics),
            ),
          ]);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final p in [null, ..._choices])
                ChoiceChip(
                  label: Text(
                    p == null
                        ? 'Wie alle (${_label(common?.name ?? AmountOptions.off)})'
                        : _label(p),
                  ),
                  selected: p == options.period,
                  onSelected: (_) => save(p, options.metrics),
                ),
            ],
          ),
          if (measures.length > 1)
            Wrap(
              spacing: 8,
              children: [
                for (final m in measures)
                  FilterChip(
                    label: Text(m.name),
                    selected: shown.contains(m.id),
                    onSelected: (on) {
                      final chosen = on
                          ? {...shown, m.id}
                          : shown.difference({m.id});
                      // One has to stay, "Nur Namen" hides them all.
                      if (chosen.isEmpty) return;
                      save(
                        options.period,
                        chosen.length == measures.length ? null : chosen,
                      );
                    },
                  ),
              ],
            ),
        ],
      );
    },
  ),
);
