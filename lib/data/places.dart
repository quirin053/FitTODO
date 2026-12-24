import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// What should be watched: triggers of templates that exist, with their place.
final watchedPlacesProvider = Provider((ref) {
  final places = {
    for (final p in ref.watch(placesProvider).value ?? <Place>[]) p.id: p,
  };
  final tree = ref.watch(treeProvider);
  return [
    for (final t in ref.watch(placeTriggersProvider).value ?? <PlaceTrigger>[])
      if (tree.byId[t.templateId]?.isTemplate ?? false)
        if (places[t.placeId] case final place?) (t, place),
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
