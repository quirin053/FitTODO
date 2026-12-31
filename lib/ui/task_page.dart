import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../core/repeat.dart';
import '../data/places.dart';
import '../data/providers.dart';
import '../data/recurrence.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import 'activity_page.dart';
import 'common.dart';
import 'fields.dart';
import 'gains.dart';
import 'goals.dart';
import 'markdown.dart';
import 'people.dart';
import 'places.dart';
import 'reminders.dart';
import 'repeat_sheet.dart';
import 'tags.dart';
import 'targets.dart';
import 'task_menu.dart';
import 'task_picker.dart';
import 'task_tile.dart';
import 'templates_page.dart';
import 'tracking_sheet.dart';
import 'when_picker.dart';

/// Opens the new task [id], which gets [onDrop] if it is left without a title
/// or thrown away.
Future<void> openDraft(
  BuildContext context,
  String id, {
  required String title,
  required VoidCallback onDrop,
}) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => _DraftPage(id, title, onDrop)),
);

class _DraftPage extends StatefulWidget {
  const _DraftPage(this.id, this.title, this.onDrop);

  final String id, title;
  final VoidCallback onDrop;

  @override
  State<_DraftPage> createState() => _DraftPageState();
}

class _DraftPageState extends State<_DraftPage> {
  /// Known here before it is saved.
  late final _title = TextEditingController(text: widget.title);
  bool _dropped = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    onPopInvokedWithResult: (popped, _) {
      if (popped && (_dropped || _title.text.trim().isEmpty)) widget.onDrop();
    },
    child: TaskPage(
      widget.id,
      draft: _title,
      onDrop: () {
        _dropped = true;
        Navigator.pop(context);
      },
    ),
  );
}

class TaskPage extends ConsumerWidget {
  const TaskPage(this.id, {super.key, this.draft, this.onDrop});

  final String id;

