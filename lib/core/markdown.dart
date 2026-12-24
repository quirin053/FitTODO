/// Text with a selection.
typedef Edit = ({String text, int start, int end});

final _item = RegExp(
  r'^(\s*)([-*+]|\d+[.)]|>)(\s+)(\[[ xX]\]\s+)?(.*)$',
  dotAll: true,
);
final _check = RegExp(r'^(\s*(?:[-*+]|\d+[.)])\s+\[)([ xX])(\]\s)');
final _fence = RegExp(r'^\s*(```|~~~)');

/// Puts [mark] around the selection or takes it away again.
Edit wrap(Edit e, String mark) {
  final n = mark.length, inner = e.text.substring(e.start, e.end);
  final outside =
      e.start >= n &&
      e.text.startsWith(mark, e.start - n) &&
      e.text.startsWith(mark, e.end);
  return outside
      ? (
          text: e.text.replaceRange(e.start - n, e.end + n, inner),
          start: e.start - n,
          end: e.end - n,
        )
      : (
          text: e.text.replaceRange(e.start, e.end, '$mark$inner$mark'),
          start: e.start + n,
          end: e.end + n,
        );
}

/// Turns the selected lines into list items, quotes and so on. If all of them
/// already are, they become plain text. "1. " counts up.
Edit prefix(Edit e, String mark) {
  final numbered = mark == '1. ';
  var n = 0;
  return _lines(e, (lines) {
    bool has(String l) => numbered
        ? RegExp(r'^\s*\d+\. ').hasMatch(l)
        : l.trimLeft().startsWith(mark) &&
              (mark != '- ' || !_check.hasMatch(l));
    final remove = lines.every(has);
    return [
      for (final l in lines)
        if (_split(l) case (final indent, final rest))
          remove
              ? '$indent$rest'
              : '$indent${numbered ? '${++n}. ' : mark}$rest',
    ];
  });
}

/// None, "#", "##", "###", none.
Edit heading(Edit e) => _lines(e, (lines) {
  final level = RegExp('^#*').stringMatch(lines.first)!.length;
  final next = level >= 3 ? '' : '${'#' * (level + 1)} ';
  return [for (final l in lines) next + l.replaceFirst(RegExp(r'^#+\s*'), '')];
});

/// Moves the selected lines by one level.
Edit indent(Edit e, {bool back = false}) => _lines(
  e,
  (lines) => [
    for (final l in lines)
      back ? l.replaceFirst(RegExp('^ {1,2}'), '') : '  $l',
  ],
);

/// Marks the selection as a link and selects the place for the address.
Edit link(Edit e) {
  final inner = e.text.substring(e.start, e.end);
  final at = e.start + inner.length + 3;
  return (
    text: e.text.replaceRange(e.start, e.end, '[$inner](https://)'),
    start: at,
    end: at + 8,
  );
}

/// Continues a list after a line break at [at] - 1. A break in an empty item
/// ends the list.
Edit continueList(String text, int at) {
  final begin = at < 2 ? 0 : text.lastIndexOf('\n', at - 2) + 1;
  final m = _item.firstMatch(text.substring(begin, at - 1));
  if (m == null) return (text: text, start: at, end: at);
  if (m[5]!.isEmpty) {
    return (text: text.replaceRange(begin, at, ''), start: begin, end: begin);
  }
  final number = RegExp(r'^\d+').stringMatch(m[2]!);
  final mark = number == null
      ? m[2]!
      : '${int.parse(number) + 1}${m[2]!.substring(number.length)}';
  final next = '${m[1]}$mark${m[3]}${m[4] == null ? '' : '[ ] '}';
  final end = at + next.length;
  return (text: text.replaceRange(at, at, next), start: end, end: end);
}

/// Lines with a check box, leaving out code blocks.
List<int> checkLines(String text) {
  var code = false;
  return [
    for (final (i, l) in text.split('\n').indexed)
      if (_fence.hasMatch(l))
        ...() {
          code = !code;
          return const <int>[];
        }()
      else if (!code && _check.hasMatch(l))
        i,
  ];
}

/// Ticks or clears the check box number [index].
String toggleCheck(String text, int index) {
  final lines = text.split('\n'), at = checkLines(text)[index];
  lines[at] = lines[at].replaceFirstMapped(
    _check,
    (m) => '${m[1]}${m[2] == ' ' ? 'x' : ' '}${m[3]}',
  );
  return lines.join('\n');
}

/// Indentation and content of a line without its mark.
(String, String) _split(String line) {
  final m = _item.firstMatch(line);
  if (m != null) return (m[1]!, m[5]!);
  final content = line.trimLeft();
  return (line.substring(0, line.length - content.length), content);
}

Edit _lines(Edit e, List<String> Function(List<String>) change) {
  final begin = e.start == 0 ? 0 : e.text.lastIndexOf('\n', e.start - 1) + 1;
  final next = e.text.indexOf('\n', e.end);
  final end = next < 0 ? e.text.length : next;
  final old = e.text.substring(begin, end);
  final changed = change(old.split('\n')).join('\n');
  final moved = begin + changed.length;
  return (
    text: e.text.replaceRange(begin, end, changed),
    start: e.start == e.end ? moved : begin,
    end: moved,
  );
}
