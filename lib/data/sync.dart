import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:drift/drift.dart';

import 'db.dart';
import 'folder.dart';
import 'store.dart';

/// Exchanges changes through a folder that Syncthing keeps equal on all
/// devices. Every device writes only into its own subfolder and never changes
/// a file after writing it.
class FolderSync {
  FolderSync(this.store, String path, {this.maxFiles = 200})
    : folder = Folder(path);

  final Store store;
  final Folder folder;

  /// Number of own files after which they are replaced by one snapshot.
  final int maxFiles;

  static final _name = RegExp(r'^[0-9a-z]{20}\.jsonl$');

  /// Returns how many files of other devices were new.
  Future<int> run() async {
    // Creating a missing folder would hide that it was moved.
    if (!await folder.exists()) throw const FileSystemException();
    await push();
    return pull();
  }

  Future<void> push() async {
    final db = store.db, own = store.clock.device;
    final files = await _files(own);
    final pending = await db.select(db.outbox).get();
    if (files.isNotEmpty && pending.isEmpty) return;

    // First contact with this folder, or too many files: write everything.
    final full = files.isEmpty || files.length >= maxFiles;
    final lines = full
        ? (await store.snapshot()).map(jsonEncode).toList()
        : [for (final o in pending) o.line];
    if (lines.isEmpty) return;
    await folder.write('$own/${store.clock.next()}.jsonl', encode(lines));
    if (pending.isNotEmpty) {
      await (db.delete(
        db.outbox,
      )..where((o) => o.seq.isSmallerOrEqualValue(pending.last.seq))).go();
    }
    if (full) {
      for (final f in files) {
        await folder.delete('$own/$f');
      }
    }
  }

  Future<int> pull() async {
    var count = 0;
    NewerVersionException? newer;
    for (final device in await folder.folders()) {
      if (device == store.clock.device) continue;
      try {
        count += await _pullFrom(device);
      } on NewerVersionException catch (e) {
        newer = e; // the other devices still count
      }
    }
    if (newer != null) throw newer;
    return count;
  }

  Future<int> _pullFrom(String device) async {
    var count = 0;
    final db = store.db;
    final known = {
      for (final i in await (db.select(
        db.imported,
      )..where((i) => i.device.equals(device))).get())
        i.file,
    };
    for (final name in await _files(device)) {
      if (known.contains(name)) continue;
      final lines = await _read('$device/$name');
      if (lines == null) continue; // incomplete, try again later
      await db.transaction(() async {
        await store.apply(lines);
        await db
            .into(db.imported)
            .insert(ImportedCompanion.insert(device: device, file: name));
      });
      count++;
    }
    return count;
  }

  Future<List<String>> _files(String device) async => [
    for (final f in await folder.files(device))
      if (_name.hasMatch(f)) f,
  ]..sort();

  /// Null if the file is incomplete or damaged.
  Future<List<Json>?> _read(String name) async {
    try {
      return decode(await folder.read(name));
    } on FileSystemException {
      return null;
    }
  }

  static String encode(Iterable<String> lines) =>
      [...lines, '{"n":${lines.length}}', ''].join('\n');

  static List<Json>? decode(String text) {
    try {
      final lines = [
        for (final l in const LineSplitter().convert(text))
          jsonDecode(l) as Json,
      ];
      if (lines.isEmpty || lines.last['n'] != lines.length - 1) return null;
      return lines..removeLast();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
