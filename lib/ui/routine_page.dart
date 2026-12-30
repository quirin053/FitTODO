import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/routine.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/routines.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../platform/system.dart';
import 'codes.dart';
import 'common.dart';
import 'fields.dart';
import 'icons.dart';
import 'nfc.dart';
import 'profiles.dart';
import 'sorting.dart';
import 'training_page.dart';

/// Usual times to start from, all of them can be changed afterwards.
enum Preset {
  circuit('Zirkel', 'Reihum, 40 s Arbeit und 20 s Pause', rounds: 3),
  tabata('Tabata', '8 × 20 s mit 10 s Pause', rounds: 8, seconds: 20, rest: 10),
  strength(
    'Sätze',
    'Je 3 Sätze ohne Uhr, danach 90 s Pause',
    sets: 3,
    seconds: null,
    rest: 90,
  ),
  pomodoro(
    'Pomodoro',
    '4 × 25 min mit 5 min Pause',
    rounds: 4,
    seconds: 1500,
    rest: 300,
  );

  const Preset(
    this.label,
    this.hint, {
    this.rounds = 1,
    this.sets = 1,
    this.seconds = 40,
    this.rest = 20,
  });

  final String label, hint;
  final int rounds, sets, rest;
  final int? seconds;
}

/// "Kniebeugen, Plank · 3 Runden · 9 min".
String describeRoutine(WidgetRef ref, Routine r) {
  final steps = ref.watch(routineStepsProvider).value?[r.id] ?? const [];
  final names = _names(ref), plan = ref.read(routineActions).planFor(r);
  return [
    steps.isEmpty
        ? 'Noch keine Schritte'
        : {for (final s in steps) _nameOf(names, s.activityId)}.join(', '),
    if (r.rounds > 1) '${r.rounds} Runden',
    if (plan.isNotEmpty) _length(plan),
  ].join(' · ');
}

/// "9 min", or "ab 3 min" if parts of it end by hand.
String _length(List<Phase> plan) =>
    '${plan.any((p) => p.seconds == null) ? 'ab ' : ''}'
    '${shortTime(lengthOf(plan))}';

Map<String, String> _names(WidgetRef ref) => {
  for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
    a.id: a.name,
};

String _nameOf(Map<String, String> names, String? activity) =>
    activity == null ? 'Nur Zeit' : names[activity] ?? 'Gelöschte Activity';

void openRoutine(BuildContext context, String id) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => RoutinePage(id)),
);

/// Asks for a new routine and opens it. [first] is already chosen.
Future<void> newRoutine(BuildContext context, {String? first}) async {
  final id = await showSheet<String>(
    context,
    title: 'Neue Routine',
    builder: (_) => _NewRoutine(first),
  );
  if (id != null && context.mounted) openRoutine(context, id);
}

/// Lets a task or a person choose what to start.
Future<void> pickRoutine(
  BuildContext context,
  WidgetRef ref, {
  String? taskId,
}) => showSheet<void>(
  context,
  title: 'Routine starten',
  builder: (_) => Column(
    children: [
      for (final r in ref.read(ownRoutinesProvider))
        SheetAction(
          appIcons[r.icon] ?? Icons.loop,
          r.name,
          () => startRoutine(context, ref, r, taskId: taskId),
          hint: describeRoutine(ref, r),
        ),
      SheetAction(Icons.add, 'Neue Routine …', () => newRoutine(context)),
    ],
  ),
);

class _NewRoutine extends ConsumerStatefulWidget {
  const _NewRoutine(this.first);

  final String? first;

  @override
  ConsumerState<_NewRoutine> createState() => _NewRoutineState();
}

