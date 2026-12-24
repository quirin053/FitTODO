import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/markdown.dart' as md;
import 'fields.dart';

/// Shows formatted Markdown with check boxes that can be tapped. A tap
/// anywhere else edits the source, which is formatted while typing.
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

class _MarkdownFieldState extends State<MarkdownField>
    with WidgetsBindingObserver {
  late final _focus = FocusNode()..addListener(_focusChanged);
  late final _controller = _Controller(text: widget.value);
  final _toolbar = OverlayPortalController();
  var _editing = false;
  var _keyboard = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  /// Closing the keyboard ends editing, the toolbar would cover hints.
  @override
  void didChangeMetrics() {
    final height = View.of(context).viewInsets.bottom;
    if (_keyboard > 0 && height == 0) _focus.unfocus();
    _keyboard = height;
  }

  void _focusChanged() {
    setState(() => _editing = _focus.hasFocus);
    _editing ? _toolbar.show() : _toolbar.hide();
  }

  void _edit() {
    setState(() => _editing = true);
    _focus.requestFocus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _toolbar,
    // Right above the keyboard, no matter how long the text is.
    overlayChildBuilder: (context) => Positioned(
      left: 0,
      right: 0,
      bottom: MediaQuery.viewInsetsOf(context).bottom,
      child: _Toolbar(_controller),
    ),
    child: _editing || widget.value.isEmpty
        ? AutoSaveField(
            controller: _controller,
            value: widget.value,
            hint: widget.hint,
            focusNode: _focus,
            multiline: true,
            inputFormatters: [_ContinueList()],
            onSave: widget.onSave,
          )
        : _formatted(context),
  );

  Widget _formatted(BuildContext context) {
    final theme = Theme.of(context), text = theme.textTheme;
    final code = text.bodyMedium?.copyWith(fontFamily: 'monospace');
    final boxes = md.checkLines(widget.value).length;
    var box = 0;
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
          checkboxBuilder: (checked) {
            // Built in the order of the text, possibly more than once.
            final index = box++ % boxes;
            return Semantics(
              checked: checked,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onSave(md.toggleCheck(widget.value, index)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 2, 8, 4),
                  child: Icon(
                    checked ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 22,
                    color: checked ? theme.colorScheme.primary : null,
                  ),
                ),
              ),
            );
          },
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

class _Toolbar extends StatelessWidget {
  const _Toolbar(this.controller);

  final TextEditingController controller;

