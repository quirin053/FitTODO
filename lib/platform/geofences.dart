import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_geofence/native_geofence.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/db.dart';
import '../data/places.dart';
import '../data/providers.dart';
import 'background.dart';
import 'system.dart';

final geofences = Provider(Geofences.new);

@pragma('vm:entry-point')
Future<void> onPlace(GeofenceCallbackParams p) async {
  for (final g in p.geofences) {
    await runCommand('place:${g.id}');
  }
}

/// Lets Android watch the places, so nothing of the app has to run for it.
class Geofences {
  Geofences(this.ref);
  final Ref ref;

  Future<void> run() async {
    if (!isAndroid ||
        !ref.read(rowsProvider).hasValue ||
        !ref.read(placesProvider).hasValue ||
        !ref.read(placeTriggersProvider).hasValue) {
      return;
    }
    final store = ref.read(storeProvider);
    final old = (jsonDecode(await store.local('fences') ?? '{}') as Map)
        .cast<String, String>();
    final watched = ref.read(watchedPlacesProvider);
    if (watched.isEmpty && old.isEmpty) return;
    // Android forgets them without notice, for example when the location was
    // switched off. So they are set up again every day.
    final today = ref.read(todayProvider), tree = ref.read(treeProvider);
    final fences = {for (final w in watched) fenceOf(tree, w.$1): w};
    final wanted = {
      for (final MapEntry(key: id, value: (t, p)) in fences.entries.take(100))
        id:
            '$today ${p.latitude} ${p.longitude} ${p.radius} ${t.event.name} '
            '${t.minutes}',
    };
    if (mapEquals(wanted, old)) return;
    if (watched.isNotEmpty && !await Permission.locationAlways.isGranted) {
      return;
    }
    final manager = NativeGeofenceManager.instance, done = {...old};
    try {
      await manager.initialize();
      final registered = await manager.getRegisteredGeofenceIds();
      for (final id in old.keys) {
        if (wanted.containsKey(id)) continue;
        if (registered.contains(id)) await manager.removeGeofenceById(id);
        done.remove(id);
      }
      for (final MapEntry(key: id, value: (t, p)) in fences.entries) {
        if (wanted[id] == null || wanted[id] == old[id]) continue;
        await manager.createGeofence(
          Geofence(
            id: id,
            location: Location(latitude: p.latitude, longitude: p.longitude),
            radiusMeters: p.radius,
            triggers: {
              switch (t.event) {
                Crossing.enter => GeofenceEvent.enter,
                Crossing.exit => GeofenceEvent.exit,
                Crossing.dwell => GeofenceEvent.dwell,
              },
            },
            iosSettings: const IosGeofenceSettings(),
            androidSettings: AndroidGeofenceSettings(
              // Being there already is no arrival.
              initialTriggers: const {},
              loiteringDelay: Duration(minutes: t.minutes),
            ),
          ),
          onPlace,
        );
        done[id] = wanted[id]!;
      }
    } on NativeGeofenceException catch (e) {
      await store.log('Orte werden nicht überwacht: ${e.message ?? e.code}');
    }
    await store.setLocal('fences', jsonEncode(done));
  }
}
