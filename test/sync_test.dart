import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  var now = DateTime(2026, 1, 1);

  Future<Store> device() async {
    final store = await Store.open(Db(NativeDatabase.memory()), now: () => now);
    addTearDown(store.db.close);
    return store;
  }

  FolderSync sync(Store s, {int maxFiles = 200}) =>
      FolderSync(s, dir.path, maxFiles: maxFiles);

  TasksCompanion task(
    String id, {
    Value<String>? title,
    Value<int>? priority,
  }) => TasksCompanion(
    id: Value(id),
    title: title ?? const Value.absent(),
    priority: priority ?? const Value.absent(),
  );

  Future<String> state(Store s) async =>
      ((await s.snapshot()).map(jsonEncode).toList()..sort()).join('\n');

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fittodo_sync');
    now = DateTime(2026, 1, 1);
  });
  tearDown(() => dir.delete(recursive: true));

  test('changes to different fields of one task are both kept', () async {
    final a = await device(), b = await device();
    await a.write([task('t', title: const Value('Lauf'))]);
    await sync(a).run();
    await sync(b).run();
    await a.write([task('t', title: const Value('Laufen'))]);
    await b.write([task('t', priority: const Value(3))]);
    await sync(a).run();
    await sync(b).run();
    await sync(a).run();
    for (final s in [a, b]) {
      final t = await s.db.select(s.db.tasks).getSingle();
      expect((t.title, t.priority), ('Laufen', 3));
    }
    expect(await state(a), await state(b));
  });

  test('random changes on three devices converge in any order', () async {
    for (var seed = 0; seed < 8; seed++) {
      final random = Random(seed);
      final devices = [await device(), await device(), await device()];
      for (var step = 0; step < 120; step++) {
        // Clocks jump around, sometimes backwards.
        now = now.add(Duration(seconds: random.nextInt(100) - 30));
        final s = devices[random.nextInt(3)];
        switch (random.nextInt(6)) {
          case 0:
            await sync(s, maxFiles: 4).run();
          case 1:
            await s.write(
              [
                task(
                  't${random.nextInt(5)}',
                  priority: Value(random.nextInt(4)),
                ),
              ],
              auto: true,
              at: random.nextInt(9999),
            );
          case 2:
            final change = await s.write([
              TasksCompanion(
                id: Value('t${random.nextInt(5)}'),
                deleted: const Value(true),
              ),
            ]);
            if (random.nextBool()) await change.undo();
          default:
            await s.write([
              task(
                't${random.nextInt(5)}',
                title: Value('$seed-$step'),
                priority: Value(random.nextInt(4)),
              ),
            ]);
        }
      }
      for (var i = 0; i < 2; i++) {
        for (final s in [...devices]..shuffle(random)) {
          await sync(s, maxFiles: 4).run();
        }
      }
      final newcomer = await device();
      await sync(newcomer).run();
      final expected = await state(devices.first);
      for (final s in [...devices, newcomer]) {
        expect(await state(s), expected, reason: 'seed $seed');
      }
      await dir.delete(recursive: true);
      await dir.create();
    }
  });

  test('input beats automatic changes, even if those come later', () async {
    final a = await device(), b = await device();
    TasksCompanion instance(Status status) =>
        TasksCompanion(id: const Value('i'), status: Value(status));
    final at = now.millisecondsSinceEpoch;
    now = now.add(const Duration(hours: 8));
    await a.write([instance(Status.open)], auto: true, at: at);
    now = now.add(const Duration(hours: 1));
    await a.write([instance(Status.done)]);
    now = now.add(const Duration(hours: 1));
    await b.write([instance(Status.open)], auto: true, at: at);
    await b.write([instance(Status.missed)], auto: true);
    await sync(a).run();
    await sync(b).run();
    await sync(a).run();
    for (final s in [a, b]) {
      expect((await s.db.select(s.db.tasks).getSingle()).status, Status.done);
    }
  });

  test('undo restores edits and removes new rows', () async {
    final s = await device();
    final created = await s.write([task('t', title: const Value('A'))]);
    final edited = await s.write([task('t', title: const Value('B'))]);
    await edited.undo();
    expect((await s.db.select(s.db.tasks).getSingle()).title, 'A');
    await created.undo();
    expect((await s.db.select(s.db.tasks).getSingle()).deleted, true);
  });

  test('unchanged values produce nothing to sync', () async {
    final s = await device();
    await s.write([task('t', title: const Value('A'))]);
    expect((await s.write([task('t', title: const Value('A'))])).isEmpty, true);
    expect(await s.db.select(s.db.outbox).get(), hasLength(1));
  });

  test('incomplete files wait, conflict copies are ignored', () async {
    final a = await device(), b = await device();
    await a.write([task('t', title: const Value('A'))]);
    await sync(a).run();
    final file = Directory(p.join(dir.path, a.clock.device))
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.jsonl'))
        .single;
    final text = await file.readAsString();
    await File(
      file.path.replaceFirst('.jsonl', '.sync-conflict-20260101.jsonl'),
    ).writeAsString('kaputt');
    for (final cut in [text.substring(0, text.length ~/ 2), '', '{"n":']) {
      await file.writeAsString(cut);
      await sync(b).run();
      expect(await b.db.select(b.db.tasks).get(), isEmpty);
    }
    await file.writeAsString(text);
    await sync(b).run();
    expect(await b.db.select(b.db.tasks).get(), hasLength(1));
  });

  test('a missing folder is not created again', () async {
    final a = await device();
    await a.write([task('t', title: const Value('A'))]);
    final gone = Directory(p.join(dir.path, 'weg'));
    await expectLater(
      FolderSync(a, gone.path).run(),
      throwsA(isA<FileSystemException>()),
    );
    expect(gone.existsSync(), false);
    // Nothing is lost, it goes out with the next run.
    expect(await a.db.select(a.db.outbox).get(), hasLength(1));
  });

  test('compaction keeps the folder small', () async {
    final a = await device();
    for (var i = 0; i < 30; i++) {
      await a.write([task('t', title: Value('$i'))]);
      await sync(a, maxFiles: 10).push();
    }
    final own = Directory(p.join(dir.path, a.clock.device));
    expect(own.listSync().length, lessThanOrEqualTo(10));
    final b = await device();
    await sync(b).pull();
    expect((await b.db.select(b.db.tasks).getSingle()).title, '29');
  });

  test('files of a newer version are kept for later', () async {
    final b = await device();
    final other = Directory(p.join(dir.path, 'zzzzzzzz'))..createSync();
    File(p.join(other.path, '${'0' * 20}.jsonl')).writeAsStringSync(
      FolderSync.encode(['{"t":"tasks","id":"t","f":{"neu":1},"m":{"*":"x"}}']),
    );
    await expectLater(sync(b).pull(), throwsA(isA<NewerVersionException>()));
    expect(await b.db.select(b.db.imported).get(), isEmpty);
  });

  test('restore brings every device back to the backup', () async {
    final a = await device(), b = await device();
    await a.write([task('t', title: const Value('alt'))]);
    final backup = FolderSync.encode(
      (await a.snapshot()).map(jsonEncode).toList(),
    );
    await a.write([
      task('t', title: const Value('neu')),
      task('u', title: const Value('später')),
    ]);
    await sync(a).run();
    await sync(b).run();
    await a.restore(FolderSync.decode(backup)!);
    await sync(a).run();
    await sync(b).run();
    for (final s in [a, b]) {
      final tasks = await (s.db.select(
        s.db.tasks,
      )..where((t) => t.deleted.not())).get();
      expect(tasks.single.title, 'alt');
    }
    expect(FolderSync.decode(backup.substring(0, 40)), isNull);
  });

  test('an empty backup takes everything away on every device', () async {
    final a = await device(), b = await device();
    final empty = FolderSync.encode((await a.snapshot()).map(jsonEncode));
    expect(empty, '{"n":0}\n');
    await a.write([task('t', title: const Value('Test'))]);
    await sync(a).run();
    await sync(b).run();
    await a.restore(FolderSync.decode(empty)!);
    await sync(a).run();
    await sync(b).run();
    await sync(a).run();
    for (final s in [a, b]) {
      expect((await s.db.select(s.db.tasks).getSingle()).deleted, true);
    }
  });

  test('restore resets what every device starts with', () async {
    final a = await device();
    final empty = await a.snapshot();
    await a.write([
      const MetricsCompanion(id: Value('time'), name: Value('Dauer')),
      const ProfilesCompanion(id: Value('main'), name: Value('Privat')),
    ]);
    await a.restore(empty);
    final time = await (a.db.select(
      a.db.metrics,
    )..where((m) => m.id.equals('time'))).getSingle();
    expect((time.name, time.deleted), ('Zeit', false));
    final main = await a.db.select(a.db.profiles).getSingle();
    expect((main.name, main.deleted), ('Standard', false));
  });
}
