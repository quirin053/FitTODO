import 'dart:io';

/// Formatting, analysis and all tests: dart run tool/check.dart
Future<void> main() async {
  final results = await Future.wait([
    _run('dart', ['format', '--set-exit-if-changed', 'lib', 'test', 'tool']),
    _run('flutter', ['analyze', '--no-pub']),
  ]);
  // Left over from an Android build, its shaders do not work in tests.
  final assets = Directory('build/unit_test_assets');
  if (assets.existsSync()) assets.deleteSync(recursive: true);
  exitCode =
      [
        ...results,
        await _run('flutter', ['test', '--no-pub']),
      ].any((code) => code != 0)
      ? 1
      : 0;
  stdout.writeln(exitCode == 0 ? 'Alles grün.' : 'Fehlgeschlagen.');
}

Future<int> _run(String command, List<String> args) async {
  final result = await Process.run(command, args, runInShell: true);
  if (result.exitCode != 0) stdout.write('${result.stdout}${result.stderr}');
  stdout.writeln(
    '$command ${args.first}: ${result.exitCode == 0 ? 'ok' : 'FEHLER'}',
  );
  return result.exitCode;
}