  void _apply(md.Edit Function(md.Edit) change) {
    final s = controller.selection;
    final end = controller.text.length;
    final e = change((
      text: controller.text,
      start: s.isValid ? s.start : end,
      end: s.isValid ? s.end : end,
    ));
    controller.value = TextEditingValue(
      text: e.text,
      selection: TextSelection(baseOffset: e.start, extentOffset: e.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = <(IconData, String, md.Edit Function(md.Edit))>[
      (Icons.checklist, 'Checkliste', (e) => md.prefix(e, '- [ ] ')),
      (Icons.format_list_bulleted, 'Liste', (e) => md.prefix(e, '- ')),
      (Icons.format_list_numbered, 'Nummern', (e) => md.prefix(e, '1. ')),
      (Icons.format_bold, 'Fett', (e) => md.wrap(e, '**')),
      (Icons.format_italic, 'Kursiv', (e) => md.wrap(e, '_')),
      (Icons.strikethrough_s, 'Durchgestrichen', (e) => md.wrap(e, '~~')),
      (Icons.title, 'Überschrift', md.heading),
      (Icons.format_indent_increase, 'Einrücken', md.indent),
      (
        Icons.format_indent_decrease,
        'Ausrücken',
        (e) => md.indent(e, back: true),
      ),
      (Icons.format_quote, 'Zitat', (e) => md.prefix(e, '> ')),
      (Icons.code, 'Code', (e) => md.wrap(e, '`')),
      (Icons.link, 'Link', md.link),
    ];
    // Belongs to the text field, so a tap does not close the keyboard.
    return TextFieldTapRegion(
      child: ExcludeFocus(
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (icon, label, change) in buttons)
                    IconButton(
                      tooltip: label,
                      icon: Icon(icon),
                      onPressed: () => _apply(change),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueList extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue v) {
    final at = v.selection.baseOffset;
    final typed =
        v.selection.isCollapsed &&
        v.text.length == old.text.length + 1 &&
        at > 0 &&
        v.text[at - 1] == '\n';
    if (!typed) return v;
    final e = md.continueList(v.text, at);
    return TextEditingValue(
      text: e.text,
      selection: TextSelection.collapsed(offset: e.start),
    );
  }
}

/// Formats the source and keeps its marks visible but faint.
class _Controller extends TextEditingController {
  _Controller({super.text});

  static final _heading = RegExp(r'^(#{1,6}\s+)(.*)$');
  static final _item = RegExp(
    r'^(\s*(?:[-*+]|\d+[.)])\s+)(\[[ xX]\]\s+)?(.*)$',
  );
  static final _quote = RegExp(r'^(\s*>\s?)(.*)$');
  static final _inline = RegExp(
    r'(\*\*|__)(?=\S)(.+?)\1' // bold
    r'|(?<!\w)([*_])(?=\S)(.+?)\3(?!\w)' // italic
    r'|(~~)(.+?)~~'
    r'|(`)([^`]+)`'
    r'|(\[)([^\]]*)(\]\([^)]*\))',
  );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    final faint = TextStyle(color: scheme.outline);
    final accent = TextStyle(color: scheme.primary);
    const mono = TextStyle(fontFamily: 'monospace');

    List<InlineSpan> inline(String s) {
      final result = <InlineSpan>[];
      var at = 0;
      for (final m in _inline.allMatches(s)) {
        if (m.start > at) result.add(TextSpan(text: s.substring(at, m.start)));
        at = m.end;
        final (mark, content, close, look) = m[1] != null
            ? (m[1]!, m[2]!, m[1]!, const TextStyle(fontWeight: .bold))
            : m[3] != null
            ? (m[3]!, m[4]!, m[3]!, const TextStyle(fontStyle: .italic))
            : m[5] != null
            ? (
                m[5]!,
                m[6]!,
                m[5]!,
                const TextStyle(decoration: TextDecoration.lineThrough),
              )
            : m[7] != null
            ? (m[7]!, m[8]!, m[7]!, mono)
            : (m[9]!, m[10]!, m[11]!, accent);
        result.addAll([
          TextSpan(text: mark, style: faint),
          TextSpan(
            style: look,
            children: m[7] != null
                ? [TextSpan(text: content)]
                : inline(content),
          ),
          TextSpan(text: close, style: faint),
        ]);
      }
      if (at < s.length) result.add(TextSpan(text: s.substring(at)));
      return result;
    }

    var code = false;
    List<InlineSpan> line(String l) {
      if (RegExp(r'^\s*(```|~~~)').hasMatch(l)) {
        code = !code;
        return [TextSpan(text: l, style: faint.merge(mono))];
      }
      if (code) return [TextSpan(text: l, style: mono)];
      if (_heading.firstMatch(l) case final m?) {
        final look = switch (m[1]!.trim().length) {
          1 => theme.textTheme.titleLarge,
          2 => theme.textTheme.titleMedium,
          _ => theme.textTheme.titleSmall,
        };
        return [
          TextSpan(text: m[1], style: faint),
          TextSpan(style: look, children: inline(m[2]!)),
        ];
      }
      if (_item.firstMatch(l) case final m?) {
        final done = m[2]?.contains(RegExp('[xX]')) ?? false;
        return [
          TextSpan(text: m[1], style: accent),
          if (m[2] != null) TextSpan(text: m[2], style: accent.merge(mono)),
          TextSpan(
            style: done
                ? faint.copyWith(decoration: TextDecoration.lineThrough)
                : null,
            children: inline(m[3]!),
          ),
        ];
      }
      if (_quote.firstMatch(l) case final m?) {
        return [
          TextSpan(text: m[1], style: accent),
          TextSpan(
            style: TextStyle(color: scheme.onSurfaceVariant),
            children: inline(m[2]!),
          ),
        ];
      }
      return inline(l);
    }

    return TextSpan(
      style: style,
      children: [
        for (final (i, l) in text.split('\n').indexed) ...[
          if (i > 0) const TextSpan(text: '\n'),
          ...line(l),
        ],
      ],
    );
  }
}