class _NewRoutineState extends ConsumerState<_NewRoutine> {
  final _name = TextEditingController();
  late final _chosen = [?widget.first];
  var _preset = Preset.circuit;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim(), names = _names(ref);
    final id = await ref
        .read(routineActions)
        .add(
          name.isNotEmpty
              ? name
              : [
                  _preset.label,
                  if (_chosen.length == 1) names[_chosen.single],
                ].join(' '),
          _chosen.isEmpty ? [null] : _chosen,
          rounds: _preset.rounds,
          sets: _preset.sets,
          seconds: _preset.seconds,
          rest: _preset.rest,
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
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final p in Preset.values)
            ChoiceChip(
              label: Text(p.label),
              selected: p == _preset,
              onSelected: (_) => setState(() => _preset = p),
            ),
        ],
      ),
      Text('${_preset.hint}. Alles lässt sich danach ändern.'),
      const Text(
        'Activities in der Reihenfolge, in der du sie antippst. Ohne Auswahl '
        'zählt nur die Zeit, zum Beispiel für einen Task.',
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final a in ref.watch(ownActivitiesProvider))
            if (!a.archived)
              FilterChip(
                label: Text(
                  _chosen.contains(a.id)
                      ? '${_chosen.indexOf(a.id) + 1}. ${a.name}'
                      : a.name,
                ),
                selected: _chosen.contains(a.id),
                onSelected: (on) => setState(
                  () => on ? _chosen.add(a.id) : _chosen.remove(a.id),
                ),
              ),
        ],
      ),
      FilledButton(onPressed: _create, child: const Text('Anlegen')),
    ],
  );
}

/// All routines of the profile, below the activities. A sliver.
class RoutineSection extends ConsumerWidget {
  const RoutineSection({super.key, this.sorting = false});

  /// Every routine has a handle.
  final bool sorting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(ownRoutinesProvider);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SectionTitle(
            'Routinen',
            trailing: TextButton.icon(
              onPressed: () => newRoutine(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Routine'),
            ),
          ),
        ),
        if (sorting)
          SortableSliver(
            routines,
            _RoutineTile.new,
            id: (r) => r.id,
            sort: (r) => r.sort,
            place: (id, sort) =>
                RoutinesCompanion(id: Value(id), sort: Value(sort)),
          )
        else
          SliverList.list(
            children: [for (final r in routines) _RoutineTile(r)],
          ),
      ],
    );
  }
}

/// A swipe to the right starts, one to the left deletes.
class _RoutineTile extends ConsumerWidget {
  const _RoutineTile(this.routine);

