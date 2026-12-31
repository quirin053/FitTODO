import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'backup.dart';
import 'export.dart';
import 'folder.dart';
import 'news.dart';
import 'providers.dart';
import 'quick_tasks.dart';
import 'sharing.dart';
import 'store.dart';
import 'sync.dart';

typedef SyncState = ({
  String? folder,
  DateTime? last,
  String? error,

  /// What went wrong with shared folders, by their space.
  Map<String, String> spaces,
});

final syncProvider = NotifierProvider(SyncRunner.new);

/// Keeps the chosen folder and the database equal while the app is open.
class SyncRunner extends Notifier<SyncState> {
  Store get _store => ref.read(storeProvider);
  Future<void>? _run;
  Timer? _soon;

  @override
  SyncState build() {
    final db = ref.watch(storeProvider).db;
    final outbox = db
        .customSelect(
          'SELECT (SELECT MAX(seq) FROM outbox) own, '
          '(SELECT MAX(seq) FROM space_outbox) shared',
          readsFrom: {db.outbox, db.spaceOutbox},
        )
        .map((r) => (r.read<int?>('own'), r.read<int?>('shared')))
        .watchSingle()
        .listen((last) {
          if (last == (null, null)) return;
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
    return (folder: null, last: null, error: null, spaces: const {});
  }

  Future<void> _load() async {
    state = (
      folder: await _store.local('syncDir'),
      last: null,
      error: null,
      spaces: const {},
    );
    await run();
  }

  Future<void> setFolder(String? path) async {
    await _store.setLocal('syncDir', path);
    state = (folder: path, last: null, error: null, spaces: state.spaces);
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
    String? error;
    var fresh = 0;
    if (folder != null) {
      try {
        // Fresh changes have to arrive everywhere before texts refer to them.
        fresh = await FolderSync(_store, folder).run();
        if (fresh == 0) await ref.read(inbox).take(folder);
      } on FileSystemException {
        error = 'Kein Zugriff auf den Ordner';
      } on NewerVersionException catch (e) {
        error = '$e';
      }
    }
    final (_, spaces) = await syncSpaces(_store);
    if (_store.arrived.isNotEmpty && ref.mounted) await ref.read(announcer)();
    if (!ref.mounted || state.folder != folder) return;
    if (folder == null && spaces.isEmpty && state.spaces.isEmpty) return;
    state = (
      folder: folder,
      last: folder != null && error == null ? DateTime.now() : state.last,
      error: error,
      spaces: spaces,
    );
  }
}
