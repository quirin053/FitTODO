import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/units.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import 'common.dart';
import 'gains.dart';
import 'icons.dart';

/// A long press renames, recolours or deletes the tag everywhere, and sets what
/// it brings.
class TagChip extends ConsumerWidget {
  const TagChip(
    this.tag, {
    super.key,
    this.selected = false,
    this.onTap,
    this.onDeleted,
  });

  final Tag tag;
  final bool selected;
  final VoidCallback? onTap, onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GestureDetector(
    onLongPress: () => _editTag(context, ref, tag),
    onSecondaryTap: () => _editTag(context, ref, tag),
    child: InputChip(
      avatar:
          ref.watch(treeProvider.select((t) => t.pays.containsKey(tag.space)))
          ? Icon(Icons.group, size: 16, color: Color(tag.color))
          : Icon(Icons.circle, size: 12, color: Color(tag.color)),
      label: Text(tag.name),
      selected: selected,
      showCheckmark: false,
      onPressed: onTap ?? () {},
      onDeleted: onDeleted,
    ),
  );
}

Future<void> _editTag(BuildContext context, WidgetRef ref, Tag tag) {
  final store = ref.read(storeProvider);
  Future<void> save(TagsCompanion c) =>
      store.write([c.copyWith(id: Value(tag.id))]);
  var color = tag.color;
  return showSheet<void>(
    context,
    title: 'Tag ändern',
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        TextFormField(
          initialValue: tag.name,
          decoration: const InputDecoration(labelText: 'Name'),
          onChanged: (v) => v.trim().isEmpty
              ? null
              : save(TagsCompanion(name: Value(v.trim()))),
        ),
        StatefulBuilder(
          builder: (_, setState) => ColorChoice(color, (c) {
            setState(() => color = c);
            save(TagsCompanion(color: Value(c)));
          }),
        ),
        Consumer(
          builder: (_, ref, _) => ActivityGains(tag.id, [
            for (final m in ref.watch(metricsProvider).value ?? <Metric>[])
              if (m.kind == MetricKind.amount) Measure(m),
          ]),
        ),
        const Text(
          'Kommt zum Ertrag der Activity dazu, wenn ein Eintrag dieses Tag '
          'hat. Tasks ohne eigenen Skill geben ihre XP den Skills ihrer Tags.',
        ),
        TextButton.icon(
          icon: const Icon(Icons.delete_outline),
          label: const Text('Überall löschen'),
          onPressed: () async {
            Navigator.pop(sheet);
            final change = await store.write([
              TagsCompanion(id: Value(tag.id), deleted: const Value(true)),
            ]);
            if (context.mounted) {
              showUndo(context, 'Tag „${tag.name}“ gelöscht', change);
            }
          },
        ),
      ],
    ),
  );
}

/// The tags of a task or an activity, for a [Wrap].
List<Widget> tagChips(BuildContext context, WidgetRef ref, String owner) {
  final tree = ref.watch(treeProvider), own = tree.tagsOn(owner);
  final actions = ref.read(taskActions);
  Future<void> save(Set<String> tags) async {
    final change = await actions.setTags(owner, tags);
    if (context.mounted) showUndo(context, 'Tags geändert', change);
  }

  return [
    for (final t in tree.tags.values)
      if (own.contains(t.id))
        TagChip(
          t,
          selected: true,
          onDeleted: () => save({...own}..remove(t.id)),
        ),
    ActionChip(
      avatar: const Icon(Icons.sell_outlined, size: 18),
      label: const Text('Tags'),
      onPressed: () async {
        final picked = await pickTags(
          context,
          own,
          space: tree.byId[owner]?.space,
        );
        if (picked != null) await save(picked);
      },
    ),
  ];
}

/// What an entry is about. Offers the tags of its activity, and any other one
/// that is picked will be offered from then on.
class TagChoice extends ConsumerWidget {
  const TagChoice(this.activityId, this.chosen, this.onChanged, {super.key});

  final String? activityId;
  final Set<String> chosen;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final own = tree.tagsOn(activityId ?? '');
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final t in tree.tags.values)
          if (own.contains(t.id) || chosen.contains(t.id))
            TagChip(
              t,
              selected: chosen.contains(t.id),
              onTap: () => onChanged(
                chosen.contains(t.id)
                    ? ({...chosen}..remove(t.id))
                    : {...chosen, t.id},
              ),
            ),
        ActionChip(
          avatar: const Icon(Icons.sell_outlined, size: 18),
          label: const Text('Tags'),
          onPressed: () async {
            final picked = await pickTags(context, chosen);
            if (picked == null) return;
            onChanged(picked);
            if (activityId case final id?) {
              await ref.read(taskActions).setTags(id, {
                ...own,
                ...picked.difference(chosen),
              });
            }
          },
        ),
      ],
    );
  }
}

/// Offers the own tags and those that everybody in [space] knows, or really
/// [all] of them.
Future<Set<String>?> pickTags(
  BuildContext context,
  Set<String> initial, {
  String? space,
  bool all = false,
}) => showSheet<Set<String>>(
  context,
  title: 'Tags',
  builder: (_) => _TagPicker(initial, space, all: all),
);

class _TagPicker extends ConsumerStatefulWidget {
  const _TagPicker(this.initial, this.space, {required this.all});

  final Set<String> initial;
  final String? space;
  final bool all;

  @override
  ConsumerState<_TagPicker> createState() => _TagPickerState();
}

class _TagPickerState extends ConsumerState<_TagPicker> {
  late final _chosen = {...widget.initial};
  final _text = TextEditingController();

  /// Whether new ones are for all.
  bool _shared = true;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _text.text.trim();
    if (name.isEmpty) return;
    _text.clear();
    final id = await ref
        .read(taskActions)
        .tagNamed(
          name,
          colors: appColors,
          space: _shared ? widget.space : null,
        );
    if (mounted) setState(() => _chosen.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final filter = _text.text.trim().toLowerCase();
    final tree = ref.watch(treeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        TextField(
          controller: _text,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Suchen oder neu anlegen',
            suffixIcon: IconButton(
              tooltip: 'Anlegen',
              icon: const Icon(Icons.add),
              onPressed: _add,
            ),
          ),
          onChanged: (_) => setState(() {}),
          onEditingComplete: _add,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final t in tree.tags.values)
              if (_chosen.contains(t.id) ||
                  t.name.toLowerCase().contains(filter) &&
                      (widget.all ||
                          !tree.pays.containsKey(t.space) ||
                          t.space == widget.space))
                TagChip(
                  t,
                  selected: _chosen.contains(t.id),
                  onTap: () => setState(
                    () => _chosen.contains(t.id)
                        ? _chosen.remove(t.id)
                        : _chosen.add(t.id),
                  ),
                ),
          ],
        ),
        if (tree.pays.containsKey(widget.space))
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: const Text('Neue Tags für alle'),
            subtitle: const Text('Sonst siehst nur du sie an diesem Task'),
            value: _shared,
            onChanged: (on) => setState(() => _shared = on),
          ),
        FilledButton(
          onPressed: () async {
            await _add();
            if (context.mounted) Navigator.pop(context, _chosen);
          },
          child: const Text('Übernehmen'),
        ),
      ],
    );
  }
}
