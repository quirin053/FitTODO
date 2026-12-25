import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/period.dart';
import '../core/units.dart';
import 'db.dart';
import 'providers.dart';
import 'tracking.dart';

/// Which tracked amounts the list of activities shows.
class AmountOptions {
  const AmountOptions({this.period, this.metrics});

  /// Anything unknown counts as not chosen, it may come from a newer version.
  factory AmountOptions.decode(String? stored) {
    if (stored == null || stored.isEmpty) return const AmountOptions();
    final json = jsonDecode(stored) as Map<String, dynamic>;
    final name = json['period'];
    return AmountOptions(
      period: name == off
          ? off
          : Period.values.where((p) => p.name == name).firstOrNull?.name,
      metrics: (json['metrics'] as List?)?.cast<String>().toSet(),
    );
  }

  static const off = 'off';

  /// Name of a [Period] or [off], null for what applies to all activities.
  final String? period;

  /// Null for all, also those that are added later.
  final Set<String>? metrics;

  String encode() =>
      jsonEncode({'period': ?period, 'metrics': ?metrics?.toList()});

  List<Measure> of(List<Measure> all) {
    final chosen = [
      for (final m in all)
        if (metrics?.contains(m.id) ?? true) m,
    ];
    return chosen.isEmpty ? all : chosen;
  }
}

const _key = 'amounts';

/// Choice for one activity, null for the one that applies to all others.
final amountOptionsProvider = Provider.family<AmountOptions, String?>(
  (ref, id) => AmountOptions.decode(
    ref.watch(settingsProvider).value?[id == null ? _key : '$_key:$id'],
  ),
);

SettingsCompanion amountSetting(String? activityId, AmountOptions o) =>
    SettingsCompanion(
      id: Value(activityId == null ? _key : '$_key:$activityId'),
      value: Value(o.encode()),
    );

/// The span an activity shows, null if it shows none.
final amountPeriodProvider = Provider.family<Period?, String?>((ref, id) {
  final name =
      ref.watch(amountOptionsProvider(id)).period ??
      ref.watch(amountOptionsProvider(null)).period ??
      Period.day.name;
  return name == AmountOptions.off ? null : Period.values.byName(name);
});

typedef Amounts = Map<(String activity, String metric), double>;

/// What was tracked in the present [Period], for all activities at once.
/// Metrics without an entry are missing.
final amountsProvider = StreamProvider.autoDispose.family<Amounts, Period>((
  ref,
  period,
) {
  final db = ref.watch(storeProvider).db;
  final from = period.startOf(ref.watch(todayProvider));
  // Averages and last values need every single one.
  return db
      .customSelect(
        'SELECT e.activity_id activity, v.metric_id metric, m.aggregation how, '
        "CASE m.aggregation WHEN 'max' THEN MAX(v.value) "
        "WHEN 'min' THEN MIN(v.value) ELSE SUM(v.value) END amount "
        'FROM entries e '
        'JOIN entry_values v ON v.entry_id = e.id AND v.deleted = 0 '
        'JOIN metrics m ON m.id = v.metric_id '
        'WHERE e.activity_id IS NOT NULL AND e.deleted = 0 '
        '${period == Period.total ? '' : 'AND e.day >= ?1 AND e.day < ?2 '}'
        'GROUP BY e.activity_id, v.metric_id, '
        "CASE WHEN m.aggregation IN ('avg', 'last') THEN v.id END "
        'ORDER BY MIN(e.started_at), MIN(v.set_index)',
        variables: [
          if (period != Period.total) ...[
            Variable(from),
            Variable(period.shift(from, 1)),
          ],
        ],
        readsFrom: {db.entries, db.entryValues, db.metrics},
      )
      .watch()
      .map((rows) {
        final values = <(String, String), List<double>>{};
        final how = <String, Aggregation>{};
        for (final r in rows) {
          final metric = r.read<String>('metric');
          how[metric] = Aggregation.values.byName(r.read<String>('how'));
          (values[(r.read<String>('activity'), metric)] ??= []).add(
            r.read<double>('amount'),
          );
        }
        return values.map((key, all) => MapEntry(key, how[key.$2]!.of(all)));
      });
});
