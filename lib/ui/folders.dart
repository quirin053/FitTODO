import 'package:drift/drift.dart' show Insertable, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/order.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/sharing.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';
import 'icons.dart';
import 'sharing.dart';
import 'sorting.dart';

/// A row while sorting. The title at the end has neither folder nor item.
typedef _Line<T> = ({ItemFolder? folder, T? item, int depth, double indent});

/// What a page puts into folders of one [kind].
class Foldered<T> {
  const Foldered(
    this.kind,
    this.items, {
    required this.id,
    required this.name,
    required this.folder,
    required this.move,
    this.sort,
    this.place,
    this.parts,
  });

  final FolderKind kind;
  final List<T> items;
  final String Function(T) id, name;
  final String? Function(T) folder;

  /// The row that puts an element into another folder.
  final Insertable Function(String id, Value<String?> folder) move;

  /// Only for [sortable]: the present position, and the row that changes it.
  final double Function(T)? sort;
  final Insertable Function(String id, Value<String?> folder, Value<double>)?
  place;

  /// Only for [sortable]: what belongs to an element and follows it, such as
  /// sublists, each with its depth from 1 on.
  final List<(T, int)> Function(T)? parts;

  /// Folders of the present profile, and those of others that hold something
  /// it shares with them.
  List<ItemFolder> _folders(Tree here, List<ItemFolder>? all) {
    final used = items.map(folder).toSet();
    return [
      for (final f in all ?? const <ItemFolder>[])
        if (f.kind == kind && (here.shows(f.profiles) || used.contains(f.id)))
          f,
    ];
  }

  bool isEmpty(WidgetRef ref) =>
      items.isEmpty &&
      _folders(
        ref.watch(hereProvider),
        ref.watch(foldersProvider).value,
      ).isEmpty;

  /// Folders first, then everything outside of them.
  List<Widget> build(
    BuildContext context,
    WidgetRef ref,
    Widget Function(T) tile, {
    bool compact = false,
  }) {
    final folders = _folders(
      ref.watch(hereProvider),
      ref.watch(foldersProvider).value,
    );
    final ids = {for (final f in folders) f.id};
    return [
      for (final f in folders) ...[
        _header(context, ref, f, compact),
        if (!f.collapsed)
          for (final x in items)
            if (folder(x) == f.id)
              Padding(
                key: ValueKey('in-${id(x)}'),
                padding: const EdgeInsets.only(left: 16),
                child: tile(x),
              ),
      ],
      for (final x in items)
        if (!ids.contains(folder(x))) tile(x),
    ];
  }

