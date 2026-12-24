import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import 'common.dart';

/// Null if cancelled, otherwise the new value, which may be empty.
Future<({String? when})?> pickWhen(
  BuildContext context, {
  required String title,
  required String today,
  String? value,
  bool relative = false,
}) => showSheet<({String? when})>(
  context,
  title: title,
  builder: (_) => _WhenPicker(value, today, relative),
);

class _WhenPicker extends StatefulWidget {
  const _WhenPicker(this.value, this.today, this.relative);

  final String? value;
  final String today;
  final bool relative;

  @override
  State<_WhenPicker> createState() => _WhenPickerState();
}

class _WhenPickerState extends State<_WhenPicker> {
  late String? _day = widget.value == null ? null : dayPart(widget.value!);
  late String? _time = widget.value == null ? null : timePart(widget.value!);

  void _done([String? day]) {
    day ??= _day ?? (widget.relative ? '+0' : widget.today);
    Navigator.pop(context, (when: _time == null ? day : '${day}T$_time'));
  }

  Future<void> _pickDate() async {
    final today = DateTime.parse(widget.today);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(
        _day != null && !isRelative(_day!) ? _day! : widget.today,
      ),
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 20),
    );
    if (picked != null) _done(dayOf(picked));
  }

  Future<void> _pickTime() async {
    final parts = _time?.split(':').map(int.parse).toList();
    final picked = await showTimePicker(
      context: context,
      initialTime: parts == null
          ? const TimeOfDay(hour: 18, minute: 0)
          : TimeOfDay(hour: parts[0], minute: parts[1]),
    );
    if (picked == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    setState(() => _time = '${two(picked.hour)}:${two(picked.minute)}');
  }

  @override
  Widget build(BuildContext context) {
    final monday =
        8 - DateTime.parse(widget.today).weekday; // 1 to 7 days ahead
    final offset = int.tryParse(_day ?? '') ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.relative)
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: offset == 0
                    ? null
                    : () => setState(() => _day = '+${offset - 1}'),
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Text(
                  whenLabel('+$offset', widget.today),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => setState(() => _day = '+${offset + 1}'),
                icon: const Icon(Icons.add),
              ),
            ],
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (label, days) in [
                ('Heute', 0),
                ('Morgen', 1),
                ('Übermorgen', 2),
                ('Nächsten Montag', monday),
              ])
                ActionChip(
                  label: Text(label),
                  onPressed: () => _done(addDays(widget.today, days)),
                ),
              ActionChip(
                avatar: const Icon(Icons.calendar_month, size: 18),
                label: const Text('Datum …'),
                onPressed: _pickDate,
              ),
            ],
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: InputChip(
            avatar: const Icon(Icons.schedule, size: 18),
            label: Text(_time ?? 'Uhrzeit …'),
            onPressed: _pickTime,
            onDeleted: _time == null
                ? null
                : () => setState(() => _time = null),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.value != null)
              TextButton(
                onPressed: () => Navigator.pop(context, (when: null)),
                child: const Text('Entfernen'),
              ),
            const SizedBox(width: 8),
            FilledButton(onPressed: _done, child: const Text('Übernehmen')),
          ],
        ),
      ],
    );
  }
}
