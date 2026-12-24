import 'package:fittodo/core/markdown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// "|" marks the selection.
  Edit at(String s) {
    final start = s.indexOf('|'), end = s.lastIndexOf('|');
    return (
      text: s.replaceAll('|', ''),
      start: start,
      end: end == start ? start : end - 1,
    );
  }

  String show(Edit e) => e.start == e.end
      ? e.text.replaceRange(e.start, e.start, '|')
      : e.text
            .replaceRange(e.end, e.end, '|')
            .replaceRange(e.start, e.start, '|');

  test('marks around the selection', () {
    expect(show(wrap(at('ein |Wort| da'), '**')), 'ein **|Wort|** da');
    expect(show(wrap(at('ein **|Wort|** da'), '**')), 'ein |Wort| da');
    expect(show(wrap(at('a |'), '_')), 'a _|_');
    expect(show(link(at('siehe |hier|'))), 'siehe [hier](|https://|)');
  });

  test('marks before lines', () {
    expect(show(prefix(at('a\nMil|ch'), '- ')), 'a\n- Milch|');
    expect(show(prefix(at('|a\nb|'), '- [ ] ')), '|- [ ] a\n- [ ] b|');
    expect(show(prefix(at('|- [ ] a\n- [ ] b|'), '- [ ] ')), '|a\nb|');
    expect(show(prefix(at('|- [x] a\n- b|'), '- ')), '|- a\n- b|');
    expect(show(prefix(at('|a\n  b\nc|'), '1. ')), '|1. a\n  2. b\n3. c|');
    expect(show(prefix(at('|'), '> ')), '> |');
    expect(show(heading(at('Ti|tel'))), '# Titel|');
    expect(show(heading(at('### Ti|tel'))), 'Titel|');
    expect(show(indent(at('- a\n- |b'))), '- a\n  - b|');
    expect(show(indent(at('- a\n  - |b'), back: true)), '- a\n- b|');
  });

  test('a line break continues a list', () {
    String enter(String s) {
      final e = at(s);
      return show(
        continueList(e.text.replaceRange(e.start, e.start, '\n'), e.start + 1),
      );
    }

    expect(enter('- Milch|'), '- Milch\n- |');
    expect(enter('  - [x] Milch|'), '  - [x] Milch\n  - [ ] |');
    expect(enter('x\n9. neun|'), 'x\n9. neun\n10. |');
    expect(enter('- Milch und| Brot'), '- Milch und\n- | Brot');
    expect(enter('a\n- |'), 'a\n|', reason: 'an empty item ends the list');
    expect(enter('- [ ] |'), '|');
    expect(enter('Text|'), 'Text\n|');
    expect(enter('|'), '\n|');
  });

  test('check boxes', () {
    const text = '- [ ] a\n```\n- [ ] Code\n```\n  1. [x] b\n- c\n* [ ] d';
    expect(checkLines(text), [0, 4, 6]);
    expect(toggleCheck(text, 0), startsWith('- [x] a'));
    expect(toggleCheck(text, 1), contains('  1. [ ] b'));
    expect(toggleCheck(toggleCheck(text, 2), 2), text);
  });
}
