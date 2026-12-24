import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/tree.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

export 'package:drift/drift.dart' show Value;

/// The app without its user interface.
class Harness {
  Harness(this.store, this.container);
  final Store store;
  final ProviderContainer container;

  static Future<Harness> create() async {
    final store = await Store.open(Db(NativeDatabase.memory()));
    final container = ProviderContainer(
      overrides: [storeProvider.overrideWithValue(store)],
    )..listen(treeProvider, (_, _) {});
    addTearDown(() async {
      container.dispose();
      await store.db.close();
    });
    final h = Harness(store, container);
    await h.settled();
    return h;
  }

  /// Waits until all queries have delivered the last change.
  Future<void> settled() => pumpEventQueue(times: 60);

  Tree get tree => container.read(treeProvider);
  TaskActions get tasks => container.read(taskActions);
  Task task(String id) => tree.byId[id]!;

  Future<String> add(
    String title, {
    String? parent,
    TasksCompanion more = const TasksCompanion(),
    Set<String> lists = const {},
  }) async {
    final (id, _) = await tasks.add(
      more.copyWith(title: Value(title), parentId: Value(parent)),
      lists: lists,
    );
    await settled();
    return id;
  }
}
