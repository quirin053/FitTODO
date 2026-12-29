import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/repeat.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/recurrence.dart';
import '../data/task_actions.dart';
import 'common.dart';

/// Edits the rule of a template. A normal task gets a template and becomes its
/// first instance.
Future<void> editRepeat(BuildContext context, WidgetRef ref, Task task) async {
  final tree = ref.read(treeProvider);
  final template = task.isTemplate ? task : tree.byId[task.templateId];
  final result = await showSheet<TasksCompanion>(
    context,
    title: 'Wiederholen',
    builder: (_) => _RepeatSheet(
      template ?? task,
      today: tree.today,
      from:
          template?.repeatFrom ??
          (template == null ? Recurrence.baseOf(tree, task) : tree.today),
      isNew: template?.rrule == null,
    ),
  );
  if (result == null) return;
  final change = template == null
      ? (await ref.read(recurrence).fromTask(tree, task, repeat: result)).$2
      : await ref.read(taskActions).update(template, result);
  if (context.mounted) showUndo(context, 'Wiederholung geändert', change);
}

const stackWarning =
    'Achtung: Fremde Einträge zählen mit und Vorkommen werden gestapelt. '
    'Ein einziger Eintrag kann dann mehrere Tasks auf einmal erfüllen.';

class Warning extends StatelessWidget {
  const Warning(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 12,
        children: [
          Icon(Icons.warning_amber, color: scheme.onErrorContainer),
          Expanded(
            child: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
          ),
        ],
      ),
    );
  }
}

class _RepeatSheet extends StatefulWidget {
  const _RepeatSheet(
    this.task, {
    required this.today,
    required this.from,
    required this.isNew,
  });

  final Task task;
  final String today, from;
  final bool isNew;