  /// Title of a task that is just being created.
  final TextEditingController? draft;
  final VoidCallback? onDrop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final task = tree.byId[id];
    if (task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyHint(
          Icons.search_off,
          'Diesen Task gibt es nicht mehr.',
        ),
      );
    }
    final actions = ref.watch(taskActions);
    final theme = Theme.of(context);
    Future<void> save(TasksCompanion c) => actions.update(task, c);
    final path = tree.pathOf(task).toList().reversed;

    return Scaffold(
      appBar: AppBar(
        title: path.isEmpty
            ? draft == null
                  ? null
                  : Text(task.isTemplate ? 'Neue Vorlage' : 'Neuer Task')
            : InkWell(
                onTap: () => openTask(context, path.last.id),
                child: Text(
                  path.map((p) => p.name).join(' › '),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
        actions: [
          if (draft != null) ...[
            TextButton(onPressed: onDrop, child: const Text('Verwerfen')),
            IconButton(
              tooltip: 'Fertig',
              icon: const Icon(Icons.check),
              onPressed: () => Navigator.pop(context),
            ),
          ],
          IconButton(
            tooltip: 'Aktionen',
            icon: const Icon(Icons.more_vert),
            onPressed: () => showTaskMenu(context, ref, task),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              if (task.isTemplate && path.isEmpty)
                AutoSaveField(
                  key: ValueKey('label-$id'),
                  value: task.label,
                  hint: 'Eigener Name der Vorlage',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                  onSave: (v) => save(TasksCompanion(label: Value(v.trim()))),
                ),
              Row(
                children: [
                  if (!task.isTemplate) TaskCheck(task),
                  Expanded(
                    child: AutoSaveField(
                      key: ValueKey('title-$id'),
                      value: task.title,
                      controller: draft,
                      autofocus: draft?.text.isEmpty ?? false,
                      hint: task.isTemplate && path.isEmpty
                          ? 'Titel, leer = jedes Mal eingeben'
                          : 'Titel',
                      style: theme.textTheme.headlineSmall,
                      onSave: (v) =>
                          save(TasksCompanion(title: Value(v.trim()))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: MarkdownField(
                    key: ValueKey('notes-$id'),
                    value: task.notes,
                    hint: 'Beschreibung (Markdown)',
                    onSave: (v) => save(TasksCompanion(notes: Value(v))),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (tree.listWithDefaults(id) case final list?)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.playlist_add_check),
                    title: Text('Gilt für neue Tasks in „${list.name}“'),
                    subtitle: Text(
                      [
                        if (tree.inside(list.id).length > 1)
                          'Auch in Unterlisten ohne eigene Vorgaben.',
                        'Was du beim Anlegen selbst angibst, geht vor.',
                      ].join(' '),
                    ),
                  ),
                )
              else if (tree.profileWithStandard(id) case final profile?)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.playlist_add_check),
                    title: Text(
                      tree.profiles.length == 1
                          ? 'Gilt für alle neuen Tasks'
                          : 'Gilt für alle neuen Tasks in „${profile.name}“',
                    ),
                    subtitle: Text(
                      [
                        if (profile.id == mainProfile &&
                            tree.profiles.length > 1)
                          'Auch in Profilen ohne eigenen Standard Task.',
                        'Listen mit eigenen Vorgaben und Vorlagen ersetzen '
                            'ihn. Was du beim Anlegen selbst angibst, geht '
                            'vor.',
                      ].join(' '),
                    ),
                  ),
                )
              else if (task.isTemplate && path.isEmpty)
                _Template(task),
              _Details(task),
              PeopleSection(task),
              _Subtasks(task),
              TargetsSection(task),
              if (!task.isTemplate) _Time(task),
              TaskGains(task, key: ValueKey('gains-$id')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.task);

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider);
    final actions = ref.watch(taskActions);
    final own = {for (final e in tree.entriesOf(task)) e.listId};
    final rule = task.rrule ?? tree.byId[task.templateId]?.rrule;
    final dates = [
      (
        Icons.play_arrow_outlined,
        'Beginn',
        task.start,
        (String? w) => TasksCompanion(start: Value(w)),
      ),
      (
        Icons.event_outlined,
        'Geplant ab',
        task.plannedStart,
        (String? w) => TasksCompanion(plannedStart: Value(w)),
      ),
      (
        Icons.event_available_outlined,
        'Geplant bis',
        task.plannedEnd,
        (String? w) => TasksCompanion(plannedEnd: Value(w)),
      ),
      (
        Icons.flag_outlined,
        'Fällig',
        task.due,
        (String? w) => TasksCompanion(due: Value(w)),
      ),
    ];
    Future<void> pick(
      String label,
      String? value,
      TasksCompanion Function(String?) set,
    ) async {
      final picked = await pickWhen(
        context,
        title: label,
        today: tree.today,
        value: value,
        relative: task.isTemplate,
      );
      if (picked != null) await actions.update(task, set(picked.when));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final (i, label) in priorityLabels.indexed)
                  ButtonSegment(value: i, label: Text(label)),
              ],
              selected: {task.priority},
              onSelectionChanged: (s) => actions.update(
                task,
                TasksCompanion(priority: Value(s.single)),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (icon, label, value, set) in dates)
                  InputChip(
                    avatar: Icon(icon, size: 18),
                    label: Text(
                      value == null
                          ? label
                          : '$label: ${whenLabel(value, tree.today)}',
                    ),
                    selected: value != null,
                    showCheckmark: false,
                    onPressed: () => pick(label, value, set),
                    onDeleted: value == null
                        ? null
                        : () => actions.update(task, set(null)),
                  ),
                for (final l in tree.lists.where((l) => own.contains(l.id)))
                  InputChip(
                    avatar: Icon(Icons.circle, size: 12, color: Color(l.color)),
                    label: Text(l.name),
                    onPressed: () => pickLists(context, ref, task),
                  ),
                InputChip(
                  avatar: const Icon(Icons.timelapse, size: 18),
                  label: Text(
                    task.estimate == null
                        ? 'Dauer'
                        : 'Dauer: ${durationLabel(task.estimate!)}',
                  ),
                  selected: task.estimate != null,
                  showCheckmark: false,
                  onPressed: () async {
                    final text = await askText(
                      context,
                      'Erwartete Dauer in Minuten',
                      initial: task.estimate == null
                          ? ''
                          : formatNumber(task.estimate! / 60),
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    );
                    final minutes = parseNumber(text ?? '');
                    if (minutes == null) return;
                    await actions.update(
                      task,
                      TasksCompanion(
                        estimate: Value(
                          minutes <= 0 ? null : (minutes * 60).round(),
                        ),
                      ),
                    );
                  },
                  onDeleted: task.estimate == null
                      ? null
                      : () => actions.update(
                          task,
                          const TasksCompanion(estimate: Value(null)),
                        ),
                ),
                // The first one is in the title bar.
                for (final p in tree.parentsOf(task).skip(1))
                  InputChip(
                    avatar: const Icon(
                      Icons.subdirectory_arrow_right,
                      size: 18,
                    ),
                    label: Text(p.name),
                    onPressed: () => openTask(context, p.id),
                    onDeleted: () async {
                      final change = await actions.setParents(task, [
                        for (final x in tree.parentsOf(task))
                          if (x.id != p.id) x,
                      ]);
                      if (context.mounted) {
                        showUndo(context, 'Nicht mehr Teil davon', change);
                      }
                    },
                  ),
                if (tree.parentOf(task) != null && !task.isTemplate)
                  FilterChip(
                    label: const Text('In Listen zeigen'),
                    selected: task.listed,
                    onSelected: (on) =>
                        actions.update(task, TasksCompanion(listed: Value(on))),
                  ),
                if (tree.parentOf(task) == null && !tree.isDefaults(task.id))
                  InputChip(
                    avatar: const Icon(Icons.repeat, size: 18),
                    label: Text(
                      rule == null ? 'Wiederholen' : Repeat.parse(rule).label,
                    ),
                    selected: rule != null,
                    showCheckmark: false,
                    onPressed: () => editRepeat(context, ref, task),
                  ),
                for (final r in tree.remindersOf(task))
                  InputChip(
                    avatar: const Icon(Icons.notifications_outlined, size: 18),
                    label: Text(reminderLabel(r, tree.today)),
                    selected: true,
                    showCheckmark: false,
                    onPressed: () => editReminder(context, ref, r),
                    onDeleted: () async {
                      final change = await ref.read(storeProvider).write([
                        RemindersCompanion(
                          id: Value(r.id),
                          deleted: const Value(true),
                        ),
                      ]);
                      if (context.mounted) {
                        showUndo(context, 'Erinnerung entfernt', change);
                      }
                    },
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_alert_outlined, size: 18),
                  label: const Text('Erinnern'),
                  onPressed: () => addReminder(context, ref, task),
                ),
                for (final (t, place) in ref.watch(placesOfProvider(task.id)))
                  if (t.passOn == task.isTemplate)
                    InputChip(
                      avatar: const Icon(Icons.place_outlined, size: 18),
                      label: Text(t.describe(place)),
                      selected: true,
                      showCheckmark: false,
                      onPressed: () => editPlaceOf(context, ref, task, old: t),
                      onDeleted: () => removePlaceOf(context, ref, t),
                    ),
                ActionChip(
                  avatar: const Icon(Icons.add_location_alt_outlined, size: 18),
                  label: const Text('Ort'),
                  onPressed: () => editPlaceOf(context, ref, task),
                ),
                if (own.isEmpty)
                  ActionChip(
                    avatar: const Icon(Icons.folder_outlined, size: 18),
                    label: const Text('Liste'),
                    onPressed: () => pickLists(context, ref, task),
                  ),
                ...tagChips(context, ref, task.id),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// What the template does next.
class _Template extends ConsumerWidget {
  const _Template(this.task);

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(nextProvider(task.id)).value;
    final today = ref.watch(todayProvider);
    final tree = ref.watch(treeProvider);
    final outdated = ref.watch(outdatedProvider(task.id)).value ?? const [];
    final log = ref.watch(triggersProvider(task.id)).value ?? <TriggerLog>[];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.copy_all_outlined),
              title: const Text('Vorlage'),
              subtitle: const Text('Termine zählen ab dem Tag des Auslösens'),
              trailing: FilledButton.tonal(
                onPressed: () => trigger(context, ref, task),
                child: const Text('Auslösen'),
              ),
            ),
            if (next != null)
              ListTile(
                leading: const Icon(Icons.arrow_forward),
                title: Text('Nächstes Mal: ${whenLabel(next, today)}'),
                trailing: TextButton(
                  onPressed: () async {
                    final change = await ref.read(recurrence).skip(task, next);
                    if (context.mounted) {
                      showUndo(context, 'Vorkommen übersprungen', change);
                    }
                  },
                  child: const Text('Überspringen'),
                ),
              ),
            TemplateTriggers(task),
            if (ref.watch(streakProvider(task.id)).value case final s?
                when s.best > 0)
              ListTile(title: StreakLabel('Serie ${s.now} · beste ${s.best}')),
            if (outdated.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.published_with_changes),
                title: const Text('Offene Tasks auch ändern?'),
                subtitle: const Text(
                  'Sie haben noch den alten Stand der Vorlage',
                ),
                trailing: FilledButton.tonal(
                  onPressed: () async {
                    final change = await ref
                        .read(storeProvider)
                        .writeRows(outdated);
                    if (context.mounted) {
                      showUndo(context, 'Offene Tasks angepasst', change);
                    }
                  },
                  child: const Text('Anpassen'),
                ),
              ),
            if (log.isNotEmpty)
              ExpansionTile(
                leading: const Icon(Icons.history),
                title: const Text('Auslöse-Protokoll'),
                shape: const Border(),
                children: [
                  for (final l in log)
                    ListTile(
                      dense: true,
                      title: Text(
                        DateFormat(
                          'E, d.M.yyyy HH:mm',
                          'de',
                        ).format(DateTime.fromMillisecondsSinceEpoch(l.at)),
                      ),
                      subtitle: Text(
                        '${l.source.label} · '
                        '${ref.watch(deviceNameProvider(l.device))}',
                      ),
                      onTap: tree.byId[l.taskId] == null
                          ? null
                          : () => openTask(context, l.taskId),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Subtasks extends ConsumerStatefulWidget {
  const _Subtasks(this.task);

  final Task task;

  @override
  ConsumerState<_Subtasks> createState() => _SubtasksState();
}

class _SubtasksState extends ConsumerState<_Subtasks> {
  final _controller = TextEditingController(), _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add(String title) async {
    _controller.clear();
    _focus.requestFocus();
    if (title.trim().isEmpty) return;
    await ref
        .read(taskActions)
        .add(
          TasksCompanion(
            title: Value(title.trim()),
            parentId: Value(widget.task.id),
            isTemplate: Value(widget.task.isTemplate),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final children = ref.watch(treeProvider).childrenOf(task);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Subtasks'),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (from, to) {
            final rest = [...children]..removeAt(from);
            ref
                .read(taskActions)
                .reorder(
                  children[from],
                  before: to == 0 ? null : rest[to - 1].sort,
                  after: to == rest.length ? null : rest[to].sort,
                );
          },
          children: [
            for (final (i, c) in children.indexed)
              Padding(
                key: ValueKey(c.id),
                padding: const EdgeInsets.only(bottom: 6),
                child: TaskTile(
                  c,
                  inParent: true,
                  handle: ReorderableDragStartListener(
                    index: i,
                    child: const Icon(Icons.drag_indicator, size: 20),
                  ),
                ),
              ),
          ],
        ),
        TextField(
          controller: _controller,
          focusNode: _focus,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Subtask hinzufügen',
            prefixIcon: const Icon(Icons.add),
            suffixIcon: task.isTemplate
                ? null
                : IconButton(
                    tooltip: 'Aus vorhandenen Tasks wählen',
                    icon: const Icon(Icons.playlist_add),
                    onPressed: () => addExistingParts(context, ref, task),
                  ),
          ),
          onSubmitted: _add,
        ),
      ],
    );
  }
}

/// Time spent on the task and everything tracked from it.
class _Time extends ConsumerWidget {
  const _Time(this.task);

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries =
        ref.watch(trackedProvider((activityId: null, taskId: task.id))).value ??
        [];
    final times = {
      for (final m in ref.watch(metricsProvider).value ?? <Metric>[])
        if (m.dimension == Dimension.time) m.id,
    };
    final total = [
      for (final t in entries)
        for (final MapEntry(:key, :value) in t.values.entries)
          if (times.contains(key)) value,
    ].fold(0.0, (a, b) => a + b);
    return Column(
      children: [
        SectionTitle(
          [
            total == 0 ? 'Erfasst' : 'Erfasst: ${formatDuration(total)}',
            if (task.estimate case final s?) 'von ${durationLabel(s)}',
          ].join(' '),
          trailing: TextButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Zeit erfassen'),
            onPressed: () => showTracking(context, taskId: task.id),
          ),
        ),
        if (entries.isNotEmpty) Card(child: EntryList(entries, const [])),
      ],
    );
  }
}
