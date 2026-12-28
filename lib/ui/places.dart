import 'package:drift/drift.dart' show Value;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' hide ActivityType;
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/db.dart';
import '../data/places.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../platform/notifications.dart';
import '../platform/system.dart';
import 'common.dart';
import 'codes.dart';
import 'nfc.dart';

/// All places. Tap to change, swipe to delete.
class PlacesPage extends ConsumerWidget {
  const PlacesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(placesProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Orte')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Neuer Ort',
        onPressed: () => editPlace(context),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: places.isEmpty
              ? const EmptyHint(
                  Icons.place_outlined,
                  'Orte erinnern dich an Tasks oder lösen Vorlagen aus, wenn '
                  'du ankommst oder gehst.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                  children: [
                    for (final p in places)
                      Dismissible(
                        key: ValueKey(p.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete_outline),
                        ),
                        confirmDismiss: (_) async {
                          final change = await ref.read(storeProvider).write([
                            PlacesCompanion(
                              id: Value(p.id),
                              deleted: const Value(true),
                            ),
                          ]);
                          if (context.mounted) {
                            showUndo(context, 'Ort gelöscht', change);
                          }
                          return false;
                        },
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.place_outlined),
                            title: Text(p.name),
                            subtitle: Text('Umkreis ${p.radius.round()} m'),
                            onTap: () => editPlace(context, p),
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

/// Returns the id of the saved place.
Future<String?> editPlace(BuildContext context, [Place? place]) =>
    Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => _PlacePage(place)),
    );

class _PlacePage extends ConsumerStatefulWidget {
  const _PlacePage(this.place);

  final Place? place;

  @override
  ConsumerState<_PlacePage> createState() => _PlacePageState();
}

/// The map moves below a fixed pin.
class _PlacePageState extends ConsumerState<_PlacePage> {
  late final _name = TextEditingController(text: widget.place?.name);
  late var _radius = widget.place?.radius ?? 150.0;
  late var _point = switch (widget.place) {
    final p? => LatLng(p.latitude, p.longitude),
    null => const LatLng(51.16, 10.45),
  };
  final _map = MapController();

  @override
  void initState() {
    super.initState();
    if (widget.place == null && isAndroid) _here(ask: false);
  }

