import 'package:drift/drift.dart' show Insertable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/order.dart';
import '../data/providers.dart';

/// Elements that are put into another order by a handle beside them. Being a
/// sliver, it scrolls the page while something is dragged to its edge.
class HandleSliver extends StatelessWidget {
  const HandleSliver(
    this.children, {
    super.key,
    required this.onMove,
    this.fixed,
  });

  /// Each needs a key.
  final List<Widget> children;

  /// Takes the element out at the first index and puts it in at the second.
  final void Function(int from, int to) onMove;

  /// Index of an element without a handle.
  final int? fixed;

  @override
  Widget build(BuildContext context) => SliverReorderableList(
    itemCount: children.length,
    onReorderItem: onMove,
    proxyDecorator: (child, _, _) =>
        Material(type: MaterialType.transparency, child: child),
    itemBuilder: (_, i) => Row(
      key: children[i].key,
      children: [
        Expanded(child: children[i]),
        if (i != fixed)
          ReorderableDragStartListener(
            index: i,
            child: const Padding(
              padding: EdgeInsets.fromLTRB(10, 12, 2, 12),
              child: Icon(Icons.drag_indicator, semanticLabel: 'Verschieben'),
            ),
          ),
      ],
    ),
  );
}

/// [items] without folders, in their present order and with handles.
class SortableSliver<T> extends ConsumerWidget {
  const SortableSliver(
    this.items,
    this.tile, {
    super.key,
    required this.id,
    required this.sort,
    required this.place,
  });

  final List<T> items;
  final Widget Function(T) tile;
  final String Function(T) id;
  final double Function(T) sort;

  /// The row that gives an element another position.
  final Insertable Function(String id, double sort) place;

  @override
  Widget build(BuildContext context, WidgetRef ref) => HandleSliver(
    [
      for (final x in items)
        IgnorePointer(key: ValueKey('sort-${id(x)}'), child: tile(x)),
    ],
    onMove: (from, to) {
      final order = [...items]
        ..removeAt(from)
        ..insert(to, items[from]);
      ref.read(storeProvider).write([
        for (final MapEntry(:key, :value) in resort([
          for (final x in order) sort(x),
        ], to).entries)
          place(id(order[key]), value),
      ]);
    },
  );
}

/// Turns the handles of a page on and off.
class SortButton extends StatelessWidget {
  const SortButton(this.sorting, this.onChanged, {super.key});

  final bool sorting;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: sorting ? 'Fertig' : 'Sortieren',
    icon: Icon(sorting ? Icons.check : Icons.swap_vert),
    onPressed: () => onChanged(!sorting),
  );
}
