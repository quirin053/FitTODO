import 'dart:io';

/// Port of the browser version. Browsers keep the data per address, so it must
/// not change.
const port = 8642;

const _types = {
  'css': 'text/css',
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript',
  'json': 'application/json',
  'png': 'image/png',
  'wasm': 'application/wasm',
};

/// Shows the browser version on this computer: dart run tool/web.dart
///
/// With --build it is built first.
Future<void> main(List<String> args) async {
  final root = Directory('build/web');
  if (args.contains('--build') || !root.existsSync()) {
    final build = await Process.start(
      'flutter',
      // Nothing is loaded from other servers.
      ['build', 'web', '--release', '--no-web-resources-cdn'],
      runInShell: true,
      mode: ProcessStartMode.inheritStdio,
    );
    exitCode = await build.exitCode;
    if (exitCode != 0) return;
  }
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('FitTODO läuft auf http://localhost:$port, Ende mit Strg+C');
  await for (final request in server) {
    await _answer(request, root);
  }
}

Future<void> _answer(HttpRequest request, Directory root) async {
  final response = request.response;
  final path = request.uri.pathSegments.where((s) => s.isNotEmpty).join('/');
  final file = File('${root.path}/${path.isEmpty ? 'index.html' : path}');
  try {
    if (path.contains('..') || !await file.exists()) {
      response.statusCode = HttpStatus.notFound;
      return;
    }
    response.headers
      ..set('content-type', _types[file.path.split('.').last] ?? 'text/plain')
      // A new version counts at once.
      ..set('cache-control', 'no-cache')
      // Lets the database write straight into files.
      ..set('cross-origin-opener-policy', 'same-origin')
      ..set('cross-origin-embedder-policy', 'credentialless');
    await response.addStream(file.openRead());
  } on Exception {
    // The browser may have gone away.
  } finally {
    await response.close().catchError((_) {});
  }
}
