import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import 'db.dart';
import 'providers.dart';
import 'task_actions.dart';
import 'tree.dart';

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
/// have begun. What a template only passes on does nothing there.
final watchedPlacesProvider = Provider((ref) {
  final tree = ref.watch(treeProvider);
  bool counts(Task t, PlaceTrigger trigger) => t.isTemplate
      ? !trigger.passOn
      : t.status == Status.open &&
            (t.start == null || dayPart(t.start!).compareTo(tree.today) <= 0);
  return [
    for (final w in ref.watch(_placedProvider))
      if (tree.byId[w.$1.templateId] case final t? when counts(t, w.$1)) w,
  ];
});

/// What Android watches for [t]. Tasks that remind in the same way at the same
/// place share one, only 100 are possible.
String fenceOf(Tree tree, PlaceTrigger t) =>
    tree.byId[t.templateId]?.isTemplate ?? true
    ? t.id
    : [
        t.placeId,
        t.event.name,
        if (t.event == Crossing.dwell) t.minutes,
      ].join('/');

/// Copies of the places in [root] and below for the tasks [idOf]. They remind
/// there, or are passed on again if those are templates themselves.
Future<List<PlaceTriggersCompanion>> copyPlaces(
  Db db,
  Tree tree,
  Task root, {
  required String Function(Task) idOf,
  bool toTemplate = false,
}) async {
  final parts = {for (final t in tree.subtreeOf(root)) t.id: t};
  final rows =
      await (db.select(db.placeTriggers)..where(
            (t) =>
                t.templateId.isIn(parts.keys) &
                t.deleted.not() &
                (root.isTemplate ? t.passOn : const Constant(true)),
          ))
          .get();
  return [
    for (final t in rows)
      PlaceTriggersCompanion(
        id: Value(TaskActions.copyId(idOf(parts[t.templateId]!), t.id)),
        templateId: Value(idOf(parts[t.templateId]!)),
        placeId: Value(t.placeId),
        event: Value(t.event),
        minutes: Value(t.minutes),
        passOn: Value(toTemplate),
      ),
  ];
}

extension PlaceTriggerLabel on PlaceTrigger {
  /// "Zuhause betreten", "10 min bei Zuhause".
  String describe(Place place) => switch (event) {
    Crossing.enter => '${place.name} betreten',
    Crossing.exit => '${place.name} verlassen',
    Crossing.dwell => '$minutes min bei ${place.name}',
  };
}