  /// Like [build], but with handles. An element goes into the folder that it
  /// is dropped below, the title at the end leads out of all folders. Its
  /// [parts] only change places among themselves.
  Widget sortable(
    BuildContext context,
    WidgetRef ref,
    Widget Function(T) tile, {
    bool compact = false,
  }) {
    final folders = _folders(
      ref.watch(hereProvider),
      ref.watch(foldersProvider).value,
    );
    final ids = {for (final f in folders) f.id};
    String? home(T x) => ids.contains(folder(x)) ? folder(x) : null;
    List<T> inside(String? id) => [
      for (final x in items)
        if (home(x) == id) x,
    ];
    List<_Line<T>> within(String? id) {
      final start = id == null ? 0.0 : 16.0;
      return [
        for (final x in inside(id)) ...[
          (folder: null, item: x, depth: 0, indent: start),
          for (final (part, depth) in parts?.call(x) ?? <(T, int)>[])
            (
              folder: null,
              item: part,
              depth: depth,
              indent: start + depth * 20,
            ),
        ],
      ];
    }

    final rows = <_Line<T>>[
      for (final f in folders) ...[
        (folder: f, item: null, depth: 0, indent: 0),
        if (!f.collapsed) ...within(f.id),
      ],
      if (folders.isNotEmpty) (folder: null, item: null, depth: 0, indent: 0),
      ...within(null),
    ];

    void onMove(int from, int to) {
      final above = ([...rows]..removeAt(from)).take(to);
      final store = ref.read(storeProvider);
      int before(List<T> order) =>
          above.where((r) => order.contains(r.item)).length;
      final moved = rows[from], x = moved.item;
      if (x == null) {
        final order = [...folders]..remove(moved.folder);
        final at = above.where((r) => r.folder != null).length;
        order.insert(at, moved.folder!);
        store.write([
          for (final MapEntry(:key, :value) in resort([
            for (final f in order) f.sort,
          ], at).entries)
            FoldersCompanion(id: Value(order[key].id), sort: Value(value)),
        ]);
        return;
      }
      if (moved.depth > 0) {
        // Its siblings have the same depth below the same element.
        final first =
            rows.lastIndexWhere((r) => r.depth < moved.depth, from) + 1;
        final order = [
          for (final r
              in rows.skip(first).takeWhile((r) => r.depth >= moved.depth))
            if (r.depth == moved.depth) r.item as T,
        ];
        final old = order.indexOf(x);
        final at = before(order..removeAt(old));
        if (at == old) return;
        order.insert(at, x);
        store.write([
          for (final MapEntry(:key, :value) in resort([
            for (final o in order) sort!(o),
          ], at).entries)
            place!(id(order[key]), const Value.absent(), Value(value)),
        ]);
        return;
      }
      // Above the first folder is meant to be in it.
      final target =
          (above.where((r) => r.item == null).lastOrNull ?? rows[0]).folder;
      final order = inside(target?.id)..remove(x);
      final at = target != null && target.collapsed
          ? order.length
          : before(order);
      if (home(x) == target?.id && at == inside(target?.id).indexOf(x)) return;
      order.insert(at, x);
      final sorts = resort([for (final o in order) sort!(o)], at);
      store.write([
        for (final (i, o) in order.indexed)
          if (o == x || sorts.containsKey(i))
            place!(
              id(o),
              home(o) == target?.id ? const Value.absent() : Value(target?.id),
              Value.absentIfNull(sorts[i]),
            ),
      ]);
    }

    return HandleSliver(
      [
        for (final r in rows)
          if (r.folder case final f?)
            _header(context, ref, f, compact)
          else if (r.item case final x?)
            Padding(
              key: ValueKey('sort-${id(x)}'),
              padding: EdgeInsets.only(left: r.indent),
              child: IgnorePointer(child: tile(x)),
            )
          else
            const Padding(
              key: ValueKey('outside'),
              padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Text('Ohne Ordner'),
            ),
      ],
      onMove: onMove,
      fixed: folders.isEmpty
          ? null
          : rows.indexWhere((r) => r.folder == null && r.item == null),
    );
  }

