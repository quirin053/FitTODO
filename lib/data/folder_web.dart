import 'dart:convert';
import 'dart:io' show FileSystemException;
import 'dart:js_interop';

/// See web/folders.js.
@JS('folders')
external _Folders get _folders;

extension type _Folders._(JSObject _) implements JSObject {
  external bool get supported;
  external JSPromise<JSString?> choose();
  external JSPromise<JSBoolean> ready(String id);
  external JSPromise<JSAny?> regain(String id);
  external JSPromise<JSArray<JSString>> list(
    String id,
    String sub,
    String kind,
  );
  external JSPromise<JSString> read(String id, String name);
  external JSPromise<JSArrayBuffer> bytes(String id, String name);
  external JSPromise<JSNumber> modified(String id, String name);
  external JSPromise<JSAny?> write(String id, String name, String text);
  external JSPromise<JSAny?> remove(String id, String name);
}

/// Chrome and Edge open folders of the computer. A page only gets the name of
/// a folder, never its path.
class Folder {
  const Folder(this.path);
  final String path;

  static bool get supported => _folders.supported;

  /// Null if nothing was chosen.
  static Future<String?> choose(String title) async =>
      (await _try(() => _folders.choose()))?.toDart;

  Future<bool> exists() async =>
      (await _try(() => _folders.ready(path))).toDart;

  Future<void> regain() => _try(() => _folders.regain(path));

  Future<List<String>> folders() => _list('', 'directory');
  Future<List<String>> files([String sub = '']) => _list(sub, 'file');

  Future<List<String>> _list(String sub, String kind) async => [
    for (final n in (await _try(() => _folders.list(path, sub, kind))).toDart)
      n.toDart,
  ];

  Future<String> read(String name) async =>
      (await _try(() => _folders.read(path, name))).toDart;

  Stream<String> lines(String name) async* {
    yield* Stream.fromIterable(const LineSplitter().convert(await read(name)));
  }

  Future<List<int>> bytes(String name) async =>
      (await _try(() => _folders.bytes(path, name))).toDart.asUint8List();

  Future<DateTime> modified(String name) async =>
      DateTime.fromMillisecondsSinceEpoch(
        (await _try(() => _folders.modified(path, name))).toDartInt,
      );

  Future<void> write(String name, String text) =>
      _try(() => _folders.write(path, name, text));

  Future<void> writeAll(String name, Stream<String> parts) async =>
      write(name, await parts.join());

  Future<void> delete(String name) => _try(() => _folders.remove(path, name));

  /// Fails the same way as on the other systems.
  static Future<T> _try<T extends JSAny?>(JSPromise<T> Function() run) async {
    try {
      return await run().toDart;
    } catch (e) {
      throw FileSystemException('$e');
    }
  }
}
