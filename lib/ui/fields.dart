import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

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
    this.multiline = false,
  });

  final String value;
  final ValueChanged<String> onSave;
  final String? hint;
  final TextStyle? style;
  final FocusNode? focusNode;
  final bool multiline;

  @override
  State<AutoSaveField> createState() => _AutoSaveFieldState();
}

class _AutoSaveFieldState extends State<AutoSaveField> {
  late final _controller = TextEditingController(text: widget.value);
  Timer? _timer;

  @override
  void didUpdateWidget(AutoSaveField old) {
    super.didUpdateWidget(old);
    if (_timer == null &&
        widget.value != old.value &&
        widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  void _changed(String _) {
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
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: widget.focusNode,
    onChanged: _changed,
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

/// Shows formatted Markdown, a tap turns it into plain text for editing.
class MarkdownField extends StatefulWidget {
  const MarkdownField({
    super.key,
    required this.value,
    required this.onSave,
    required this.hint,
  });

  final String value, hint;
  final ValueChanged<String> onSave;

  @override
  State<MarkdownField> createState() => _MarkdownFieldState();
}

class _MarkdownFieldState extends State<MarkdownField> {
  late final _focus = FocusNode()..addListener(_focusChanged);
  var _editing = false;

  void _focusChanged() => setState(() => _editing = _focus.hasFocus);

  void _edit() {
    setState(() => _editing = true);
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_editing || widget.value.isEmpty) {
      return AutoSaveField(
        value: widget.value,
        hint: widget.hint,
        focusNode: _focus,
        multiline: true,
        onSave: widget.onSave,
      );
    }
    final text = theme.textTheme;
    final code = text.bodyMedium?.copyWith(fontFamily: 'monospace');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _edit,
      child: SizedBox(
        width: double.infinity,
        child: MarkdownBody(
          data: widget.value,
          softLineBreak: true,
          onTapLink: (_, href, _) {
            if (href != null) launchUrl(Uri.parse(href));
          },
          checkboxBuilder: (checked) => Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              checked ? Icons.check_box : Icons.check_box_outline_blank,
              size: 20,
            ),
          ),
          styleSheet: MarkdownStyleSheet(
            p: text.bodyLarge,
            h1: text.titleLarge,
            h2: text.titleMedium,
            h3: text.titleSmall,
            strong: const TextStyle(fontWeight: FontWeight.bold),
            em: const TextStyle(fontStyle: FontStyle.italic),
            del: const TextStyle(decoration: TextDecoration.lineThrough),
            a: TextStyle(color: theme.colorScheme.primary),
            listBullet: text.bodyLarge,
            listIndent: 24,
            blockSpacing: 8,
            code: code,
            codeblockPadding: const EdgeInsets.all(10),
            codeblockDecoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            blockquote: text.bodyLarge,
            blockquotePadding: const EdgeInsets.only(left: 12),
            blockquoteDecoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: theme.colorScheme.outline, width: 3),
              ),
            ),
            tableBody: text.bodyMedium,
            tableHead: text.titleSmall,
            tableBorder: TableBorder.all(color: theme.dividerColor),
            tableCellsPadding: const EdgeInsets.all(6),
          ),
        ),
      ),
    );
  }
}

/// Digits with a decimal comma.
final numberInput = [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))];
