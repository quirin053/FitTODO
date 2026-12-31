import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import 'db.dart';
import 'ledger.dart';
import 'providers.dart';
import 'roles.dart';
import 'store.dart';

/// Something that somebody else did and the user wants to know. Without a
/// [task] the whole space was deleted, which is always told.
typedef NewsItem = ({
  News? kind,
  String title,
  Task? task,
  String space,
  Set<String> people,
});

/// Tells the user, set where there is a way to do that.
final announcer = Provider<Future<void> Function()>(
  (ref) => () async {
    await ref.read(newsroom).read();
  },
);

final newsroom = Provider(Newsroom.new);

/// Deals with what has arrived from other people.
class Newsroom {
  Newsroom(this.ref);
  final Ref ref;

  /// Books what it brings and returns what to tell of. The tree has to know
  /// the latest data.
  Future<List<NewsItem>> read() async {
    final store = ref.read(storeProvider);
    final arrived = [...store.arrived];
    store.arrived.removeRange(0, arrived.length);
    if (arrived.isEmpty) return const [];
    await ref.read(ledgerProvider).settleShared({
      for (final c in arrived)
        if (c.table == 'tasks' && c.fields.contains('status')) c.id,
    });

    final db = store.db, roles = ref.read(rolesProvider);
    final result = <(News, String), NewsItem>{};
    Future<void> add(
      News kind,
      String taskId,
      String meta,
      String field,
    ) async {
      final task = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals(taskId) & t.deleted.not())).getSingleOrNull();
      final space = task?.space;
      if (task == null || space == null || task.isTemplate) return;
      final since = roles.since(space), stamp = Store.stampIn(meta, field);
      // Joining would tell of everything that is there.
      if (since == null || stamp.isEmpty || Clock.timeOf(stamp) < since) return;
      if (!roles.news(space).contains(kind)) return;
      final people = kind == News.done
          ? {
              for (final i
                  in await (db.select(db.involvements)..where(
                        (i) => i.taskId.equals(taskId) & i.doneAt.isNotNull(),
                      ))
                      .get())
                i.personId,
            }
          : {?await store.local('personOf:${stamp.substring(12)}')};
      if (people.length == 1 && people.every(roles.isMe)) return;
      result[(kind, taskId)] = (
        kind: kind,
        title: task.name,
        task: task,
        space: space,
        people: people,
      );
    }

    final ended = <NewsItem>[];
    for (final c in arrived) {
      if (c.fields.contains('deleted')) {
        final (name, meta) = switch (c.table) {
          'folders' =>
            await (db.select(db.folders)..where(
                  (f) =>
                      f.id.equals(c.id) & f.deleted & f.space.equalsExp(f.id),
                ))
                .getSingleOrNull()
                .then((f) => (f?.name, f?.meta)),
          'profiles' =>
            await (db.select(db.profiles)..where(
                  (p) =>
                      p.id.equals(c.id) & p.deleted & p.space.equalsExp(p.id),
                ))
                .getSingleOrNull()
                .then((p) => (p?.name, p?.meta)),
          _ => (null, null),
        };
        final stamp = meta == null ? '' : Store.stampIn(meta, 'deleted');
        final by = stamp.isEmpty
            ? null
            : await store.local('personOf:${stamp.substring(12)}');
        if (name != null && (by == null || !roles.isMe(by))) {
          ended.add((
            kind: null,
            title: name,
            task: null,
            space: c.id,
            people: {?by},
          ));
        }
      }
      if (c.table == 'involvements' && c.fields.contains('assigned')) {
        final i = await (db.select(
          db.involvements,
        )..where((i) => i.id.equals(c.id))).getSingle();
        if (i.assigned && roles.isMe(i.personId)) {
          await add(News.assigned, i.taskId, i.meta, 'assigned');
        }
      }
      if (c.table != 'tasks') continue;
      final t = await (db.select(
        db.tasks,
      )..where((t) => t.id.equals(c.id))).getSingle();
      // Repeated ones come by themselves.
      if (c.fields.contains('space') &&
          t.status == Status.open &&
          t.occurrence == null &&
          t.parentId == null) {
        await add(News.added, t.id, t.meta, 'title');
      }
      if (c.fields.contains('status') && t.status == Status.done) {
        await add(News.done, t.id, t.meta, 'status');
      }
    }
    // Once is enough for the same task.
    return [
      ...ended,
      for (final MapEntry(key: (kind, id), :value) in result.entries)
        if (kind != News.added || !result.containsKey((News.assigned, id)))
          value,
    ];
  }

  /// "Von Anna in Haushalt".
  String describe(NewsItem n) {
    final tree = ref.read(treeProvider);
    final names = [for (final p in n.people) ?tree.people[p]?.name];
    final where =
        tree.profiles.where((p) => p.id == n.space).firstOrNull?.name ??
        (ref.read(foldersProvider).value ?? <ItemFolder>[])
            .where((f) => f.id == n.space)
            .firstOrNull
            ?.name;
    return [
      switch (n.kind) {
        News.assigned => 'Dir zugewiesen',
        News.added => 'Neuer Task',
        News.done => 'Erledigt',
        null => 'Für alle gelöscht',
      },
      if (names.isNotEmpty) 'von ${names.join(', ')}',
      if (n.kind != null && where != null) 'in „$where“',
    ].join(' ');
  }
}
