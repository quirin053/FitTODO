import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

class Folder {
  const Folder(this.path);
  final String path;

  /// Whether this system can open folders at all.
  static const supported = true;

  /// Null if nothing was chosen.
  static Future<String?> choose(String title) =>
      // Syncthing needs plain files, a content:// address would not do.
      // ignore: deprecated_member_use
      FilePicker.getDirectoryPath(dialogTitle: title);

  Future<bool> exists() => Directory(path).exists();

  /// Asks for the access again if the system has forgotten it.
  Future<void> regain() async {}

  Future<List<String>> folders() async => [
    await for (final f in Directory(path).list())
      if (f is Directory) p.basename(f.path),
  ];

  /// Names of the files in here or in the folder [sub].
  Future<List<String>> files([String sub = '']) async {
    final dir = Directory(p.join(path, sub));
    return [
      if (await dir.exists())
        await for (final f in dir.list())
          if (f is File) p.basename(f.path),
    ];
  }

  Future<String> read(String name) => File(p.join(path, name)).readAsString();

  /// One line after another, for files that are too large to hold.
  Stream<String> lines(String name) =>
      File(p.join(path, name))
          .openRead()
          .transform(utf8.decoder)
          .transform(const LineSplitter());

  Future<List<int>> bytes(String name) =>
      File(p.join(path, name)).readAsBytes();

  Future<DateTime> modified(String name) =>
      File(p.join(path, name)).lastModified();

  /// Others see the file only once it is complete.
  Future<void> write(String name, String text) =>
      writeAll(name, Stream.value(text));

  /// The same for a text that is still being made.
  Future<void> writeAll(String name, Stream<String> parts) async {
    final target = File(p.join(path, name));
    await target.parent.create(recursive: true);
    final temp = File(
      p.join(target.parent.path, '.${p.basename(target.path)}'),
    );
    final file = await temp.open(mode: FileMode.write);
    try {
      await for (final part in parts) {
        await file.writeFrom(utf8.encode(part));
      }
      await file.flush();
    } finally {
      await file.close();
    }
    await temp.rename(target.path);
  }

  Future<void> delete(String name) => File(p.join(path, name)).delete();
}
