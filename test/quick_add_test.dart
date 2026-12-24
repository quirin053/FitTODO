import 'package:fittodo/core/quick_add.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  // A Thursday.
  const today = '2026-12-24';
  const lists = {'h': 'Haushalt', 'hg': 'Haus und Garten', 'a': 'Arbeit'};
  QuickAdd parse(String s, {Set<String> ignored = const {}}) =>
      QuickAdd.parse(s, today: today, lists: lists, ignored: ignored);

  test('dates', () {
    const cases = {
      'heute': '2026-12-24',
      'Morgen': '2026-12-25',
      'übermorgen': '2026-12-26',
      'tomorrow': '2026-12-25',
      'do': '2026-12-24',
      'fr': '2026-12-25',
      'Mittwoch': '2026-12-30',
      'mon': '2026-12-28',
      '3t': '2026-12-27',
      '+2w': '2027-01-07',
      '31.12.': '2026-12-31',
      '1.2.': '2027-02-01',
      '29.2.': '2028-02-29',
      '05.03.2028': '2028-03-05',
      '2027-06-01': '2027-06-01',
      '18:30': '2026-12-24T18:30',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(parse('x @$key').planned, value, reason: key);
      expect(parse('!$key x').due, value, reason: key);
      expect(parse('a @$key b').title, 'a b', reason: key);
    }
  });

  test('time after the day', () {
    final q = parse('Zahnarzt @morgen 9:15 !fr p1 #Arb');
    expect(q.title, 'Zahnarzt');
    expect(q.planned, '2026-12-25T09:15');
    expect(q.due, '2026-12-25');
    expect((q.priority, q.listId), (3, 'a'));
    expect(q.tokens.length, 4);
  });

  test('lists', () {
    expect(parse('Rasen #Haus und Garten morgen').listId, 'hg');
    expect(parse('Rasen #Haus und Garten morgen').title, 'Rasen morgen');
    expect(parse('Wischen #haushalt').listId, 'h');
    expect(parse('Wischen #arb').listId, 'a');
    expect(parse('Wischen #Sport').listId, null);
    expect(parse('Wischen #Sport').title, 'Wischen #Sport');
  });

  test('repetition', () {
    const cases = {
      'täglich': 'FREQ=DAILY',
      'weekly': 'FREQ=WEEKLY',
      'werktags': 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR',
      'mo': 'FREQ=WEEKLY;BYDAY=MO',
      'Mo,Fr': 'FREQ=WEEKLY;BYDAY=MO,FR',
      '3t': 'FREQ=DAILY;INTERVAL=3',
      '2w': 'FREQ=WEEKLY;INTERVAL=2',
      '6m': 'FREQ=MONTHLY;INTERVAL=6',
      '1j': 'FREQ=YEARLY',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(parse('x *$key').repeat?.rule, value, reason: key);
      expect(parse('x *$key').afterDone, false);
      expect(parse('x *$key!').afterDone, true);
    }
  });

  test('dates of repeated tasks count from the first occurrence', () {
    final q = parse('Bericht *mo @di !fr 12:00');
    expect(q.base, '2026-12-28');
    expect(q.planned, '2026-12-29');
    expect(q.due, '2027-01-01T12:00');
  });

  test('normal text stays untouched', () {
    for (final s in [
      'Mail an max@example.org',
      'Einkaufen!',
      'Wow !!!',
      '* Punkt',
      '*wichtig*',
      '#1 werden',
      'C# lernen',
      'Morgen anrufen',
      'Um 18:00 essen',
      '@max fragen',
      '!wichtig',
      'p4 lesen',
      'mp3 sortieren',
      'Seite p1.5',
      '@32.1. geht nicht',
      '@25:00',
      '@30.2.2027',
      '*mo,xy',
      '*0t',
      'a*b',
      '5 * 3 = 15',
      'Notiz #',
    ]) {
      expect(parse(s).title, s);
      expect(parse(s).tokens, isEmpty, reason: s);
    }
  });

  test('a token can be turned back into text, only the first one counts', () {
    final q = parse('Teil p2 @morgen', ignored: {'p2'});
    expect((q.title, q.priority), ('Teil p2', 0));
    expect(q.planned, '2026-12-25');
    final twice = parse('a p1 p2');
    expect((twice.title, twice.priority), ('a p2', 3));
  });
}
