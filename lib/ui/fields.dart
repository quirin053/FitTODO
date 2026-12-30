import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/tracking.dart';

/// Text field that saves while typing. Changes from other devices appear
/// unless somebody is editing.
class AutoSaveField extends StatefulWidget {
  const AutoSaveField({
    super.key,
    required this.value,
    required this.onSave,
    this.hint,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.multiline = false,
    this.controller,
    this.inputFormatters,
  });

  final String value;
  final ValueChanged<String> onSave;
  final String? hint;
  final TextStyle? style;
  final FocusNode? focusNode;
  final bool autofocus, multiline;

  /// Kept by the caller, for example to format the text.
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<AutoSaveField> createState() => _AutoSaveFieldState();
}

class _AutoSaveFieldState extends State<AutoSaveField> {
  late final _controller =
      widget.controller ?? TextEditingController(text: widget.value);
  late var _last = _controller.text;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(AutoSaveField old) {
    super.didUpdateWidget(old);
    if (_timer == null &&
        widget.value != old.value &&
        widget.value != _controller.text) {
      _controller.text = _last = widget.value;
    }
  }

  void _changed() {
    if (_controller.text == _last) return;
    _last = _controller.text;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), _save);
  }

  void _save() {
    if (_timer == null) return;
    _timer!.cancel();
    _timer = null;
    widget.onSave(_controller.text);
  }

  @override
  void dispose() {
    _save();
    _controller.removeListener(_changed);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: widget.focusNode,
    autofocus: widget.autofocus,
    inputFormatters: widget.inputFormatters,
    // Leaves room for the toolbar above the keyboard.
    scrollPadding: EdgeInsets.fromLTRB(20, 20, 20, widget.multiline ? 80 : 20),
    onSubmitted: (_) => _save(),
    style: widget.style,
    // The title wraps but Enter finishes it.
    keyboardType: widget.multiline
        ? TextInputType.multiline
        : TextInputType.text,
    textInputAction: widget.multiline
        ? TextInputAction.newline
        : TextInputAction.done,
    textCapitalization: TextCapitalization.sentences,
    maxLines: null,
    decoration: InputDecoration(
      hintText: widget.hint,
      filled: false,
      border: InputBorder.none,
      isDense: true,
      contentPadding: EdgeInsets.zero,
    ),
  );
}

/// Digits with a decimal comma.
final numberInput = [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))];

/// The same with a minus in front.
final signedInput = [FilteringTextInputFormatter.allow(RegExp(r'^-?[0-9.,]*'))];

/// Every answer of a measure, a second tap takes the choice back.
class AnswerChips extends StatelessWidget {
  const AnswerChips(this.measure, this.value, this.onChosen, {super.key});

  final Measure measure;
  final double? value;
  final ValueChanged<double?> onChosen;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final MapEntry(key: answer, value: label)
          in measure.answers!.all.entries)
        ChoiceChip(
          label: Text(label),
          selected: answer == value,
          onSelected: (on) => onChosen(on ? answer : null),
        ),
    ],
  );
}
