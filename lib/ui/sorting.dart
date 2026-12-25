import 'package:material_ui/material_ui.dart';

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
