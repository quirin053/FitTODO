import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'backup.dart';
import 'export.dart';
import 'folder.dart';
import 'providers.dart';
import 'quick_tasks.dart';
import 'store.dart';
import 'sync.dart';

typedef SyncState = ({String? folder, DateTime? last, String? error});

final syncProvider = NotifierProvider(SyncRunner.new);

/// Keeps the chosen folder and the database equal while the app is open.
class SyncRunner extends Notifier<SyncState> {
  Store get _store => ref.read(storeProvider);
  Future<void>? _run;
  Timer? _soon;

  @override
  SyncState build() {
    final db = ref.watch(storeProvider).db;
    final outbox = (db.selectOnly(db.outbox)..addColumns([db.outbox.seq.max()]))
        .map((r) => r.read(db.outbox.seq.max()))
        .watchSingle()
        .listen((last) {
          if (last == null) return;
          _soon?.cancel();
          _soon = Timer(const Duration(seconds: 2), run);
        });
    final regular = Timer.periodic(const Duration(seconds: 15), (_) => run());
    ref.onDispose(() {
      outbox.cancel();
      regular.cancel();
      _soon?.cancel();
    });
    unawaited(_load());
    return (folder: null, last: null, error: null);
  }

  Future<void> _load() async {
    state = (folder: await _store.local('syncDir'), last: null, error: null);
    await run();
  }

  Future<void> setFolder(String? path) async {
    await _store.setLocal('syncDir', path);
    state = (folder: path, last: null, error: null);
    await restart();
  }

  /// Browsers may want a tap before they open a folder again.
  Future<void> regain() async {
    for (final key in ['syncDir', 'backupDir']) {
      if (await _store.local(key) case final path?) {
        await Folder(path).regain();
      }
    }
    await restart();
  }

  /// A run in progress may not know about the latest settings.
  Future<void> restart() async {
    await _run;
    await run();
  }

  Future<void> run() => _run ??= _all().whenComplete(() => _run = null);

  Future<void> _all() async {
    // The app may be gone before all of this is done.
    final store = _store;
    await _sync();
    await autoBackup(store);
    await autoExport(store);
  }

  Future<void> _sync() async {
    final folder = state.folder;
    if (folder == null) return;
    String? error;
    try {
      // Fresh changes have to arrive everywhere before texts refer to them.
      if (await FolderSync(_store, folder).run() == 0) {
        await ref.read(inbox).take(folder);
      }
    } on FileSystemException {
      error = 'Kein Zugriff auf den Ordner';
    } on NewerVersionException catch (e) {
      error = '$e';
    }
    if (!ref.mounted || state.folder != folder) return;
    state = (
      folder: folder,
      last: error == null ? DateTime.now() : state.last,
      error: error,
    );
  }
}
