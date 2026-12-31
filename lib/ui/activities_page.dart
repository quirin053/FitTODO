import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/goals.dart';
import '../data/providers.dart';
import '../data/tracking.dart';
import 'activity_page.dart';
import 'amounts.dart';
import 'common.dart';
import 'folders.dart';
import 'goals.dart';
import 'history.dart';
import 'icons.dart';
import 'profiles.dart';
import 'routine_page.dart';
import 'sorting.dart';
import 'tracking_sheet.dart';

class ActivitiesPage extends ConsumerStatefulWidget {
  const ActivitiesPage({super.key});

  @override
  ConsumerState<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends ConsumerState<ActivitiesPage> {
  /// Everything has handles and does nothing else.
  bool _sorting = false;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(ownActivitiesProvider);
    final compact = ref.watch(compactProvider(AppArea.activities));
    final measures = ref.watch(measuresProvider);
    final goals = ref.watch(goalsProvider).value ?? const {};
    final archived = all.where((a) => a.archived).toList();
    final foldered = Foldered<Activity>(
      FolderKind.activities,
      [
        for (final a in all)
          if (!a.archived) a,
      ],
      id: (a) => a.id,
      name: (a) => a.name,
      folder: (a) => a.folderId,
      move: (id, f) => ActivitiesCompanion(id: Value(id), folderId: f),
      sort: (a) => a.sort,
      place: (id, f, sort) =>
          ActivitiesCompanion(id: Value(id), folderId: f, sort: sort),
    );
    void open(Activity a) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ActivityPage(a.id)),
    );
    Future<void> remove(Activity a) async {
      final change = await ref.read(trackingActions).deleteActivity(a);
      if (context.mounted) showUndo(context, 'Entfernt', change);
    }

    Widget tile(Activity a) => Padding(
      key: ValueKey(a.id),
      padding: EdgeInsets.only(bottom: compact ? 4 : 8),
      child: Dismissible(
        key: ValueKey('swipe-${a.id}'),
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(Icons.timer_outlined),
        ),
        secondaryBackground: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.archive_outlined),
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            showTracking(context, activityId: a.id);
          } else {
            await remove(a);
          }
          return false;
        },
        child: Card(
          child: HoldAction(
            () => showSheet<void>(
              context,
              title: a.name,
              builder: (_) => Column(
                children: [
                  SheetAction(
                    Icons.timer_outlined,
                    'Tracken',
                    () => showTracking(context, activityId: a.id),
                  ),
                  SheetAction(
                    Icons.edit_calendar_outlined,
                    'Nachtragen …',
                    () => editEntry(context, ref, activityId: a.id),
                  ),
                  if (!a.archived)
                    SheetAction(
                      Icons.loop,
                      'Intervalle …',
                      () => newRoutine(context, first: a.id),
                    ),
                  SheetAction(
                    Icons.tune,
                    'Bearbeiten und Verlauf',
                    () => open(a),
                  ),
                  if (!a.archived) ...[
                    SheetAction(
                      Icons.date_range,
                      'Werte in der Liste …',
                      () => editAmounts(context, a),
                    ),
                    foldered.action(context, ref, a),
                  ],
                  ...shareWithProfiles(
                    context,
                    ref,
                    a.profiles,
                    (p) => ActivitiesCompanion(id: Value(a.id), profiles: p),
                  ),
                  SheetAction(
                    Icons.archive_outlined,
                    'Entfernen',
                    () => remove(a),
                    hint: 'Mit Einträgen wird sie nur archiviert',
                  ),
                ],
              ),
            ),
            (menu) => AreaTile(
              compact: compact,
              leading: IconBadge(
                a.icon,
                a.color,
                radius: compact ? 14 : 20,
                onPick: (icon, color) => ref.read(storeProvider).write([
                  ActivitiesCompanion(
                    id: Value(a.id),
                    icon: Value(icon),
                    color: Value(color),
                  ),
                ]),
              ),
              title: Text(a.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: compact ? 2 : 6,
                children: [
                  AmountLine(a, measures[a.id] ?? const []),
                  for (final g in goals[a.id] ?? const <Goal>[])
                    GoalBar(
                      g,
                      compact: compact,
                      title: g.name.isNotEmpty || g.tagId != null
                          ? ref.watch(goalNamesProvider).of(g)
                          : null,
                    ),
                ],
              ),
              trailing: a.archived
                  ? IconButton(
                      tooltip: 'Wiederherstellen',
                      icon: const Icon(Icons.unarchive_outlined),
                      onPressed: () => ref.read(storeProvider).write([
                        ActivitiesCompanion(
                          id: Value(a.id),
                          archived: const Value(false),
                        ),
                      ]),
                    )
                  : IconButton.filledTonal(
                      tooltip: 'Tracken',
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () => showTracking(context, activityId: a.id),
                    ),
              onTap: () => open(a),
              onLongPress: menu,
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: profileButton(context, ref),
        // Five buttons and the one of the profile leave little room.
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Activities'),
        ),
        actions: [
          IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(
                visualDensity: MediaQuery.sizeOf(context).width < 400
                    ? VisualDensity.compact
                    : null,
              ),
            ),
            child: Row(
              children: [
                foldered.newButton(context, ref),
                const CompactButton(AppArea.activities),
                const AmountButton(),
                IconButton(
                  tooltip: 'Verlauf',
                  icon: const Icon(Icons.bar_chart),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const HistoryPage(),
                    ),
                  ),
                ),
                if (_sorting || all.isNotEmpty)
                  SortButton(_sorting, (on) => setState(() => _sorting = on)),
              ],
            ),
          ),
        ],
      ),
      // Would cover handles.
      floatingActionButton: _sorting
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: 'Neue Activity',
              onPressed: () => newActivity(context),
              child: const Icon(Icons.add),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: all.isEmpty
              ? const EmptyHint(
                  Icons.bolt,
                  'Lege eine Activity an, zum Beispiel „Laufen“ mit Zeit und Distanz.',
                )
              : CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          if (_sorting)
                            foldered.sortable(
                              context,
                              ref,
                              tile,
                              compact: compact,
                            )
                          else
                            SliverList.list(
                              children: foldered.build(
                                context,
                                ref,
                                tile,
                                compact: compact,
                              ),
                            ),
                          if (!_sorting)
                            const SliverToBoxAdapter(child: WideGoals()),
                          RoutineSection(sorting: _sorting),
                          if (archived.isNotEmpty && !_sorting)
                            SliverToBoxAdapter(
                              child: ExpansionTile(
                                title: Text('Archiviert (${archived.length})'),
                                shape: const Border(),
                                children: archived.map(tile).toList(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Asks for a new activity and opens it for tracking.
Future<void> newActivity(BuildContext context) async {
  final id = await showSheet<String>(
    context,
    title: 'Neue Activity',
    builder: (_) => const _NewActivity(),
  );
  if (id != null && context.mounted) showTracking(context, activityId: id);
}

class _NewActivity extends ConsumerStatefulWidget {
  const _NewActivity();

  @override
  ConsumerState<_NewActivity> createState() => _NewActivityState();
}

class _NewActivityState extends ConsumerState<_NewActivity> {
  final _name = TextEditingController();
  final _chosen = <String>{};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_name.text.trim().isEmpty) return;
    final metrics = ref.read(metricsProvider).value ?? [];
    final chosen = metrics.where((m) => _chosen.contains(m.id)).toList();
    final id = await ref
        .read(trackingActions)
        .addActivity(
          _name.text.trim(),
          chosen.isEmpty ? metrics.where((m) => m.id == 'count') : chosen,
        );
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Name'),
        onSubmitted: (_) => _create(),
      ),
      const Text('Was wird gemessen? Ohne Auswahl zählt „Anzahl“.'),
      Wrap(
        spacing: 8,
        children: [
          for (final m in ref.watch(metricsProvider).value ?? <Metric>[])
            FilterChip(
              label: Text(m.name),
              selected: _chosen.contains(m.id),
              onSelected: (on) =>
                  setState(() => on ? _chosen.add(m.id) : _chosen.remove(m.id)),
            ),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('Eigene …'),
            onPressed: () async {
              final id = await editMetric(context, ref);
              if (id != null) setState(() => _chosen.add(id));
            },
          ),
        ],
      ),
      FilledButton(onPressed: _create, child: const Text('Anlegen')),
    ],
  );
}
