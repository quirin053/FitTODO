import 'package:drift/drift.dart' show Insertable, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';
import 'icons.dart';

/// What a page puts into folders of one [kind].
class Foldered<T> {
  const Foldered(
    this.kind,
    this.items, {
    required this.id,
    required this.name,
    required this.folder,
    required this.move,
  });

  final FolderKind kind;
  final List<T> items;
  final String Function(T) id, name;
  final String? Function(T) folder;

  /// The row that puts an element into another folder.
  final Insertable Function(String id, Value<String?> folder) move;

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
          if (context.mounted) showUndo(context, 'Verschoben', change);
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
