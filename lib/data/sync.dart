import 'dart:convert';
import 'dart:io' show FileSystemException;

import 'package:drift/drift.dart';

import '../core/clock.dart';
import 'db.dart';
import 'devices.dart';
import 'folder.dart';
import 'store.dart';

/// Exchanges changes through a folder that Syncthing keeps equal on all
/// devices. Every device writes only into its own subfolder and never changes
/// a file with changes after writing it.
///
/// The files of a device are one with its complete state, the base, and those
/// with what happened since.
class FolderSync {
  FolderSync(this.store, String path, {this.maxFiles = 200})
    : folder = Folder(path);

  final Store store;
  final Folder folder;

  /// Number of own files after which they become one or two.
  final int maxFiles;

  static final _name = RegExp(r'^[0-9a-z]{20}\.jsonl$');

  /// Days after which the base is written anew. It then also has what came from
  /// devices whose folders may be gone by now.
  static const _baseDays = 90;

  /// Returns how many files of other devices were new.
  Future<int> run() async {
    // Creating a missing folder would hide that it was moved.
    if (!await folder.exists()) throw const FileSystemException();
    await push();
    try {
      return await pull();
    } finally {
      await _meet();
    }
  }

  Future<void> push() async {
    final db = store.db, own = store.clock.device;
    final files = await _files(own);
    final pending = await db.select(db.outbox).get();
    if (pending.isEmpty && (files.isNotEmpty || await store.pages().isEmpty)) {
      return;
    }

    final lines = [for (final o in pending) o.line];
    final name = '${store.clock.next()}.jsonl';
    // First contact with this folder, or too many files.
    final all = files.isEmpty || files.length >= maxFiles;
    final base = all ? await _base(files, name) : null;
    final since = base == null ? null : await _since(files, base, lines);
    if (!all) {
      await folder.write('$own/$name', encode(lines));
    } else if (since != null) {
      await folder.write('$own/$name', encode(since));
    } else {
      var count = 0;
      await folder.writeAll(
        '$own/$name',
        pack(
          store.pages().map((page) {
            count += page.length;
            return page;
          }),
        ),
      );
      await store.setLocal('syncBase', '$name $count');
    }
    if (pending.isNotEmpty) {
      await (db.delete(
        db.outbox,
      )..where((o) => o.seq.isSmallerOrEqualValue(pending.last.seq))).go();
    }
    if (all) {
      for (final f in files) {
        if (since == null || f != base!.file) await folder.delete('$own/$f');
      }
    }
  }

  /// Null if the complete state has to be written.
  Future<({String file, int lines})?> _base(
    List<String> files,
    String next,
  ) async {
    final [file, ...rest] = (await store.local('syncBase') ?? '').split(' ');
    final lines = int.tryParse(rest.firstOrNull ?? '');
    if (lines == null || !files.contains(file)) return null;
    final age = Clock.timeOf(next) - Clock.timeOf(file);
    return age > _baseDays * 86400000 ? null : (file: file, lines: lines);
  }

  /// Everything since the base in as few lines as possible. Null if that is
  /// nearly as much as the base itself.
  Future<List<String>?> _since(
    List<String> files,
    ({String file, int lines}) base,
    List<String> pending,
  ) async {
    final changes = <Json>[];
    for (final f in files) {
      if (f == base.file) continue;
      final own = await _read('${store.clock.device}/$f');
      if (own == null) return null;
      changes.addAll(own);
    }
    changes.addAll([for (final l in pending) jsonDecode(l) as Json]);
    final lines = Store.combine(changes);
    return lines.length > base.lines ~/ 2 ? null : lines;
  }

  Future<int> pull() async {
    var count = 0;
    NewerVersionException? newer;
    for (final device in await _others()) {
      try {
        count += await _pullFrom(device);
      } on NewerVersionException catch (e) {
        newer = e; // the other devices still count
      }
    }
    if (newer != null) throw newer;
    return count;
  }

  Future<List<String>> _others() async => [
    for (final device in await folder.folders())
      if (device != store.clock.device) device,
  ];

  Future<Set<String>> _known(String device) async => {
    for (final i in await (store.db.select(
      store.db.imported,
    )..where((i) => i.device.equals(device))).get())
      i.file,
  };

  Future<int> _pullFrom(String device) async {
    var count = 0;
    final db = store.db, known = await _known(device);
    for (final name in await _files(device)) {
      if (known.contains(name)) continue;
      final path = '$device/$name';
      if (!await _complete(path)) continue; // try again later
      try {
        // As a whole, half a change would look like a different one.
        await db.transaction(() async {
          var lines = <Json>[];
          await for (final line in folder.lines(path)) {
            final json = jsonDecode(line) as Json;
            // The last one only has their number.
            if (json.containsKey('n')) break;
            lines.add(json);
            if (lines.length < 1000) continue;
            await store.apply(lines);
            lines = [];
          }
          await store.apply(lines);
          await db
              .into(db.imported)
              .insert(ImportedCompanion.insert(device: device, file: name));
        });
        count++;
      } on FormatException {
        continue;
      } on FileSystemException {
        continue;
      }
    }
    return count;
  }

  /// Tells the others about this device and remembers what is known of them.
  Future<void> _meet() async {
    final present = <Device>[], read = <String, String>{};
    final own = await _files(store.clock.device);
    for (final id in await _others()) {
      final files = await _files(id), known = await _known(id);
      final status = await DeviceStatus.read(folder, id);
      // Syncthing and others have folders of their own.
      if (files.isEmpty && status == null) continue;
      final done = files.where(known.contains).lastOrNull;
      if (done != null) read[id] = done;
      final seen = status?.files[store.clock.device] ?? '';
      present.add((
        id: id,
        seen: status?.at ?? Clock.timeOf(files.last),
        schema: status?.schema,
        waiting: files.where((f) => !known.contains(f)).length,
        behind: status == null
            ? 0
            : own.where((f) => f.compareTo(seen) > 0).length,
        odd: null,
      ));
    }
    final now = store.clock.now;
    await rememberDevices(store, present, now: now);
    await DeviceStatus(
      at: now,
      schema: store.db.schemaVersion,
      files: read,
    ).write(folder, store.clock.device);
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

  /// Whether the last line has the number of those before it.
  Future<bool> _complete(String name) async {
    try {
      var count = 0, last = '';
      await for (final line in folder.lines(name)) {
        count++;
        last = line;
      }
      return count > 0 && (jsonDecode(last) as Json)['n'] == count - 1;
    } on FormatException {
      return false;
    } on TypeError {
      return false;
    } on FileSystemException {
      return false;
    }
  }

  static String encode(Iterable<String> lines) =>
      [...lines, '{"n":${lines.length}}', ''].join('\n');

  /// The same for many [pages] of lines.
  static Stream<String> pack(Stream<List<String>> pages) async* {
    var count = 0;
    await for (final page in pages) {
      count += page.length;
      yield '${page.join('\n')}\n';
    }
    yield '{"n":$count}\n';
  }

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
