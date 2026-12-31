import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';

import 'package:sqlite3/sqlite3.dart';

import 'db.dart';
import 'queries.dart';

/// Opens the file a second time, only for reading and on a thread of its own.
/// Whatever is asked cannot change anything, and the app goes on meanwhile.
Reading read(Db db, String sql) {
  var stopped = false;
  Future<Rows> run() async {
    final list = await db.customSelect('PRAGMA database_list').get();
    final file = list.first.read<String?>('file') ?? '';
    // Tests keep everything in memory.
    if (file.isEmpty) return readInside(db, sql);
    final raw = sqlite3.open(file, mode: OpenMode.readOnly, mutex: true);
    // Stopping does nothing before the query has begun.
    final stopper = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (stopped) raw.interrupt();
    });
    try {
      raw.execute('PRAGMA busy_timeout = 5000');
      return await _apart(raw.handle.address, sql);
    } on SqliteException catch (e) {
      throw QueryError(stopped ? 'Abgebrochen' : e.message);
    } finally {
      stopper.cancel();
      raw.close();
    }
  }

  return (result: run(), stop: () => stopped = true);
}

/// Nothing but the arguments may go to the other thread.
Future<Rows> _apart(int address, String sql) => Isolate.run(() {
  final statement = sqlite3
      .fromPointer(Pointer.fromAddress(address), borrowed: true)
      .prepare(sql, checkNoTail: true);
  try {
    final cursor = statement.selectCursor();
    final rows = <List<Object?>>[];
    while (rows.length <= rowLimit && cursor.moveNext()) {
      rows.add([...cursor.current.values]);
    }
    return Rows(cursor.columnNames, rows);
  } finally {
    statement.close();
  }
});
