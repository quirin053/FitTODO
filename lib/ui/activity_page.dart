import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/derived.dart';
import '../core/routine.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/importer.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../platform/system.dart';
import 'codes.dart';
import 'common.dart';
import 'fields.dart';
import 'gains.dart';
import 'goals.dart';
import 'history.dart';
import 'icons.dart';
import 'markdown.dart';
import 'nfc.dart';
import 'prompts.dart';
import 'stats_page.dart';
import 'tags.dart';
import 'tracking_sheet.dart';
import 'training_page.dart';

/// Setup and history of an activity.
class ActivityPage extends ConsumerWidget {
  const ActivityPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = (ref.watch(activitiesProvider).value ?? [])
        .where((a) => a.id == id)
        .firstOrNull;
    if (activity == null) return const Scaffold();
    final store = ref.watch(storeProvider);
    final measures = ref.watch(measuresProvider)[id] ?? const <Measure>[];
    final derived = DerivedMeasure.all(measures);
    void save(ActivitiesCompanion c) =>
        store.write([c.copyWith(id: Value(id))]);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isAndroid)
            IconButton(
              tooltip: 'NFC-Tag beschreiben',
              icon: const Icon(Icons.nfc),
              onPressed: () => writeTag(
                context,
                '$appScheme://track/$id',
                'öffnet er „${activity.name}“ im Tracking-Fenster',
              ),
            ),
          if (isAndroid)
            IconButton(
              tooltip: 'QR- und Barcodes',
              icon: const Icon(Icons.qr_code_2),
              onPressed: () => showCodes(
                context,
                'track/$id',
                'trackst du „${activity.name}“',
              ),
            ),
          IconButton(
            tooltip: 'Nachtragen',
            icon: const Icon(Icons.edit_calendar_outlined),
            onPressed: () => editEntry(context, ref, activityId: id),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTracking(context, activityId: id),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Tracken'),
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
                    activity.icon,
                    activity.color,
                    onPick: (icon, color) => save(
                      ActivitiesCompanion(
                        icon: Value(icon),
                        color: Value(color),
                      ),
                    ),
                  ),
                  Expanded(
                    child: AutoSaveField(
                      value: activity.name,
                      hint: 'Name',
                      style: Theme.of(context).textTheme.headlineSmall,
                      onSave: (v) =>
                          save(ActivitiesCompanion(name: Value(v.trim()))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: MarkdownField(
                    value: activity.notes,
                    hint: 'Notizen (Markdown)',
                    onSave: (v) => save(ActivitiesCompanion(notes: Value(v))),
                  ),
                ),
              ),
              SectionTitle(
                'Metriken',
                trailing: TextButton.icon(
                  onPressed: () => _addMetric(context, ref, measures),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Metrik'),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    for (final m in measures)
                      HoldAction(
                        () => editMetric(context, ref, m.metric),
                        (menu) => ListTile(
                          title: Text(m.title),
                          subtitle: Text(
                            [
                              if (m.isTime)
                                m.mode == TimeMode.timer ? 'Timer' : 'Stoppuhr',
                              if (m.answers case final answers?)
                                answers.labels.join(' · ')
                              else
                                'Tasten ${m.steps.map((s) => '+${formatNumber(s)}').join(' ')}',
                              if (m.setup?.raise case final raise?)
                                'Steigern um ${m.format(raise)}',
                            ].join(' · '),
                          ),
                          onTap: () => _editMeasure(context, ref, m),
                          onLongPress: menu,
                        ),
                      ),
                  ],
                ),
              ),
              if (derived.isNotEmpty) ...[
                const SectionTitle('Berechnet'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in derived)
                      FilterChip(
                        label: Text(m.title),
                        selected: activity.shows(m.derived),
                        onSelected: (on) => save(
                          ActivitiesCompanion(
                            derived: Value(
                              [
                                for (final d in Derived.values)
                                  if (d == m.derived ? on : activity.shows(d))
                                    d.name,
                              ].join(' '),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SectionTitle('Tags'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: tagChips(context, ref, id),
              ),
              if (ref.watch(treeProvider).tagsOn(id).isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Text(
                    'Zum Beispiel Fächer. Beim Tracken wählst du eines aus, '
                    'und der Verlauf zeigt sie einzeln.',
                  ),
                ),
              ActivityGains(id, measures),
              GoalSection(activity),
              PromptSection(id, measures),
              SectionTitle(
                'Verlauf',
                trailing: Wrap(
                  children: [
                    for (final t in const [StatsTab.year, StatsTab.pairing])
                      IconButton(
                        tooltip: t.title,
                        icon: Icon(t.icon),
                        onPressed: () =>
                            openStats(context, tab: t, activityId: id),
                      ),
                  ],
                ),
              ),
              HistorySection(id),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addMetric(
    BuildContext context,
    WidgetRef ref,
    List<Measure> used,
  ) async {
    Future<void> add(Metric m) => ref.read(storeProvider).write([
      TrackingActions.setup(id, m, used.length.toDouble()),
    ]);
    await showSheet<void>(
      context,
      title: 'Metrik hinzufügen',
      builder: (_) => Column(
        children: [
          for (final m in ref.read(metricsProvider).value ?? <Metric>[])
            if (!used.any((u) => u.id == m.id))
              SheetAction(Icons.straighten, m.name, () => add(m)),
          SheetAction(Icons.add, 'Eigene Metrik …', () async {
            final created = await editMetric(context, ref);
            if (created == null) return;
            final db = ref.read(storeProvider).db;
            await add(
              await (db.select(
                db.metrics,
              )..where((m) => m.id.equals(created))).getSingle(),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _editMeasure(BuildContext context, WidgetRef ref, Measure m) {
    final store = ref.read(storeProvider), setup = m.setup!;
    void save(ActivityMetricsCompanion c) =>
        store.write([c.copyWith(id: Value(setup.id))]);
    var unit = m.unit, mode = m.mode, overflow = m.overflow;
    final effort = effortOf(
      m,
      ref.read(measuresProvider)[id] ?? const <Measure>[],
    );
    void changeMetric() => editMetric(context, ref, m.metric);
    return showSheet<void>(
      context,
      title: m.name,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (m.dimension.units.isNotEmpty)
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  for (final u in m.dimension.units.keys)
                    ButtonSegment(value: u, label: Text(u)),
                ],
                selected: {unit},
                onSelectionChanged: (s) {
                  setState(() => unit = s.single);
                  save(ActivityMetricsCompanion(unit: Value(unit)));
                },
              ),
            if (m.isTime) ...[
              SegmentedButton<TimeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: TimeMode.stopwatch,
                    label: Text('Stoppuhr'),
                  ),
                  ButtonSegment(value: TimeMode.timer, label: Text('Timer')),
                ],
                selected: {mode},
                onSelectionChanged: (s) {
                  setState(() => mode = s.single);
                  save(ActivityMetricsCompanion(mode: Value(mode)));
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Timer läuft über null weiter'),
                value: overflow,
                onChanged: (v) {
                  setState(() => overflow = v);
                  save(ActivityMetricsCompanion(overflow: Value(v)));
                },
              ),
            ],
            if (!m.isTime) _SetFields(id),
            if (m.answers == null && !m.isTime) _RaiseFields(m, effort, save),
            if (m.answers == null)
              TextFormField(
                initialValue: setup.steps,
                decoration: InputDecoration(
                  labelText: 'Schnelltasten in $unit, mit Leerzeichen getrennt',
                ),
                onChanged: (v) =>
                    save(ActivityMetricsCompanion(steps: Value(v.trim()))),
              )
            else
              TextButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Antworten ändern'),
                onPressed: () {
                  Navigator.pop(sheet);
                  changeMetric();
                },
              ),
            TextButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: const Text('Von dieser Activity entfernen'),
              onPressed: () async {
                Navigator.pop(sheet);
                final change = await store.write([
                  ActivityMetricsCompanion(
                    id: Value(setup.id),
                    deleted: const Value(true),
                  ),
                ]);
                if (context.mounted) {
                  showUndo(context, 'Metrik entfernt', change);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether the activity [id] is tracked in sets, and the break between them.
class _SetFields extends ConsumerWidget {
  const _SetFields(this.id);

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = (ref.watch(activitiesProvider).value ?? [])
        .where((a) => a.id == id)
        .firstOrNull;
    if (activity == null) return const SizedBox();
    final sets = usesSets(
      activity,
      ref.watch(measuresProvider)[id] ?? const [],
    );
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('In Sätzen tracken'),
          subtitle: const Text('Gilt für die ganze Activity'),
          value: sets,
          onChanged: (v) => ref.read(storeProvider).write([
            ActivitiesCompanion(id: Value(id), useSets: Value(v)),
          ]),
        ),
        if (sets)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Satzpause'),
            subtitle: const Text(
              'Läuft nach „Satz fertig“ und meldet ihr Ende',
            ),
            trailing: Text(switch (activity.rest) {
              final rest? => shortTime(rest),
              null => 'Keine',
            }),
            onTap: () => editRest(context, ref, activity),
          ),
      ],
    );
  }
}

/// When the tracking window suggests more than last time.
class _RaiseFields extends StatelessWidget {
  const _RaiseFields(this.measure, this.effort, this.save);

  /// [effort] tells how full a set was, such as the repetitions with a weight.
  final Measure measure, effort;
  final void Function(ActivityMetricsCompanion) save;

  @override
  Widget build(BuildContext context) {
    final m = measure, setup = m.setup!;
    Widget field(
      String label,
      String unit,
      double? value,
      void Function(double?) onChanged, {
      bool signed = false,
    }) => Expanded(
      child: TextFormField(
        initialValue: value == null ? '' : formatNumber(value),
        inputFormatters: signed ? signedInput : numberInput,
        keyboardType: TextInputType.numberWithOptions(
          decimal: true,
          signed: signed,
        ),
        decoration: InputDecoration(labelText: label, suffixText: unit),
        onChanged: (v) => onChanged(parseNumber(v)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          'Steigerung vorschlagen',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Row(
          spacing: 8,
          children: [
            field(
              'Steigern um',
              m.unit,
              setup.raise == null ? null : m.toShown(setup.raise!),
              (v) => save(
                ActivityMetricsCompanion(
                  raise: Value(v == null || v == 0 ? null : m.toBase(v)),
                ),
              ),
              signed: true,
            ),
            field(
              'Nach Sätzen',
              '',
              setup.raiseSets.toDouble(),
              (v) => save(
                ActivityMetricsCompanion(raiseSets: Value((v ?? 0).round())),
              ),
            ),
            field(
              'Mindestens',
              effort.unit.isEmpty ? effort.name : effort.unit,
              setup.raiseAt == 0 ? null : effort.toShown(setup.raiseAt),
              (v) => save(
                ActivityMetricsCompanion(raiseAt: Value(effort.toBase(v ?? 0))),
              ),
            ),
          ],
        ),
        Text(
          'Ohne „Steigern um“ gibt es keinen Vorschlag. Mit einem Minus gilt '
          'weniger als besser.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Entries grouped by day. Tap to edit, swipe to delete.
class EntryList extends ConsumerWidget {
  const EntryList(this.entries, this.measures, {super.key});

  final List<Tracked> entries;
  final List<Measure> measures;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (entries.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Keine Einträge.', textAlign: TextAlign.center),
      );
    }
    final today = ref.watch(todayProvider);
    final names = {
      for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
        a.id: a.name,
    };
    final all = ref.watch(shownMeasuresProvider);
    final tags = ref.watch(treeProvider).tags;
    return Column(
      children: [
        for (final t in entries)
          Dismissible(
            key: ValueKey(t.entry.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline),
            ),
            confirmDismiss: (_) async {
              final change = await ref
                  .read(trackingActions)
                  .deleteEntry(t.entry);
              if (context.mounted) {
                showUndo(context, 'Eintrag gelöscht', change);
              }
              return false;
            },
            child: ListTile(
              title: Text(t.describe(all[t.entry.activityId] ?? measures)),
              subtitle: Text(
                [
                  if (t.entry.source.isNotEmpty &&
                      t.entry.endedAt == t.entry.startedAt)
                    '${whenLabel(t.entry.day, today)}, ganzer Tag'
                  else
                    '${whenLabel(t.entry.day, today)}, '
                        '${DateFormat.Hm('de').format(DateTime.fromMillisecondsSinceEpoch(t.entry.startedAt))}',
                  ?connectorNames[t.entry.source.split(':').first],
                  if (measures.isEmpty)
                    ?names[t.entry.activityId] ?? t.task?.title,
                  for (final id in t.tags) ?tags[id]?.name,
                  if (t.entry.note.isNotEmpty) t.entry.note,
                ].join(' · '),
              ),
              onTap: () => editEntry(context, ref, old: t),
            ),
          ),
      ],
    );
  }
}

/// Adds an entry by hand or corrects an existing one. An [id] that is known
/// elsewhere keeps a second device from adding it again. With [until] the time
/// is already filled in.
Future<void> editEntry(
  BuildContext context,
  WidgetRef ref, {
  Tracked? old,
  String? activityId,
  String? taskId,
  DateTime? when,
  DateTime? until,
  String? id,
}) async {
  final measures =
      ref.read(measuresProvider)[old?.entry.activityId ?? activityId] ?? [];
  var at = old == null
      ? when ?? DateTime.now()
      : DateTime.fromMillisecondsSinceEpoch(old.entry.startedAt);
  // Most entries by hand have only a length.
  var end = old == null
      ? until
      : old.entry.endedAt > old.entry.startedAt
      ? DateTime.fromMillisecondsSinceEpoch(old.entry.endedAt)
      : null;
  final times = measures.where((m) => m.isTime),
      others = measures.where((m) => !m.isTime);
  Map<Measure, TextEditingController> fields(
    Iterable<Measure> all,
    Values? v,
  ) => {
    for (final m in all)
      m: TextEditingController(
        text: v?[m.id] == null ? '' : formatNumber(m.toShown(v![m.id]!)),
      ),
  };
  final time = fields(times, old?.values);
  final sets = [
    for (final s in old?.sets ?? const <Values>[{}]) fields(others, s),
  ];
  final several =
      sets.length > 1 ||
      usesSets(
        (ref.read(activitiesProvider).value ?? [])
            .where((a) => a.id == (old?.entry.activityId ?? activityId))
            .firstOrNull,
        measures,
      );
  Widget field(
    Measure m,
    TextEditingController c, [
    ValueChanged<String>? onChanged,
  ]) => TextField(
    controller: c,
    onChanged: onChanged,
    inputFormatters: numberInput,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: m.name, suffixText: m.unit),
  );
  Widget answer(Measure m, TextEditingController c, StateSetter setState) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.name),
          AnswerChips(
            m,
            parseNumber(c.text),
            (v) => setState(() => c.text = v == null ? '' : formatNumber(v)),
          ),
        ],
      );
  Values read(Map<Measure, TextEditingController> all) => {
    for (final MapEntry(key: m, value: c) in all.entries)
      if (parseNumber(c.text) case final v?) m.id: m.toBase(v),
  };
  // Such as the time of a routine, which the activity does not measure.
  final hidden = {
    for (final MapEntry(:key, :value) in (old?.values ?? const {}).entries)
      if (!measures.any((m) => m.id == key)) key: value,
  };
  double? typed() => switch (time.entries.firstOrNull) {
    MapEntry(key: final m, value: final c) => switch (parseNumber(c.text)) {
      final v? => m.toBase(v),
      null => null,
    },
    null => null,
  };
  // Beginning and end tell the time, unless something else was entered.
  void setSpan(DateTime from, DateTime? to) {
    final before = end?.difference(at).inSeconds, now = typed();
    at = from;
    end = to;
    final follows = now == null
        ? old == null
        : before != null && (now - before).abs() < 60;
    if (to == null || !follows) return;
    for (final MapEntry(key: m, value: c) in time.entries.take(1)) {
      final shown = m.toShown(to.difference(from).inSeconds.toDouble());
      c.text = formatNumber((shown * 100).round() / 100);
    }
  }

  if (until != null) setSpan(at, until);
  final note = TextEditingController(text: old?.entry.note);
  final tree = ref.read(treeProvider), task = tree.byId[taskId];
  var tags = old?.tags ?? (task == null ? const <String>{} : tree.tagsOf(task));
  final saved = await showSheet<bool>(
    context,
    title: old == null ? 'Eintrag nachtragen' : 'Eintrag ändern',
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.calendar_month, size: 18),
                label: Text(DateFormat('E, d.M.yyyy', 'de').format(at)),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: at,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) {
                    final next = DateTime(
                      d.year,
                      d.month,
                      d.day,
                      at.hour,
                      at.minute,
                    );
                    setState(
                      () => setSpan(next, end?.add(next.difference(at))),
                    );
                  }
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.schedule, size: 18),
                label: Text(DateFormat.Hm('de').format(at)),
                onPressed: () async {
                  final t = await pickTime(
                    context,
                    DateFormat.Hm('de').format(at),
                  );
                  if (t == null) return;
                  final next = DateTime.parse('${dayOf(at)} $t');
                  // A new entry still ends when it did.
                  final stays = old == null && (end?.isAfter(next) ?? false);
                  setState(
                    () => setSpan(
                      next,
                      stays ? end : end?.add(next.difference(at)),
                    ),
                  );
                },
              ),
              if (old == null || end != null)
                ActionChip(
                  avatar: const Icon(Icons.keyboard_tab, size: 18),
                  label: Text(
                    end == null
                        ? 'Ende'
                        : 'bis ${DateFormat.Hm('de').format(end!)}',
                  ),
                  onPressed: () async {
                    final t = await pickTime(
                      context,
                      DateFormat.Hm('de').format(end ?? at),
                    );
                    if (t == null) return;
                    var next = DateTime.parse('${dayOf(at)} $t');
                    if (!next.isAfter(at)) {
                      next = DateTime(
                        next.year,
                        next.month,
                        next.day + 1,
                        next.hour,
                        next.minute,
                      );
                    }
                    setState(() => setSpan(at, next));
                  },
                ),
            ],
          ),
          for (final MapEntry(:key, :value) in time.entries)
            field(
              key,
              value,
              (_) => setState(() {
                if (old != null || end == null) return;
                if (typed() case final v? when v > 0) {
                  end = at.add(Duration(seconds: v.round()));
                }
              }),
            ),
          for (final (i, set) in sets.indexed) ...[
            Row(
              spacing: 8,
              children: [
                if (several) Text('${i + 1}.'),
                for (final MapEntry(:key, :value) in set.entries)
                  if (key.answers == null) Expanded(child: field(key, value)),
                if (sets.length > 1)
                  IconButton(
                    tooltip: 'Satz entfernen',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => sets.removeAt(i)),
                  ),
              ],
            ),
            for (final MapEntry(:key, :value) in set.entries)
              if (key.answers != null) answer(key, value, setState),
          ],
          if (several)
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Satz'),
              onPressed: () =>
                  setState(() => sets.add(fields(others, read(sets.last)))),
            ),
          if (measures.any((m) => m.metric.endDay))
            Text(
              'Zählt für ${whenLabel(ref.read(trackingActions).dayFor(at.millisecondsSinceEpoch, (end ?? at).millisecondsSinceEpoch, [read(time)]), ref.read(todayProvider))}',
            ),
          TagChoice(
            old?.entry.activityId ?? activityId,
            tags,
            (v) => setState(() => tags = v),
          ),
          TextField(
            controller: note,
            decoration: const InputDecoration(labelText: 'Notiz'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
  if (saved != true) return;
  final change = await ref
      .read(trackingActions)
      .saveEntry(
        old: old,
        id: id,
        activityId: activityId,
        taskId: taskId,
        at: at,
        until: end,
        note: note.text.trim(),
        tags: tags,
        sets: [
          for (final (i, s) in sets.indexed)
            {
              if (i == 0) ...{...hidden, ...read(time)},
              ...read(s),
            },
        ],
      );
  if (context.mounted) showUndo(context, 'Eintrag gespeichert', change);
}

/// Creates or changes a metric and returns its id.
Future<String?> editMetric(BuildContext context, WidgetRef ref, [Metric? old]) {
  final name = TextEditingController(text: old?.name);
  final label = TextEditingController(text: old?.unit);
  final answers = TextEditingController(
    text: old?.answers.split('\n').join(', '),
  );
  var kind = old?.kind ?? MetricKind.amount;
  var dimension = old?.dimension ?? Dimension.count;
  var unit = old?.unit ?? '';
  var aggregation = old?.aggregation ?? Aggregation.sum;
  var endDay = old?.endDay ?? false;
  return showSheet<String>(
    context,
    title: old == null ? 'Eigene Metrik' : 'Metrik ändern',
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            controller: name,
            autofocus: old == null,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          // Stored values depend on both, so they are fixed afterwards.
          if (old == null)
            Wrap(
              spacing: 8,
              children: [
                for (final k in MetricKind.values)
                  ChoiceChip(
                    label: Text(k.label),
                    selected: k == kind,
                    onSelected: (_) => setState(() {
                      kind = k;
                      aggregation = switch (k) {
                        MetricKind.scale => Aggregation.avg,
                        MetricKind.choice => Aggregation.last,
                        _ => Aggregation.sum,
                      };
                      if (k == MetricKind.amount) return;
                      dimension = Dimension.count;
                      unit = '';
                      label.clear();
                    }),
                  ),
              ],
            ),
          if (old == null && kind == MetricKind.amount)
            Wrap(
              spacing: 8,
              children: [
                for (final d in Dimension.values)
                  ChoiceChip(
                    label: Text(d.label),
                    selected: d == dimension,
                    onSelected: (_) => setState(() {
                      dimension = d;
                      unit = d.units.keys.lastOrNull ?? '';
                    }),
                  ),
              ],
            ),
          if (kind == MetricKind.scale || kind == MetricKind.choice)
            TextField(
              controller: answers,
              decoration: InputDecoration(
                labelText: kind == MetricKind.scale
                    ? 'Stufen von niedrig nach hoch, mit Komma getrennt'
                    : 'Antworten, mit Komma getrennt',
                hintText: kind == MetricKind.scale
                    ? '😣, 🙁, 😐, 🙂, 😀'
                    : 'Zuhause, Büro, Unterwegs',
                helperText: old == null
                    ? 'Auch Emojis oder 1, 2, 3 …'
                    : 'Neue hinten anfügen: Einträge merken sich die Position',
                helperMaxLines: 2,
              ),
            )
          else if (kind == MetricKind.yesNo)
            const SizedBox.shrink()
          else if (dimension.units.isEmpty)
            TextField(
              controller: label,
              decoration: const InputDecoration(
                labelText: 'Einheit, zum Beispiel Seiten',
              ),
            )
          else
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                for (final u in dimension.units.keys)
                  ButtonSegment(value: u, label: Text(u)),
              ],
              selected: {unit},
              onSelectionChanged: (s) => setState(() => unit = s.single),
            ),
          if (kind != MetricKind.choice)
            Wrap(
              spacing: 8,
              children: [
                for (final a in Aggregation.values)
                  ChoiceChip(
                    label: Text(a.label),
                    selected: a == aggregation,
                    onSelected: (_) => setState(() => aggregation = a),
                  ),
              ],
            ),
          if (kind == MetricKind.amount && dimension == Dimension.time)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Zählt für den Tag, an dem es endet'),
              subtitle: const Text('Für Schlaf und alles über Mitternacht'),
              value: endDay,
              onChanged: (on) => setState(() => endDay = on),
            ),
          FilledButton(
            onPressed: () async {
              final labels = [
                for (final l in answers.text.split(','))
                  if (l.trim().isNotEmpty) l.trim(),
              ];
              final asks =
                  kind == MetricKind.scale || kind == MetricKind.choice;
              if (name.text.trim().isEmpty || asks && labels.length < 2) {
                return;
              }
              final id = old?.id ?? newId();
              await ref.read(storeProvider).write([
                MetricsCompanion(
                  id: Value(id),
                  name: Value(name.text.trim()),
                  dimension: Value(dimension),
                  unit: Value(
                    dimension.units.isEmpty ? label.text.trim() : unit,
                  ),
                  aggregation: Value(aggregation),
                  kind: Value(kind),
                  answers: Value(asks ? labels.join('\n') : ''),
                  endDay: Value(endDay && dimension == Dimension.time),
                  sort: old == null
                      ? Value(DateTime.now().millisecondsSinceEpoch.toDouble())
                      : const Value.absent(),
                ),
              ]);
              if (old != null && old.endDay != endDay) {
                await ref
                    .read(trackingActions)
                    .redate(old.copyWith(endDay: endDay));
              }
              if (context.mounted) Navigator.pop(context, id);
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
}
