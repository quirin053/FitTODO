import 'dart:io';

import 'package:fittodo/data/sync_runner.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('two installations follow each other through a folder', () async {
    final dir = await Directory.systemTemp.createTemp('fittodo');
    addTearDown(() => dir.delete(recursive: true));
    final a = await Harness.create(), b = await Harness.create();
    SyncRunner sync(Harness h) {
      h.container.listen(syncProvider, (_, _) {});
      return h.container.read(syncProvider.notifier);
    }

    final id = await a.add('Einkaufen');
    await sync(a).setFolder(dir.path);
    await sync(b).setFolder(dir.path);
    await b.settled();
    expect(b.task(id).title, 'Einkaufen');

    // Changes are written by themselves shortly afterwards.
    await b.tasks.close(b.task(id));
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    await sync(a).run();
    await a.settled();
    expect(a.task(id).status.name, 'done');
    expect(a.container.read(syncProvider).error, null);
  });

  test('a missing folder is reported and not created', () async {
    final h = await Harness.create();
    h.container.listen(syncProvider, (_, _) {});
    final path = '${Directory.systemTemp.path}/fittodo-gibt-es-nicht';
    await h.container.read(syncProvider.notifier).setFolder(path);
    expect(h.container.read(syncProvider).error, isNotNull);
    expect(Directory(path).existsSync(), false);
  });
}
