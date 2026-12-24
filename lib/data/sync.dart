import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import 'db.dart';
import 'store.dart';

/// Exchanges changes through a folder that Syncthing keeps equal on all
/// devices. Every device writes only into its own subfolder and never changes
/// a file after writing it.
class FolderSync {
  FolderSync(this.store, String root, {this.maxFiles = 200})
    : root = Directory(root);

  final Store store;
  final Directory root;

  /// Number of own files after which they are replaced by one snapshot.
  final int maxFiles;

  static final _name = RegExp(r'^[0-9a-z]{20}\.jsonl$');

  /// Returns how many files of other devices were new.
  Future<int> run() async {
    await push();
    return pull();
  }

  Future<void> push() async {
    final db = store.db;
    final own = Directory(p.join(root.path, store.clock.device));
    await own.create(recursive: true);
    final files = await _files(own);
    final pending = await db.select(db.outbox).get();
    if (files.isNotEmpty && pending.isEmpty) return;

    // First contact with this folder, or too many files: write everything.
    final full = files.isEmpty || files.length >= maxFiles;
    final lines = full
        ? (await store.snapshot()).map(jsonEncode).toList()
        : [for (final o in pending) o.line];
    if (lines.isEmpty) return;
    await _write(File(p.join(own.path, '${store.clock.next()}.jsonl')), lines);
    if (pending.isNotEmpty) {
      await (db.delete(
        db.outbox,
      )..where((o) => o.seq.isSmallerOrEqualValue(pending.last.seq))).go();
    }
    if (full) {
      for (final f in files) {
        await f.delete();
      }
    }
  }

  Future<int> pull() async {
    if (!await root.exists()) return 0;
    var count = 0;
    NewerVersionException? newer;
    await for (final dir in root.list()) {
      if (dir is! Directory) continue;
      if (p.basename(dir.path) == store.clock.device) continue;
      try {
        count += await _pullFrom(dir);
      } on NewerVersionException catch (e) {
        newer = e; // the other devices still count
      }
    }
    if (newer != null) throw newer;
    return count;
  }

  Future<int> _pullFrom(Directory dir) async {
    var count = 0;
    final db = store.db, device = p.basename(dir.path);
    final known = {
      for (final i in await (db.select(
        db.imported,
      )..where((i) => i.device.equals(device))).get())
        i.file,
    };
    for (final file in await _files(dir)) {
      final name = p.basename(file.path);
      if (known.contains(name)) continue;
      final lines = await read(file);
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

  static Future<List<File>> _files(Directory dir) async => [
    await for (final f in dir.list())
      if (f is File && _name.hasMatch(p.basename(f.path))) f,
  ]..sort((a, b) => a.path.compareTo(b.path));

  /// Null if the file is incomplete or damaged.
  static Future<List<Json>?> read(File file) async {
    try {
      return decode(await file.readAsString());
    } on FileSystemException {
      return null;
    }
  }

  static String encode(Iterable<String> lines) =>
      '${lines.join('\n')}\n{"n":${lines.length}}\n';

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

  static Future<void> _write(File target, List<String> lines) async {
    final temp = File(
      p.join(target.parent.path, '.${p.basename(target.path)}'),
    );
    await temp.writeAsString(encode(lines), flush: true);
    await temp.rename(target.path);
  }
}