  @override
  State<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<_RepeatSheet> {
  late Repeat _repeat = widget.isNew
      ? Repeat(RepeatUnit.week, weekdays: {_start.weekday})
      : Repeat.parse(widget.task.rrule!);
  late String _from = widget.from;
  late String? _pausedUntil = widget.task.pausedUntil;
  late Backlog _backlog = widget.task.backlog;
  late bool _afterDone = widget.task.afterDone;
  late bool _restless = widget.task.restless;

  DateTime get _start => DateTime.parse(_from);

  void _set({
    RepeatUnit? unit,
    int? interval,
    Set<int>? weekdays,
    int? monthDay,
    int? nth,
  }) => setState(
    () => _repeat = Repeat(
      unit ?? _repeat.unit,
      interval: interval ?? _repeat.interval,
      weekdays: weekdays ?? const {},
      monthDay: monthDay,
      nth: nth,
    ),
  );

  Future<void> _pick(String title, void Function(String day) set) async {
    final picked = await showDatePicker(
      context: context,
      helpText: title,
      initialDate: DateTime.parse(widget.today),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => set(dayOf(picked)));
  }

  @override
  Widget build(BuildContext context) {
    final unit = _repeat.unit, interval = _repeat.interval;
    final weekday = _start.weekday, nth = (_start.day - 1) ~/ 7 + 1;
    final months = [
      ('Am ${_start.day}.', () => _set(monthDay: _start.day)),
      ('Am letzten Tag', () => _set(monthDay: -1)),
      if (nth < 5)
        (
          'Am $nth. ${weekdayNames[weekday - 1]}',
          () => _set(weekdays: {weekday}, nth: nth),
        ),
      (
        'Am letzten ${weekdayNames[weekday - 1]}',
        () => _set(weekdays: {weekday}, nth: -1),
      ),
    ];
    final month = _repeat.nth == null
        ? (_repeat.monthDay == -1 ? 1 : 0)
        : (_repeat.nth == -1 ? months.length - 1 : 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SegmentedButton<RepeatUnit>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: RepeatUnit.day, label: Text('Tag')),
            ButtonSegment(value: RepeatUnit.week, label: Text('Woche')),
            ButtonSegment(value: RepeatUnit.month, label: Text('Monat')),
            ButtonSegment(value: RepeatUnit.year, label: Text('Jahr')),
          ],
          selected: {unit},
          onSelectionChanged: (s) => _set(
            unit: s.single,
            weekdays: s.single == RepeatUnit.week ? {weekday} : null,
            monthDay: s.single == RepeatUnit.month ? _start.day : null,
          ),
        ),
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Seltener',
              onPressed: interval == 1
                  ? null
                  : () => setState(() => _repeat = _every(interval - 1)),
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: Text(
                interval == 1 ? unit.every : 'Alle $interval ${unit.plural}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Öfter',
              onPressed: () => setState(() => _repeat = _every(interval + 1)),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        if (unit == RepeatUnit.week)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(weekdayNames[d - 1].substring(0, 2)),
                  showCheckmark: false,
                  selected: _repeat.weekdays.contains(d),
                  onSelected: (on) {
                    final days = {..._repeat.weekdays};
                    on ? days.add(d) : days.remove(d);
                    if (days.isNotEmpty) _set(weekdays: days);
                  },
                ),
            ],
          ),
        if (unit == RepeatUnit.month)
          Wrap(
            spacing: 8,
            children: [
              for (final (i, (label, select)) in months.indexed)
                ChoiceChip(
                  label: Text(label),
                  selected: i == month,
                  onSelected: (_) => select(),
                ),
            ],
          ),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.play_arrow_outlined, size: 18),
              label: Text('Ab ${whenLabel(_from, widget.today)}'),
              onPressed: () => _pick('Erstes Vorkommen', (d) => _from = d),
            ),
            if (!widget.isNew)
              InputChip(
                avatar: const Icon(Icons.pause, size: 18),
                label: Text(
                  _pausedUntil == null
                      ? 'Pausieren …'
                      : 'Pause bis ${whenLabel(_pausedUntil!, widget.today)}',
                ),
                onPressed: () => _pick('Wieder ab', (d) => _pausedUntil = d),
                onDeleted: _pausedUntil == null
                    ? null
                    : () => setState(() => _pausedUntil = null),
              ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ab Erledigung zählen'),
          subtitle: const Text('Der Abstand beginnt, wenn du fertig bist'),
          value: _afterDone,
          onChanged: (v) => setState(() => _afterDone = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Auch während einer Auszeit'),
          subtitle: const Text('Zum Beispiel für Medikamente'),
          value: _restless,
          onChanged: (v) => setState(() => _restless = v),
        ),
        if (!_afterDone)
          RadioGroup<Backlog>(
            groupValue: _backlog,
            onChanged: (b) => setState(() => _backlog = b!),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Wenn die letzte noch offen ist'),
                for (final b in Backlog.values)
                  RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: b,
                    title: Text(b.label),
                    subtitle: Text(b.hint),
                  ),
              ],
            ),
          ),
        if (!_afterDone &&
            _backlog == Backlog.stack &&
            widget.task.countExternal)
          const Warning(stackWarning),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            if (!widget.isNew)
              TextButton(
                onPressed: () => Navigator.pop(
                  context,
                  const TasksCompanion(rrule: Value(null)),
                ),
                child: const Text('Beenden'),
              ),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                TasksCompanion(
                  rrule: Value(_repeat.rule),
                  repeatFrom: Value(_from),
                  pausedUntil: Value(_pausedUntil),
                  backlog: Value(_backlog),
                  afterDone: Value(_afterDone),
                  restless: Value(_restless),
                ),
              ),
              child: const Text('Übernehmen'),
            ),
          ],
        ),
      ],
    );
  }

  Repeat _every(int interval) => Repeat(
    _repeat.unit,
    interval: interval,
    weekdays: _repeat.weekdays,
    monthDay: _repeat.monthDay,
    nth: _repeat.nth,
  );
}
