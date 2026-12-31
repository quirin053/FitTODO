import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/providers.dart';
import '../data/store.dart';

/// Keeps notes above the bar with this [bar] key, so that it can be used
/// meanwhile.
class NotesAbove extends InheritedWidget {
  const NotesAbove(this.bar, {super.key, required super.child});

  final GlobalKey bar;

  /// Null for the usual place at the bottom.
  static EdgeInsets? _margin(BuildContext context) {
    final bar = context
        .getInheritedWidgetOfExactType<NotesAbove>()
        ?.bar
        .currentContext
        ?.findRenderObject();
    if (bar is! RenderBox || !bar.hasSize) return null;
    // There may be no room left between the keyboard and the top.
    if (bar.localToGlobal(Offset.zero).dy < 160) return null;
    return EdgeInsets.fromLTRB(15, 5, 15, bar.size.height + 4);
  }

  @override
  bool updateShouldNotify(NotesAbove old) => bar != old.bar;
}

/// [undo] replaces what the button does.
void showUndo(
  BuildContext context,
  String text,
  Change change, {
  Future<void> Function()? undo,
}) {
  if (change.isEmpty || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(change.gain.isEmpty ? text : '$text · ${change.gain}'),
        persist: false,
        margin: NotesAbove._margin(context),
        action: SnackBarAction(
          label: 'Rückgängig',
          onPressed: undo ?? change.undo,
        ),
      ),
    );
}

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(text), margin: NotesAbove._margin(context)),
      );

/// Asks where to save, and returns whether that happened. The browser only
/// downloads and never tells a path.
Future<bool> saveFile(String title, String name, String text) async =>
    await FilePicker.saveFile(
          dialogTitle: title,
          fileName: name,
          bytes: utf8.encode(text),
        ) !=
        null ||
    kIsWeb;

/// Asks for a time such as "18:30".
Future<String?> pickTime(BuildContext context, String initial) async {
  final [hour, minute] = initial.split(':').map(int.parse).toList();
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: hour, minute: minute),
    // With smaller text the dialog falls below its own minimum and breaks.
    builder: (context, child) =>
        MediaQuery.withClampedTextScaling(minScaleFactor: 0.9, child: child!),
  );
  if (picked == null) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(picked.hour)}:${two(picked.minute)}';
}

Future<T?> showSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  // Otherwise the keyboard comes back once the sheet closes.
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              builder(context),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Hands [action] to [builder] for a long press. A right click does the same.
class HoldAction extends StatelessWidget {
  const HoldAction(this.action, this.builder, {super.key});

  final VoidCallback? action;
  final Widget Function(VoidCallback? action) builder;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onSecondaryTap: action,
    excludeFromSemantics: true,
    child: builder(action),
  );
}

/// Something the user can start, as a tile or in the command palette.
class Command {
  const Command(
    this.icon,
    this.title,
    this.run, {
    this.hint = '',
    this.keys = '',
    this.menu,
  });

  final IconData icon;
  final String title, hint, keys;
  final VoidCallback run;

  /// What a long press opens.
  final VoidCallback? menu;

  Widget get tile => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: hint.isEmpty ? null : Text(hint),
    onTap: run,
  );
}

/// Closes the sheet, then runs [onTap].
class SheetAction extends StatelessWidget {
  const SheetAction(this.icon, this.label, this.onTap, {super.key, this.hint});

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon),
    title: Text(label),
    subtitle: hint == null ? null : Text(hint!),
    onTap: () {
      Navigator.pop(context);
      onTap();
    },
  );
}

/// Asks for a line of text.
Future<String?> askText(
  BuildContext context,
  String title, {
  String initial = '',
  TextInputType? keyboard,
  String? hint,
}) {
  final controller = TextEditingController(text: initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: initial.length);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: keyboard,
        decoration: InputDecoration(helperText: hint, helperMaxLines: 3),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Switches a page between loose and compact rows.
class CompactButton extends ConsumerWidget {
  const CompactButton(this.area, {super.key});

  final AppArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = ref.watch(compactProvider(area));
    return IconButton(
      tooltip: compact ? 'Lockere Ansicht' : 'Kompakte Ansicht',
      icon: Icon(compact ? Icons.density_medium : Icons.density_small),
      onPressed: () => ref.read(storeProvider).write([
        SettingsCompanion(
          id: Value('compact:${area.name}'),
          value: Value(compact ? '0' : '1'),
        ),
      ]),
    );
  }
}

/// Row of a page with a [CompactButton].
class AreaTile extends StatelessWidget {
  const AreaTile({
    super.key,
    required this.compact,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
  });

  final bool compact;
  final Widget? leading, subtitle, trailing;
  final Widget title;
  final VoidCallback? onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final tile = ListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
      onLongPress: onLongPress,
    );
    if (!compact) return tile;
    final theme = Theme.of(context), text = theme.textTheme;
    return Theme(
      data: theme.copyWith(
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            fixedSize: const Size.square(34),
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            iconSize: 20,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(56, 38),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
      ),
      child: ListTileTheme.merge(
        minTileHeight: 40,
        minVerticalPadding: 3,
        horizontalTitleGap: 10,
        minLeadingWidth: 28,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        titleTextStyle: text.bodyMedium,
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        child: tile,
      ),
    );
  }
}

class EmptyHint extends StatelessWidget {
  const EmptyHint(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color.withValues(alpha: .5)),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