  final Routine routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = routine;
    final compact = ref.watch(compactProvider(AppArea.activities));
    void start() => startRoutine(context, ref, r);
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 4 : 8),
      child: Dismissible(
        key: ValueKey('swipe-${r.id}'),
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(Icons.play_arrow),
        ),
        secondaryBackground: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete_outline),
        ),
        confirmDismiss: (direction) async {
          direction == DismissDirection.startToEnd
              ? start()
              : await _remove(context, ref, r);
          return false;
        },
        child: Card(
          child: HoldAction(
            () => showSheet<void>(
              context,
              title: r.name,
              builder: (_) => Column(
                children: [
                  SheetAction(Icons.play_arrow, 'Starten', start),
                  SheetAction(
                    Icons.tune,
                    'Bearbeiten',
                    () => openRoutine(context, r.id),
                  ),
                  SheetAction(Icons.content_copy, 'Duplizieren', () async {
                    final change = await ref.read(routineActions).duplicate(r);
                    if (context.mounted) {
                      showUndo(context, 'Dupliziert', change);
                    }
                  }),
                  ...shareWithProfiles(
                    context,
                    ref,
                    r.profiles,
                    (p) => RoutinesCompanion(id: Value(r.id), profiles: p),
                  ),
                  SheetAction(
                    Icons.delete_outline,
                    'Löschen',
                    () => _remove(context, ref, r),
                    hint: 'Einträge bleiben erhalten',
                  ),
                ],
              ),
            ),
            (menu) => AreaTile(
              compact: compact,
              leading: IconBadge(
                r.icon,
                r.color,
                radius: compact ? 14 : 20,
                onPick: (icon, color) => ref.read(storeProvider).write([
                  RoutinesCompanion(
                    id: Value(r.id),
                    icon: Value(icon),
                    color: Value(color),
                  ),
                ]),
              ),
              title: Text(r.name),
              subtitle: Text(describeRoutine(ref, r)),
              trailing: IconButton.filledTonal(
                tooltip: 'Starten',
                icon: const Icon(Icons.play_arrow),
                onPressed: start,
              ),
              onTap: () => openRoutine(context, r.id),
              onLongPress: menu,
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _remove(BuildContext context, WidgetRef ref, Routine r) async {
  final change = await ref.read(routineActions).remove(r);
  if (context.mounted) showUndo(context, 'Routine gelöscht', change);
}

/// Steps, rounds and breaks of a routine.
class RoutinePage extends ConsumerWidget {
  const RoutinePage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = (ref.watch(routinesProvider).value ?? <Routine>[])
        .where((r) => r.id == id)
        .firstOrNull;
    if (r == null) return const Scaffold();
    final steps =
        ref.watch(routineStepsProvider).value?[id] ?? const <RoutineStep>[];
    final store = ref.watch(storeProvider), names = _names(ref);
    final plan = ref.read(routineActions).planFor(r);
    void save(RoutinesCompanion c) => store.write([c.copyWith(id: Value(id))]);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isAndroid)
            IconButton(
              tooltip: 'NFC-Tag beschreiben',
              icon: const Icon(Icons.nfc),
              onPressed: () => writeTag(
                context,
                '$appScheme://routine/$id',
                'startet er „${r.name}“',
              ),
            ),
          if (isAndroid)
            IconButton(
              tooltip: 'QR- und Barcodes',
              icon: const Icon(Icons.qr_code_2),
              onPressed: () =>
                  showCodes(context, 'routine/$id', 'startest du „${r.name}“'),
            ),
          IconButton(
            tooltip: 'Löschen',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              _remove(context, ref, r);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => startRoutine(context, ref, r),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Starten'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              Row(
                spacing: 12,
                children: [
                  IconBadge(
                    r.icon,
                    r.color,
                    onPick: (icon, color) => save(
                      RoutinesCompanion(icon: Value(icon), color: Value(color)),
                    ),
                  ),
                  Expanded(
                    child: AutoSaveField(
                      value: r.name,
                      hint: 'Name',
                      style: Theme.of(context).textTheme.headlineSmall,
                      onSave: (v) =>
                          save(RoutinesCompanion(name: Value(v.trim()))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    _CountTile(
                      'Runden',
                      r.rounds,
                      (n) => save(RoutinesCompanion(rounds: Value(n))),
                    ),
                    _TimeTile(
                      'Vorlauf',
                      r.lead,
                      (s) => save(RoutinesCompanion(lead: Value(s))),
                    ),
                    _TimeTile(
                      'Pause zwischen Runden',
                      r.roundRest,
                      (s) => save(RoutinesCompanion(roundRest: Value(s))),
                      none: 'Wie nach dem letzten Schritt',
                      onCleared: () =>
                          save(const RoutinesCompanion(roundRest: Value(null))),
                    ),
                    if (plan.isNotEmpty)
                      ListTile(
                        title: const Text('Dauer'),
                        trailing: Text(
                          _length(plan),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                  ],
                ),
              ),
              SectionTitle(
                'Ablauf',
                trailing: TextButton.icon(
                  onPressed: () => _addStep(context, ref, steps),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Schritt'),
                ),
              ),
              if (steps.isEmpty)
                const EmptyHint(Icons.loop, 'Füge die erste Activity hinzu.'),
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (from, to) {
                  final order = [...steps]
                    ..removeAt(from)
                    ..insert(to, steps[from]);
                  store.write([
                    for (final (i, s) in order.indexed)
                      RoutineStepsCompanion(
                        id: Value(s.id),
                        sort: Value(i.toDouble()),
                      ),
                  ]);
                },
                children: [
                  for (final (i, s) in steps.indexed)
                    Dismissible(
                      key: ValueKey(s.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete_outline),
                      ),
                      confirmDismiss: (_) async {
                        await _removeStep(context, ref, s);
                        return false;
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: ReorderableDragStartListener(
                            index: i,
                            child: const Icon(Icons.drag_indicator),
                          ),
                          title: Text(_nameOf(names, s.activityId)),
                          subtitle: Text(
                            [
                              [
                                if (s.sets > 1) '${s.sets} ×',
                                if (s.seconds case final seconds?)
                                  shortTime(seconds)
                                else
                                  'bis du weitertippst',
                              ].join(' '),
                              if (s.rest > 0) '${shortTime(s.rest)} Pause',
                            ].join(' · '),
                          ),
                          onTap: () => _editStep(
                            context,
                            _nameOf(names, s.activityId),
                            s,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A new step is timed like the one before.
  Future<void> _addStep(
    BuildContext context,
    WidgetRef ref,
    List<RoutineStep> steps,
  ) {
    final last = steps.lastOrNull;
    Future<void> add(String? activity) => ref.read(storeProvider).write([
      RoutineStepsCompanion(
        id: Value(newId()),
        routineId: Value(id),
        activityId: Value(activity),
        sets: Value(last?.sets ?? 1),
        seconds: Value(last == null ? 40 : last.seconds),
        rest: Value(last?.rest ?? 20),
        sort: Value((last?.sort ?? 0) + 1),
      ),
    ]);
    return showSheet<void>(
      context,
      title: 'Schritt hinzufügen',
      builder: (_) => Column(
        children: [
          for (final a in ref.read(ownActivitiesProvider))
            if (!a.archived)
              SheetAction(
                appIcons[a.icon] ?? Icons.bolt,
                a.name,
                () => add(a.id),
              ),
          SheetAction(
            Icons.schedule,
            'Nur Zeit',
            () => add(null),
            hint: 'Zählt für den Task, für den die Routine startet',
          ),
        ],
      ),
    );
  }

  Future<void> _removeStep(
    BuildContext context,
    WidgetRef ref,
    RoutineStep s,
  ) async {
    final change = await ref.read(storeProvider).write([
      RoutineStepsCompanion(id: Value(s.id), deleted: const Value(true)),
    ]);
    if (context.mounted) showUndo(context, 'Schritt entfernt', change);
  }

  Future<void> _editStep(
    BuildContext context,
    String title,
    RoutineStep step,
  ) => showSheet<void>(
    context,
    title: title,
    builder: (sheet) => Consumer(
      builder: (_, ref, _) {
        final s =
            (ref.watch(routineStepsProvider).value?[id] ?? <RoutineStep>[])
                .where((s) => s.id == step.id)
                .firstOrNull ??
            step;
        void save(RoutineStepsCompanion c) =>
            ref.read(storeProvider).write([c.copyWith(id: Value(s.id))]);
        return Column(
          children: [
            _CountTile(
              'Sätze hintereinander',
              s.sets,
              (n) => save(RoutineStepsCompanion(sets: Value(n))),
            ),
            SwitchListTile(
              title: const Text('Auf Zeit'),
              subtitle: const Text('Sonst geht es mit „Weiter“ voran'),
              value: s.seconds != null,
              onChanged: (on) =>
                  save(RoutineStepsCompanion(seconds: Value(on ? 40 : null))),
            ),
            if (s.seconds != null)
              _TimeTile('Arbeit', s.seconds, (v) {
                if (v > 0) save(RoutineStepsCompanion(seconds: Value(v)));
              }),
            _TimeTile(
              'Pause danach',
              s.rest,
              (v) => save(RoutineStepsCompanion(rest: Value(v))),
            ),
            SheetAction(
              Icons.delete_outline,
              'Entfernen',
              () => _removeStep(context, ref, s),
            ),
          ],
        );
      },
    ),
  );
}

/// A number from one on. A tap on it asks for another.
class _CountTile extends StatelessWidget {
  const _CountTile(this.title, this.value, this.onChanged);

  final String title;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: '$title weniger',
          icon: const Icon(Icons.remove),
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
        ),
        Text('$value', style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          tooltip: '$title mehr',
          icon: const Icon(Icons.add),
          onPressed: value < maxRepeats ? () => onChanged(value + 1) : null,
        ),
      ],
    ),
    onTap: () async {
      final text = await askText(
        context,
        title,
        initial: '$value',
        keyboard: TextInputType.number,
      );
      final n = int.tryParse(text?.trim() ?? '');
      if (n != null && n > 0) onChanged(n.clamp(1, maxRepeats));
    },
  );
}

class _TimeTile extends StatelessWidget {
  const _TimeTile(
    this.title,
    this.value,
    this.onChanged, {
    this.none = 'Keine',
    this.onCleared,
  });

  final String title, none;
  final int? value;
  final ValueChanged<int> onChanged;
  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: value == null ? Text(none) : null,
    trailing: value == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value == 0 ? 'Keine' : shortTime(value!),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (onCleared != null)
                IconButton(
                  tooltip: none,
                  icon: const Icon(Icons.close),
                  onPressed: onCleared,
                ),
            ],
          ),
    onTap: () async {
      final seconds = await askTime(context, title, value);
      if (seconds != null) onChanged(seconds);
    },
  );
}
