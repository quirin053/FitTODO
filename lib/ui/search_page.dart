import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/filter.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tree.dart';
import 'common.dart';
import 'people.dart';
import 'selection.dart';
import 'tags.dart';
import 'task_menu.dart';
import 'task_tile.dart';

/// Finds tasks by text and properties. The result can be saved as a view.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.view});

  /// Changes this view instead of creating one.
  final SavedView? view;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late var _filter = widget.view == null
      ? const Filter(open: null)
      : Filter.decode(widget.view!.filter);
  late final _text = TextEditingController(text: _filter.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(Filter f) => setState(() => _filter = f);

  Future<void> _save() async {
    final old = widget.view;
    final name = old?.name ?? await askText(context, 'Name der Ansicht');
    if (name == null || name.trim().isEmpty) return;
    final change = await ref.read(storeProvider).write([
      ViewsCompanion(
        id: Value(old?.id ?? newId()),
        name: Value(name.trim()),
        filter: Value(_filter.encode()),
        profile: old == null
            ? Value(ref.read(profileProvider))
            : const Value.absent(),
        sort: old == null
            ? Value(DateTime.now().millisecondsSinceEpoch.toDouble())
            : const Value.absent(),
      ),
    ]);
    if (!mounted) return;
    showUndo(context, 'Ansicht gespeichert', change);
    if (old != null) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final here = ref.watch(hereProvider), f = _filter;
    final empty = f.encode() == const Filter(open: null).encode();
    // Closed tasks are only loaded for some days.
    final tree = f.open == true || empty
        ? here
        : ref
                  .watch(wholeTreeProvider)
                  .value
                  ?.on(here.today)
                  .within(here.profile!) ??
              here;
    final compare = tree.comparator(SortMode.urgency);
    final found = [
      if (!empty)
        for (final t in tree.tasks)
          if (f.matches(tree, t)) t,
    ];
    final ranks = {for (final t in found) t.id: f.rank(t)!};
    int closed(Task t) => t.status == Status.open ? 0 : 1;
    found.sort(
      (a, b) => [
        closed(a) - closed(b),
        ranks[a.id]! - ranks[b.id]!,
        (b.closedAt ?? 0) - (a.closedAt ?? 0),
      ].firstWhere((r) => r != 0, orElse: () => compare(a, b)),
    );
    final lists = {for (final l in tree.lists) l.id: l.name};
    final people = [
      if (here.people.isNotEmpty) ...[
        const Person(
          id: Filter.me,
          deleted: false,
          meta: '',
          name: 'Ich',
          color: 0xFF475569,
        ),
        const Person(
          id: Filter.noOne,
          deleted: false,
          meta: '',
          name: 'Niemand',
          color: 0xFF94A3B8,
        ),
        for (final p in here.people.values)
          if (!here.roles.isMe(p.id)) p,
      ],
    ];

    Widget choice<T>(
      T value,
      List<(T, String)> options,
      ValueChanged<T> onChanged,
    ) => PopupMenuButton<T>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final (v, label) in options)
          PopupMenuItem(value: v, child: Text(label)),
      ],
      child: IgnorePointer(
        child: FilterChip(
          label: Text(options.firstWhere((o) => o.$1 == value).$2),
          avatar: const Icon(Icons.arrow_drop_down, size: 18),
          showCheckmark: false,
          selected: value != options.first.$1,
          onSelected: (_) {},
        ),
      ),
    );

    return SelectionScope(
      child: Scaffold(
        appBar: ref.watch(selectionProvider).isNotEmpty
            ? SelectionBar(found)
            : AppBar(
                title: TextField(
                  controller: _text,
                  autofocus: widget.view == null,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Titel und Beschreibung',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (v) => _set(f.copyWith(text: v)),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Als Ansicht speichern',
                    icon: Icon(
                      widget.view == null
                          ? Icons.bookmark_add_outlined
                          : Icons.check,
                    ),
                    onPressed: empty ? null : _save,
                  ),
                ],
              ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      choice<bool?>(f.open, const [
                        (null, 'Offen und erledigt'),
                        (true, 'Offen'),
                        (false, 'Erledigt'),
                      ], (v) => _set(f.copyWith(open: () => v))),
                      choice(f.when, [
                        for (final w in When.values)
                          (w, w == When.any ? 'Termin' : w.label),
                      ], (v) => _set(f.copyWith(when: v))),
                      choice(f.priority, const [
                        (0, 'Priorität'),
                        (1, 'Ab niedrig'),
                        (2, 'Ab mittel'),
                        (3, 'Hoch'),
                      ], (v) => _set(f.copyWith(priority: v))),
                      FilterChip(
                        label: Text(
                          f.lists.isEmpty
                              ? 'Listen'
                              : f.lists
                                    .map((id) => lists[id] ?? '?')
                                    .join(', '),
                        ),
                        showCheckmark: false,
                        selected: f.lists.isNotEmpty,
                        onSelected: (_) async {
                          final picked = await chooseLists(
                            context,
                            ref,
                            f.lists,
                          );
                          if (picked != null) _set(f.copyWith(lists: picked));
                        },
                      ),
                      FilterChip(
                        label: Text(
                          f.tags.isEmpty
                              ? 'Tags'
                              : f.tags
                                    .map((id) => tree.tags[id]?.name ?? '?')
                                    .join(', '),
                        ),
                        showCheckmark: false,
                        selected: f.tags.isNotEmpty,
                        onSelected: (_) async {
                          final picked = await pickTags(
                            context,
                            f.tags,
                            all: true,
                          );
                          if (picked != null) _set(f.copyWith(tags: picked));
                        },
                      ),
                      if (people.isNotEmpty)
                        FilterChip(
                          label: Text(
                            f.people.isEmpty
                                ? 'Personen'
                                : [
                                    for (final p in people)
                                      if (f.people.contains(p.id)) p.name,
                                  ].join(', '),
                          ),
                          showCheckmark: false,
                          selected: f.people.isNotEmpty,
                          onSelected: (_) async {
                            final picked = await pickPeople(
                              context,
                              title: 'Zuständig',
                              people: people,
                              initial: f.people,
                            );
                            if (picked != null) {
                              _set(f.copyWith(people: picked));
                            }
                          },
                        ),
                      FilterChip(
                        label: const Text('Mit Activity'),
                        showCheckmark: false,
                        selected: f.targets,
                        onSelected: (on) => _set(f.copyWith(targets: on)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: found.isEmpty
                      ? EmptyHint(
                          Icons.search,
                          empty
                              ? 'Suche nach Text oder wähle Eigenschaften.'
                              : 'Nichts gefunden.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                          itemCount: found.length,
                          itemBuilder: (_, i) => Padding(
                            key: ValueKey(found[i].id),
                            padding: const EdgeInsets.only(bottom: 8),
                            child: TaskTile(found[i]),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
