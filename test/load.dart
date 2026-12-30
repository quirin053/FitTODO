import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fittodo/core/clock.dart';
import 'package:fittodo/core/dates.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/export.dart';
import 'package:fittodo/data/goals.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/sync.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/data/trash.dart';
import 'package:fittodo/main.dart';
import 'package:flutter/widgets.dart' show SizedBox, debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

const _tasks = int.fromEnvironment('TASKS', defaultValue: 10000);
const _entries = int.fromEnvironment('ENTRIES', defaultValue: 100000);

/// Measures with the data of many years, not a part of the usual tests:
///
///     flutter test test/load.dart
///     flutter run --profile -t test/load.dart     on a phone
///
/// In debug mode it ends as failed on Android because of exceptions inside of
/// Flutter, the lines with LOAD count nevertheless.
///
/// Everything happens in files of its own, no data of the app is touched.
void main() {
  // Real time, on the PC as well.
  LiveTestWidgetsFlutterBinding.ensureInitialized();
  final results = <String>[];
  Future<T> measure<T>(String what, Future<T> Function() run) async {
    final watch = Stopwatch()..start();
    final result = await run();
    results.add('${what.padRight(44)} ${watch.elapsedMilliseconds} ms');
    debugPrint('LOAD ${results.last}');
    return result;
  }

  testWidgets('many tasks and entries', (tester) async {
    await initializeDateFormatting('de');
    final dir = await Directory.systemTemp.createTemp('fittodo_load');
    final shared = '${dir.path}/sync';
    Future<Store> device(String name) async => Store.open(
      Db(NativeDatabase.createInBackground(File('${dir.path}/$name.db'))),
    );
    await _write(File('$shared/zzzzzzzz/${'0' * 20}.jsonl'));
    final file = Directory('$shared/zzzzzzzz')
        .listSync()
        .whereType<File>()
        .single;
    debugPrint('LOAD file: ${file.lengthSync() ~/ 1000000} MB');

    final store = await device('a');
    await measure('Erster Abgleich', FolderSync(store, shared).pull);
    await measure('Gesamtstand schreiben', FolderSync(store, shared).push);
    final db = File('${dir.path}/a.db').lengthSync();
    debugPrint('LOAD database: ${db ~/ 1000000} MB');

    Future<void> change(int i) =>
        store.write([TasksCompanion(id: Value('t$i'), title: Value('Neu $i'))]);
    for (var i = 0; i < 199; i++) {
      await change(i);
      await FolderSync(store, shared).push();
    }
    await change(199);
    await measure('Verdichten nach 200 Dateien', () async {
      await FolderSync(store, shared).push();
    });

    final c = ProviderContainer(
      overrides: [storeProvider.overrideWithValue(store)],
    );
    // Without a listener they would pause.
    Future<void> load(StreamProvider<Object?> what) async {
      c.listen(what, (_, _) {});
      await c.read(what.future);
    }

    await measure('Tasks laden', () => load(rowsProvider));
    await measure('Neu laden nach einer Änderung', () async {
      await change(0);
      c.invalidate(rowsProvider);
      await c.read(rowsProvider.future);
    });
    await measure(
      'Goal über alle Einträge',
      () => load(daysProvider(valuesOf('a1', 'time'))),
    );
    final today = dayOf(DateTime.now());
    for (final (what, days) in [
      ('14 Tage', 21),
      ('12 Wochen', 105),
      ('12 Monate', 456),
      ('6 Jahre', 2192),
    ]) {
      final span = spanProvider((
        activityId: null,
        from: addDays(today, -days),
        to: addDays(today, 1),
      ));
      await measure('Verlauf, $what', () => load(span));
    }
    await measure('Suche in allem', () => load(wholeTreeProvider));
    await measure('Papierkorb', () => trashOf(store.db));
    await store.setLocal('exportDir', dir.path);
    await store.setLocal('exportFormats', 'md csv json');
    await measure('Export in allen Formaten', () => autoExport(store));
    await store.setLocal('exportDir', null);
    c.dispose();
    await store.db.close();

    final again = await measure('Datenbank öffnen', () => device('a'));
    final watch = Stopwatch()..start();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storeProvider.overrideWithValue(again)],
        child: const App(),
      ),
    );
    while (find.textContaining('Liste ').evaluate().isEmpty &&
        watch.elapsedMilliseconds < 60000) {
      await tester.pump(const Duration(milliseconds: 5));
    }
    results.add(
      '${'„Heute“ zeigen'.padRight(44)} ${watch.elapsedMilliseconds} ms',
    );
    debugPrint('LOAD ${results.last}');
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await again.db.close();
    await dir.delete(recursive: true);
    debugPrint('LOAD done\n${results.join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 30)));
}

/// What a device would have written after ten years.
Future<void> _write(File file) async {
  await file.parent.create(recursive: true);
  final out = file.openWrite(), random = Random(1);
  final now = DateTime.now(), device = 'zzzzzzzz';
  final clock = Clock(device);
  var count = 0;
  void add(String table, String id, int at, Json fields) {
    count++;
    out.writeln(
      jsonEncode({
        't': table,
        'id': id,
        'f': fields,
        'm': {'*': clock.stamp(at, count % 1000)},
      }),
    );
  }

  DateTime day(int i, int of) =>
      now.subtract(Duration(minutes: (of - i) * 3650 * 1440 ~/ of));
  final start = day(0, 1).millisecondsSinceEpoch;
  for (var i = 0; i < 10; i++) {
    add('activities', 'a$i', start, {'name': 'Activity $i', 'sort': i});
    add('task_lists', 'l$i', start, {'name': 'Liste $i', 'sort': i});
    for (final m in ['time', 'distance']) {
      add('activity_metrics', 'a$i:$m', start, {
        'activity_id': 'a$i',
        'metric_id': m,
      });
    }
  }
  void book(String source, int at) => add('bookings', '$source:xp', at, {
    'account': 'xp',
    'amount': random.nextInt(20) + 1.5,
    'at': at,
    'source': source,
    'note': 'Activity',
  });
  for (var i = 0; i < _tasks; i++) {
    final at = day(i, _tasks).millisecondsSinceEpoch;
    final open = i % 33 == 0;
    add('tasks', 't$i', at, {
      'title': '${open ? 'Offen' : 'Erledigt'} $i mit einem längeren Titel',
      'status': open ? 'open' : 'done',
      'closed_at': open ? null : at,
      'planned_start': open ? dayOf(now) : null,
      'since': at,
      'sort': at,
      'xp': 10,
    });
    add('list_entries', 't$i:l${i % 10}', at, {
      'task_id': 't$i',
      'list_id': 'l${i % 10}',
      'sort': at,
    });
    if (!open) book('t$i', at);
  }
  for (var i = 0; i < _entries; i++) {
    final at = day(i, _entries), ms = at.millisecondsSinceEpoch;
    add('entries', 'e$i', ms, {
      'activity_id': 'a${i % 10}',
      'started_at': ms,
      'ended_at': ms + 1800000,
      'day': dayOf(at),
    });
    for (final (m, value) in [
      ('time', 600.0 + random.nextInt(3000)),
      ('distance', 1000.0 + random.nextInt(9000)),
    ]) {
      add('entry_values', 'e$i:$m:0', ms, {
        'entry_id': 'e$i',
        'metric_id': m,
        'value': value,
      });
    }
    book('e$i', ms);
    if (i % 5000 == 0) await out.flush();
  }
  out.writeln('{"n":$count}');
  await out.close();
}
