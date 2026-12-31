import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/units.dart';
import '../data/stats.dart';
import '../data/tracking.dart';
import 'common.dart';
import 'icons.dart';

/// Finds what [side] stands for, null if it is gone.
Measure? measureOf(WidgetRef ref, Side? side) => side == null
    ? null
    : ref
          .watch(shownMeasuresProvider)[side.activityId]
          ?.where((m) => m.id == side.metric)
          .firstOrNull;

/// "Laufen · Distanz".
String sideLabel(WidgetRef ref, Side side) => [
  if (side.activityId case final id?)
    ref
            .watch(activitiesProvider)
            .value
            ?.where((a) => a.id == id)
            .firstOrNull
            ?.name ??
        'Activity'
  else
    'Alle Activities',
  ?measureOf(ref, side)?.name,
].join(' · ');

/// The first value of an activity, or the time of all of them.
Side firstSide(WidgetRef ref, String? activityId) => (
  activityId: activityId,
  metric:
      (ref.read(shownMeasuresProvider)[activityId] ?? const <Measure>[])
          .where(_isOrdered)
          .firstOrNull
          ?.id ??
      'time',
);

/// The number of a choice means nothing.
bool _isOrdered(Measure m) => m.metric.kind != MetricKind.choice;

/// Asks for a value of an activity. One tap chooses both.
Future<Side?> pickSide(BuildContext context, WidgetRef ref) {
  final all = ref.read(shownMeasuresProvider);
  Widget row(String? id, String name, Widget icon) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      spacing: 12,
      children: [
        icon,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in all[id] ?? const <Measure>[])
                    if (_isOrdered(m))
                      ActionChip(
                        label: Text(m.name),
                        onPressed: () => Navigator.pop(context, (
                          activityId: id,
                          metric: m.id,
                        )),
                      ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
  return showSheet<Side>(
    context,
    title: 'Wert wählen',
    builder: (_) => Column(
      children: [
        row(
          null,
          'Alle Activities',
          const CircleAvatar(radius: 20, child: Icon(Icons.schedule)),
        ),
        for (final a in ref.read(ownActivitiesProvider))
          if (all[a.id]?.any(_isOrdered) ?? false)
            row(a.id, a.name, IconBadge(a.icon, a.color)),
      ],
    ),
  );
}
