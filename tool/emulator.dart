import 'dart:io';

const _app = 'app.fittodo.dev';
const _device = 'localhost:5600';
const _built = 'build/app/outputs/flutter-apk/app-debug.apk';

/// Runs the flows in tool/emulator on the emulator with Maestro:
///
///     dart run tool/emulator.dart                  all flows
///     dart run tool/emulator.dart timer auszeit    only these
///     dart run tool/emulator.dart --apk new.apk    installs it first
///     dart run tool/emulator.dart --update old.apk
///         enters data in the old version, installs the new one over it and
///         looks for the data
///
/// The flows start without data. That is why they only ever touch
/// "FitTODO Dev", and only on an emulator.
Future<void> main(List<String> args) async {
  String? apk, old;
  final names = <String>[];
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--apk' when i + 1 < args.length:
        apk = args[++i];
      case '--update' when i + 1 < args.length:
        old = args[++i];
      case final name when !name.startsWith('-'):
        names.add('tool/emulator/$name.yaml');
      case final other:
        return _fail('Unbekannt: $other');
    }
  }
  final emulator = await _emulator();
  if (emulator == null) return _fail('Es läuft kein Emulator.');
  if (!await _connect(emulator)) {
    return _fail('Der Emulator ist über $_device nicht erreichbar.');
  }
  try {
    await _test(names, apk: apk, old: old);
  } finally {
    // Otherwise `flutter run` finds the same emulator twice.
    await _run('adb', ['disconnect', _device]);
  }
}

Future<void> _test(List<String> names, {String? apk, String? old}) async {
  Future<bool> adb(List<String> args) => _run('adb', ['-s', _device, ...args]);

  // Only one tool at a time can read the screen, mobile-mcp holds on to it.
  await adb(['shell', 'pkill', '-f', 'mobilecli.DeviceServer']);

  Future<bool> maestro(List<String> flows) => _run('maestro', [
    '--device',
    _device,
    'test',
    '--no-ansi',
    '--test-output-dir',
    'build/maestro',
    ...flows,
  ], show: _result);

  if (old != null) {
    // An older version cannot be installed over a newer one with its data.
    await adb(['uninstall', _app]);
    if (!await adb(['install', old]) ||
        !await maestro(['tool/emulator/update/vorher.yaml']) ||
        !await adb(['install', '-r', apk ?? _built]) ||
        !await maestro(['tool/emulator/update/nachher.yaml'])) {
      return _fail('Update fehlgeschlagen, Details in build/maestro.');
    }
    stdout.writeln('Update in Ordnung.');
    return;
  }
  if (apk != null && !await adb(['install', '-r', apk])) {
    return _fail('$apk lässt sich nicht installieren.');
  }
  if (!await maestro(names.isEmpty ? ['tool/emulator'] : names)) {
    return _fail('Fehlgeschlagen, Details und Bilder in build/maestro.');
  }
  stdout.writeln('Alles in Ordnung.');
}

/// Lines worth reading, the rest is progress and advertising.
final _result = RegExp(r'^\[(Passed|Failed)\]|FAILED|^Assertion|^Element not');

Future<String?> _emulator() async {
  final result = await Process.run('adb', ['devices'], runInShell: true);
  return RegExp(
    r'^(emulator-\d+)\s+device',
    multiLine: true,
  ).firstMatch('${result.stdout}')?[1];
}

/// The usual connection to an emulator breaks down every few minutes while
/// Maestro uses it. The one over its network holds.
Future<bool> _connect(String emulator) async {
  Future<String> adb(List<String> args) async =>
      '${(await Process.run('adb', args, runInShell: true)).stdout}';
  final on = ['-s', emulator];
  final port = await adb([...on, 'shell', 'getprop', 'service.adb.tcp.port']);
  if (port.trim() != '5555') await adb([...on, 'tcpip', '5555']);
  // Fails if it is there already.
  await adb([...on, 'emu', 'redir', 'add', 'tcp:5600:5555']);
  for (var i = 0; i < 10; i++) {
    await adb(['connect', _device]);
    if ((await adb(['devices'])).contains(RegExp('$_device\\s+device'))) {
      return true;
    }
    await adb(['disconnect', _device]);
    await Future<void>.delayed(const Duration(seconds: 1));
  }
  return false;
}

/// Shows the lines that match [show].
Future<bool> _run(String command, List<String> args, {RegExp? show}) async {
  final result = await Process.run(command, args, runInShell: true);
  final lines = '${result.stdout}${result.stderr}'.split('\n');
  if (show != null) {
    lines.where(show.hasMatch).forEach(stdout.writeln);
  }
  return result.exitCode == 0;
}

void _fail(String message) {
  stdout.writeln(message);
  exitCode = 1;
}