  Widget _header(
    BuildContext context,
    WidgetRef ref,
    ItemFolder f,
    bool compact,
  ) {
    Future<void> save(FoldersCompanion c, [String? text]) async {
      final change = await ref.read(storeProvider).write([
        c.copyWith(id: Value(f.id)),
      ]);
      if (text != null && context.mounted) showUndo(context, text, change);
    }

    return HoldAction(
      () => showSheet<void>(
        context,
        title: f.name,
        builder: (_) => Column(
          children: [
            SheetAction(
              Icons.checklist,
              'Inhalt wählen …',
              () => _fill(context, ref, f.id, f.name),
            ),
            SheetAction(Icons.edit_outlined, 'Umbenennen …', () async {
              final name = await askText(context, 'Name', initial: f.name);
              if (name != null && name.trim().isNotEmpty) {
                await save(
                  FoldersCompanion(name: Value(name.trim())),
                  'Ordner umbenannt',
                );
              }
            }),
            if (kind == FolderKind.lists)
              shareAction(context, ref, f.id, f.name, isProfile: false),
            if (ref.read(spacesProvider)[f.id] case final space?)
              SheetAction(
                Icons.delete_outline,
                'Verlassen oder löschen …',
                () => endSharing(context, ref, space),
              )
            else
              SheetAction(
                Icons.delete_outline,
                'Löschen',
                () => save(
                  const FoldersCompanion(deleted: Value(true)),
                  'Ordner gelöscht',
                ),
                hint: 'Der Inhalt bleibt erhalten',
              ),
          ],
        ),
      ),
      (menu) => ListTile(
        dense: true,
        minTileHeight: compact ? 40 : 48,
        minVerticalPadding: 0,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        leading: IconBadge(
          f.icon,
          f.color,
          radius: 14,
          onPick: (icon, color) => save(
            FoldersCompanion(icon: Value(icon), color: Value(color)),
            'Symbol geändert',
          ),
        ),
        title: Text(f.name, style: Theme.of(context).textTheme.titleSmall),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            SharedBadge(f.id),
            Text('${items.where((x) => folder(x) == f.id).length}'),
            Icon(
              f.collapsed ? Icons.expand_more : Icons.expand_less,
              size: 20,
              semanticLabel: f.collapsed ? 'Aufklappen' : 'Zuklappen',
            ),
          ],
        ),
        onTap: () => save(FoldersCompanion(collapsed: Value(!f.collapsed))),
        onLongPress: menu,
      ),
      key: ValueKey(f.id),
    );
  }

  Widget newButton(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: 'Neuer Ordner',
    visualDensity: VisualDensity.compact,
    // Titles beside it keep their height.
    style: IconButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 28),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: const Icon(Icons.create_new_folder_outlined),
    onPressed: () => _new(context, ref),
    onLongPress: kind == FolderKind.lists
        ? () => joinSpace(context, ref)
        : null,
  );

  /// Asks for a name, then for what goes into the new folder.
  Future<void> _new(BuildContext context, WidgetRef ref) async {
    final folder = await _create(context, ref);
    if (folder != null && items.isNotEmpty && context.mounted) {
      await _fill(context, ref, folder.$1, folder.$2);
    }
  }

  Future<(String, String)?> _create(BuildContext context, WidgetRef ref) async {
    final name = (await askText(context, 'Neuer Ordner'))?.trim() ?? '';
    if (name.isEmpty) return null;
    final id = newId();
    await ref.read(storeProvider).write([
      FoldersCompanion(
        id: Value(id),
        kind: Value(kind),
        name: Value(name),
        profiles: Value(ref.read(profileProvider)),
        sort: Value(DateTime.now().millisecondsSinceEpoch.toDouble()),
      ),
    ]);
    return (id, name);
  }

  Future<void> _fill(
    BuildContext context,
    WidgetRef ref,
    String folderId,
    String title,
  ) async {
    final old = {
      for (final x in items)
        if (folder(x) == folderId) id(x),
    };
    final chosen = {...old};
    final done = await showSheet<bool>(
      context,
      title: title,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final x in items)
              CheckboxListTile(
                dense: true,
                title: Text(name(x)),
                value: chosen.contains(id(x)),
                onChanged: (on) => setState(
                  () => on! ? chosen.add(id(x)) : chosen.remove(id(x)),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Übernehmen'),
            ),
          ],
        ),
      ),
    );
    if (done != true) return;
    final change = await ref.read(storeProvider).write([
      for (final x in chosen.difference(old)) move(x, Value(folderId)),
      for (final x in old.difference(chosen)) move(x, const Value(null)),
    ]);
    if (context.mounted) showUndo(context, 'Ordner geändert', change);
  }

  /// Entry for the menu of [item].
  Widget action(BuildContext context, WidgetRef ref, T item) =>
      SheetAction(Icons.folder_outlined, 'Ordner …', () {
        final folders = _folders(
          ref.read(hereProvider),
          ref.read(foldersProvider).value,
        );
        Future<void> put(String? folderId) async {
          final change = await ref.read(storeProvider).write([
            move(id(item), Value(folderId)),
          ]);
          if (context.mounted) {
            showUndo(context, movedText(ref, folderId), change);
          }
        }

        showSheet<void>(
          context,
          title: 'In welchen Ordner?',
          builder: (_) => Column(
            children: [
              if (folders.any((f) => f.id == folder(item)))
                SheetAction(
                  Icons.folder_off_outlined,
                  'Kein Ordner',
                  () => put(null),
                ),
              for (final f in folders)
                if (f.id != folder(item))
                  SheetAction(
                    appIcons[f.icon] ?? Icons.folder_outlined,
                    f.name,
                    () => put(f.id),
                  ),
              SheetAction(
                Icons.create_new_folder_outlined,
                'Neuer Ordner …',
                () async {
                  final created = await _create(context, ref);
                  if (created != null) await put(created.$1);
                },
              ),
            ],
          ),
        );
      });
}
