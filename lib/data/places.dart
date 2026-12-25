import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import 'db.dart';
import 'providers.dart';

final placesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.places)
        ..where((p) => p.deleted.not())
        ..orderBy([(p) => OrderingTerm(expression: p.name)]))
      .watch();
});

final placeTriggersProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.placeTriggers)..where((t) => t.deleted.not())).watch();
});

/// Where a template starts or a task reminds.
typedef Watched = (PlaceTrigger, Place);

final _placedProvider = Provider((ref) {
  final places = {
    for (final p in ref.watch(placesProvider).value ?? <Place>[]) p.id: p,
  };
  return <Watched>[
    for (final t in ref.watch(placeTriggersProvider).value ?? <PlaceTrigger>[])
      if (places[t.placeId] case final place?) (t, place),
  ];
});

/// The places of a template or task.
final placesOfProvider = Provider.family<List<Watched>, String>(
  (ref, id) => [
    for (final w in ref.watch(_placedProvider))
      if (w.$1.templateId == id) w,
  ],
);

/// What should be watched: places of templates, and of tasks that are open and
/// have begun.
final watchedPlacesProvider = Provider((ref) {
  final tree = ref.watch(treeProvider);
  bool counts(Task t) =>
      t.isTemplate ||
      t.status == Status.open &&
          (t.start == null || dayPart(t.start!).compareTo(tree.today) <= 0);
  return [
    for (final w in ref.watch(_placedProvider))
      if (tree.byId[w.$1.templateId] case final t? when counts(t)) w,
  ];
});

extension PlaceTriggerLabel on PlaceTrigger {
  /// "Zuhause betreten", "10 min bei Zuhause".
  String describe(Place place) => switch (event) {
    Crossing.enter => '${place.name} betreten',
    Crossing.exit => '${place.name} verlassen',
    Crossing.dwell => '$minutes min bei ${place.name}',
  };
}
