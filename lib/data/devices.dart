import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db.dart';
import 'folder.dart';
import 'providers.dart';
import 'store.dart';

// What the devices know of each other. Every one keeps a small file about
// itself in its own subfolder. Without it only the name of its latest file
// tells when it was there, versions before 19 have none.

/// Another device in the sync folder.
typedef Device = ({
  String id,

  /// When it was last known to be alive (UTC milliseconds).
  int seen,

  /// Schema of its database, null for one from before 19.
  int? schema,

  /// Its files that could not be read here yet, and ours that it has not read.
  int waiting,
  int behind,

  /// Since when its version differs from the one here.
  int? odd,
});

/// The file of a device about itself.
class DeviceStatus {
  DeviceStatus({
    required this.at,
    required this.schema,
    required this.files,
    this.person,
  });

  final int at, schema;

  /// Whose device it is, in a space only.
  final String? person;

  /// Latest file it has read of every other device.
  final Map<String, String> files;

  static String _path(String device) => '$device/status.json';

  static Future<DeviceStatus?> read(Folder folder, String device) async {
    try {
      final json = jsonDecode(await folder.read(_path(device))) as Json;
      return DeviceStatus(
        at: json['at']! as int,
        schema: json['schema']! as int,
        files: (json['files']! as Map).cast(),
        person: json['person'] as String?,
      );
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  String _encode([int? at]) => jsonEncode({
    'at': at,
    'schema': schema,
    'files': files,
    if (person != null) 'person': person,
  });

  /// Only if something is new or an hour has passed, Syncthing sends each
  /// version to all devices.
  Future<void> write(Folder folder, String device) async {
    final old = await read(folder, device);
    if (old != null &&
        old._encode() == _encode() &&
        (at - old.at).abs() < 3600000) {
      return;
    }
    await folder.write(_path(device), _encode(at));
  }
}

const _key = 'devices';

List<Device> _decode(String? text) => [
  for (final d in (jsonDecode(text ?? '[]') as List).cast<Json>())
    (
      id: d['id']! as String,
      seen: d['seen']! as int,
      schema: d['schema'] as int?,
      waiting: d['waiting']! as int,
      behind: d['behind']! as int,
      odd: d['odd'] as int?,
    ),
];

/// Keeps what the last look into the folder has found.
Future<void> rememberDevices(
  Store store,
  List<Device> devices, {
  required int now,
  String key = _key,
}) async {
  final before = await store.local(key);
  final odd = {for (final d in _decode(before)) d.id: d.odd};
  final text = jsonEncode([
    for (final d in devices)
      {
        'id': d.id,
        'seen': d.seen,
        'schema': d.schema,
        'waiting': d.waiting,
        'behind': d.behind,
        if (d.schema != store.db.schemaVersion) 'odd': odd[d.id] ?? now,
      },
  ]);
  if (text != before) await store.setLocal(key, text);
}

final devicesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.isIn([_key, 'syncDir'])))
      .watch()
      .map((rows) {
        final local = {for (final r in rows) r.key: r.value};
        // Without a folder nobody is missing.
        return local['syncDir'] == null ? null : local[_key];
      })
      // Notes are written to the same table after every change of this.
      .distinct()
      .map((text) => _decode(text)..sort((a, b) => b.seen.compareTo(a.seen)));
});

/// Days of silence after which a device is reported, 0 for never.
final silentDaysProvider = Provider(
  (ref) =>
      int.tryParse(ref.watch(settingsProvider).value?['silentDays'] ?? '') ?? 3,
);

/// Whether nobody wants to hear of this device any more, such as an old phone.
final mutedProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(settingsProvider).value?['muted:$id'] == '1',
);

SettingsCompanion mute(String device, {required bool on}) =>
    SettingsCompanion(id: Value('muted:$device'), value: Value(on ? '1' : '0'));

/// Something is wrong with a device since [at].
typedef Trouble = ({Device device, String title, String hint, int at});

/// Null if all is well with [d].
Trouble? troubleOf(
  Device d,
  String name, {
  required int now,
  required int schema,
  required int silentDays,
}) {
  final days = (now - d.seen) ~/ 86400000;
  if (silentDays > 0 && days >= silentDays) {
    return (
      device: d,
      title: 'Seit $days ${days == 1 ? 'Tag' : 'Tagen'} nichts von „$name“',
      hint: 'Läuft Syncthing auf beiden Geräten?',
      at: d.seen + silentDays * 86400000,
    );
  }
  final other = d.schema;
  if (other == schema) return null;
  return (
    device: d,
    title: other != null && other > schema
        ? 'Dieses Gerät hat eine ältere Version als „$name“'
        : '„$name“ hat eine ältere Version',
    hint: 'Aktualisiere sie, sonst fehlen dort neuere Daten.',
    at: d.odd ?? now,
  );
}

/// What the app says by itself about the other devices.
final troublesProvider = Provider((ref) {
  ref.watch(todayProvider); // days pass without any change
  final schema = ref.watch(storeProvider).db.schemaVersion;
  final now = DateTime.now().millisecondsSinceEpoch;
  return [
    for (final d in ref.watch(devicesProvider).value ?? <Device>[])
      if (!ref.watch(mutedProvider(d.id)))
        ?troubleOf(
          d,
          ref.watch(deviceNameProvider(d.id)),
          now: now,
          schema: schema,
          silentDays: ref.watch(silentDaysProvider),
        ),
  ];
});
