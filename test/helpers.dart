import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/store.dart';
import 'package:fittodo/data/task_actions.dart';
import 'package:fittodo/data/tree.dart';
import 'package:fittodo/platform/notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

export 'package:drift/drift.dart' show Value;

final testDay = NotifierProvider(TestDay.new);

class TestDay extends Notifier<String> {
  @override
  String build() => '';
  void set(String day) => state = day;
}

/// The app without its user interface.
class Harness {
  Harness(this.store, this.container);
  final Store store;
  final ProviderContainer container;

  static Future<Harness> create({
    String? today,
    List<Override> overrides = const [],
  }) async {
    final store = await Store.open(Db(NativeDatabase.memory()));
    final container = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store),
        ...overrides,
        if (today != null) ...[
          testDay.overrideWithBuild((_, _) => today),
          todayProvider.overrideWith((ref) => ref.watch(testDay)),
        ],
      ],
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
  Future<void> settled() => pumpEventQueue(times: 150);

  /// Moves on to [day] and creates what is due.
  Future<void> goTo(String day) async {
    container.read(testDay.notifier).set(day);
    await repeat();
  }

  Future<void> repeat() async {
    await settled();
    await container.read(recurrence).run();
    await settled();
  }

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

class FakeNotifications extends Notifications {
  FakeNotifications(super.store);
  final log = <String>[];
  Note? last;

  @override
  Future<void> init([void Function(String payload)? onOpen]) async {}
  @override
  Future<void> cancel(int id) async => log.add('cancel');
  @override
  Future<void> post(Note n) async {
    last = n;
    log.add('show ${n.title}');
  }

  @override
  Future<void> plan(Note n, int at) async => log.add('plan ${n.title}');
}