  @override
  void dispose() {
    _name.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _here({bool ask = true}) async {
    const permission = Permission.locationWhenInUse;
    if (!await permission.isGranted &&
        (!ask || !await permission.request().isGranted)) {
      return;
    }
    Position? at;
    try {
      at = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      at = await Geolocator.getLastKnownPosition();
    }
    if (!mounted) return;
    if (at == null) {
      if (ask) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Der Standort ist nicht bekannt')),
        );
      }
      return;
    }
    _map.move(LatLng(at.latitude, at.longitude), 16);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Der Ort braucht einen Namen')),
      );
      return;
    }
    final id = widget.place?.id ?? newId();
    await ref.read(storeProvider).write([
      PlacesCompanion(
        id: Value(id),
        name: Value(_name.text.trim()),
        latitude: Value(_point.latitude),
        longitude: Value(_point.longitude),
        radius: Value(_radius),
      ),
    ]);
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.place == null ? 'Neuer Ort' : 'Ort ändern'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: _point,
                    initialZoom: widget.place == null ? 5 : 16,
                    maxZoom: 19,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    onPositionChanged: (camera, _) =>
                        setState(() => _point = camera.center),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'private-todo-app',
                    ),
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: _point,
                          radius: _radius,
                          useRadiusInMeter: true,
                          color: color.withValues(alpha: .15),
                          borderColor: color,
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),
                    SimpleAttributionLayer(
                      builder: (_) => const Text('© OpenStreetMap'),
                    ),
                  ],
                ),
                IgnorePointer(
                  child: Padding(
                    // The tip of the pin marks the point.
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Icon(Icons.place, size: 40, color: color),
                  ),
                ),
                if (isAndroid)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: FloatingActionButton.small(
                      heroTag: null,
                      tooltip: 'Hier',
                      onPressed: _here,
                      child: const Icon(Icons.my_location),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text('Umkreis ${_radius.round()} m'),
                      ),
                      Expanded(
                        // Android notices smaller circles too late or never.
                        child: Slider(
                          min: 100,
                          max: 1000,
                          divisions: 18,
                          value: _radius.clamp(100, 1000),
                          onChanged: (v) => setState(() => _radius = v),
                        ),
                      ),
                    ],
                  ),
                  FilledButton(
                    onPressed: _save,
                    child: const Text('Speichern'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Places, tags and codes that start a template, part of its card.
class TemplateTriggers extends ConsumerWidget {
  const TemplateTriggers(this.template, {super.key});

  final Task template;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = ref.watch(placesOfProvider(template.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (t, place) in own.where((w) => !w.$1.passOn))
          Dismissible(
            key: ValueKey(t.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline),
            ),
            confirmDismiss: (_) async {
              await removePlaceOf(context, ref, t);
              return false;
            },
            child: ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(t.describe(place)),
              onTap: () =>
                  editPlaceOf(context, ref, template, old: t, starts: true),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Wrap(
            spacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.add_location_alt_outlined, size: 18),
                label: const Text('Ort als Auslöser'),
                onPressed: () =>
                    editPlaceOf(context, ref, template, starts: true),
              ),
              if (isAndroid)
                ActionChip(
                  avatar: const Icon(Icons.nfc, size: 18),
                  label: const Text('NFC-Tag'),
                  onPressed: () => writeTag(
                    context,
                    '$appScheme://start/${template.id}',
                    'legt er „${template.name}“ an',
                  ),
                ),
              if (isAndroid)
                ActionChip(
                  avatar: const Icon(Icons.qr_code_2, size: 18),
                  label: const Text('QR- oder Barcode'),
                  onPressed: () => showCodes(
                    context,
                    'start/${template.id}',
                    'legst du „${template.name}“ an',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Where [task] reminds, for a template where its tasks will. With [starts] the
/// template creates one there instead.
Future<void> editPlaceOf(
  BuildContext context,
  WidgetRef ref,
  Task task, {
  PlaceTrigger? old,
  bool starts = false,
}) async {
  var place = old?.placeId ?? ref.read(placesProvider).value?.firstOrNull?.id;
  if (place == null) {
    place = await editPlace(context);
    if (place == null || !context.mounted) return;
  }
  var event = old?.event ?? Crossing.enter, minutes = old?.minutes ?? 10;
  final saved = await showSheet<bool>(
    context,
    title: starts ? 'Ort als Auslöser' : 'Am Ort erinnern',
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Consumer(
            builder: (context, ref, _) => Wrap(
              spacing: 8,
              children: [
                for (final p in ref.watch(placesProvider).value ?? <Place>[])
                  ChoiceChip(
                    label: Text(p.name),
                    selected: p.id == place,
                    onSelected: (_) => setState(() => place = p.id),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Neuer Ort'),
                  onPressed: () async {
                    final id = await editPlace(context);
                    if (id != null && context.mounted) {
                      setState(() => place = id);
                    }
                  },
                ),
              ],
            ),
          ),
          SegmentedButton<Crossing>(
            showSelectedIcon: false,
            segments: [
              for (final c in Crossing.values)
                ButtonSegment(value: c, label: Text(c.label)),
            ],
            selected: {event},
            onSelectionChanged: (s) => setState(() => event = s.single),
          ),
          if (event == Crossing.dwell)
            Wrap(
              spacing: 8,
              children: [
                for (final m in const [5, 10, 15, 30, 60])
                  ChoiceChip(
                    label: Text('$m min'),
                    selected: m == minutes,
                    onSelected: (_) => setState(() => minutes = m),
                  ),
              ],
            ),
          FilledButton(
            onPressed: () => Navigator.pop(sheet, true),
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
  if (saved != true) return;
  await ref.read(storeProvider).write([
    PlaceTriggersCompanion(
      id: Value(old?.id ?? newId()),
      templateId: Value(task.id),
      placeId: Value(place!),
      event: Value(event),
      minutes: Value(minutes),
      passOn: Value(task.isTemplate && !starts),
    ),
  ]);
  if (!starts) await ref.read(notificationsProvider)?.askPermission();
  if (context.mounted) await askForLocation(context);
}

Future<void> removePlaceOf(
  BuildContext context,
  WidgetRef ref,
  PlaceTrigger t,
) async {
  final change = await ref.read(storeProvider).write([
    PlaceTriggersCompanion(id: Value(t.id), deleted: const Value(true)),
  ]);
  if (context.mounted) showUndo(context, 'Ort entfernt', change);
}

/// Android asks twice: first for the location, then for having it always.
Future<void> askForLocation(BuildContext context) async {
  if (!isAndroid || await Permission.locationAlways.isGranted) return;
  if (!await Permission.locationWhenInUse.request().isGranted ||
      !context.mounted) {
    return;
  }
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Standort immer erlauben'),
      content: const Text(
        'Android meldet einen Ort nur bei geschlossener App, wenn der '
        'Standort „Immer“ erlaubt ist. FitTODO speichert nur die Orte, die du '
        'anlegst, nicht wo du bist.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Später'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Erlauben'),
        ),
      ],
    ),
  );
  if (go == true) await Permission.locationAlways.request();
}
