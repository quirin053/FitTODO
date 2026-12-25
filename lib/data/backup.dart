import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import 'folder.dart';
import 'providers.dart';
import 'store.dart';
import 'sync.dart';

/// Settings of this device: folder, days between two backups, how many stay,
/// day of the last one and what went wrong.
typedef BackupState = ({
  String? folder,
  int days,
  int keep,
  String? last,
  String? error,
});

const _keys = [
  'backupDir', 'backupDays', 'backupKeep', 'backupLast', 'backupError', //
];

BackupState _state(Map<String, String> local) => (
  folder: local['backupDir'],
  days: int.tryParse(local['backupDays'] ?? '') ?? 1,
  keep: int.tryParse(local['backupKeep'] ?? '') ?? 7,
  last: local['backupLast'],
  error: local['backupError'],
);

final backupProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.locals)..where((l) => l.key.isIn(_keys))).watch().map(
    (rows) => _state({for (final r in rows) r.key: r.value}),
  );
});

/// Writes a backup if the last one is too old and removes the oldest ones this
/// device has written. Works without the app being open.
Future<void> autoBackup(Store store, {DateTime? now}) async {
  final s = _state({for (final k in _keys) k: ?await store.local(k)});
  final path = s.folder, today = dayOf(now ?? DateTime.now());
  if (path == null) return;
  if (s.last case final last? when daysBetween(last, today) < s.days) return;
  try {
    final folder = Folder(path), name = 'fittodo-${store.clock.device}-';
    if (!await folder.exists()) throw const FileSystemException();
    await folder.write(
      '$name$today.jsonl',
      FolderSync.encode((await store.snapshot()).map(jsonEncode)),
    );
    final own = [
      for (final f in await folder.files())
        if (_own(f, name)) f,
    ]..sort((a, b) => b.compareTo(a));
    for (final f in own.skip(s.keep)) {
      await folder.delete(f);
    }
    await store.setLocal('backupLast', today);
    if (s.error != null) await store.setLocal('backupError', null);
  } on FileSystemException {
    if (s.error == null) {
      await store.setLocal('backupError', 'Kein Zugriff auf den Ordner');
    }
  }
}

bool _own(String file, String prefix) =>
    file.startsWith(prefix) &&
    RegExp(r'^\d{4}-\d\d-\d\d\.jsonl$').hasMatch(file.substring(prefix.length));
