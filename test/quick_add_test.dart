import 'package:fittodo/core/quick_add.dart';
import 'package:fittodo/core/units.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  // A Thursday.
  const today = '2026-12-24';
  const lists = {'h': 'Haushalt', 'hg': 'Haus und Garten', 'a': 'Arbeit'};
  const names = Names(
    lists: lists,
    tasks: {'u': 'Umzug planen', 'g': 'Garten'},
    activities: {'run': 'Laufen', 'push': 'Liegestütze', 'read': 'Lesen'},
    quantities: {
      'run': [
        (id: 'time', dimension: Dimension.time, unit: 'min'),
        (id: 'distance', dimension: Dimension.distance, unit: 'km'),
      ],
      'push': [(id: 'reps', dimension: Dimension.count, unit: 'Wdh.')],
      'read': [(id: 'pages', dimension: Dimension.count, unit: 'Seiten')],
    },
    currencies: {'coin': 'Münzen', 'gem': 'Blaue Steine'},
    skills: {'fit': 'Fitness'},
  );
  QuickAdd parse(String s, {Set<String> ignored = const {}}) =>
      QuickAdd.parse(s, today: today, names: names, ignored: ignored);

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

  test('targets of an activity', () {
    final run = parse('Laufen 30min 5km @morgen');
    expect((run.title, run.activityId), ('Laufen', 'run'));
    expect(run.targets, {'time': 1800, 'distance': 5000});
    expect(run.planned, '2026-12-25');
    expect(parse('laufen im Wald 1h 30 min 2,5 km').targets, {
      'time': 5400,
      'distance': 2500,
    });
    for (final s in [
      '20 Liegestütze',
      'Liegestütze 20x',
      '20 Wdh. Liegestütze',
    ]) {
      final q = parse(s);
      expect((q.title, q.targets['reps']), ('Liegestütze', 20), reason: s);
    }
    for (final s in ['Kapitel 3 lesen', 'Kochen 30min', 'Laufen 3 Leute']) {
      expect(parse(s).title, s);
      expect(parse(s).activityId, isNull, reason: s);
    }
    expect(parse('Laufen 5km', ignored: {'5km'}).title, 'Laufen 5km');
  });

  test('parent, duration and reward', () {
    final q = parse('Kartons >Umzug planen ~1,5h +20xp +5 Münzen +2blaue +fit');
    expect((q.title, q.parentId, q.estimate, q.xp), ('Kartons', 'u', 5400, 20));
    expect(q.rewards, {'coin': 5, 'gem': 2, 'fit': null});
    expect(parse('Kartons >gar').parentId, 'g');
    expect(parse('x ~45').estimate, 2700);
    expect(parse('x >Garten *täglich').parentId, isNull);
    expect(
      parse('a > b + c ~ d +7 +unbekannt').title,
      'a > b + c ~ d +7 +unbekannt',
    );
  });

  test('suggestions', () {
    expect(suggest('Putzen #hau', names), ['#Haushalt', '#Haus und Garten']);
    expect(suggest('x @m', names), ['@morgen', '@mo', '@mi']);
    expect(suggest('x >', names), ['>Umzug planen', '>Garten']);
    expect(suggest('x *wer', names), ['*werktags']);
    expect(suggest('x +5', names), ['+5xp', '+5 Münzen', '+5 Blaue Steine']);
    expect(suggest('x +f', names), ['+Fitness']);
    expect(suggest('la', names), ['Laufen']);
    expect(suggest('Laufen 30', names), ['30min', '30km']);
    expect(suggest('Laufen 30m', names), ['30min']);
    expect(suggest('Kochen 30', names), isEmpty);
    expect(suggest('Laufen ', names), isEmpty);
  });

  group('entries', () {
    QuickEntry? entry(String s, {Set<String> ignored = const {}}) =>
        QuickEntry.parse(
          s,
          today: today,
          names: Names(
            activities: {...names.activities, 'mood': 'Befinden'},
            quantities: {
              ...names.quantities,
              'mood': const [
                (id: 'mood', dimension: Dimension.count, unit: ''),
                (id: 'sport', dimension: Dimension.count, unit: ''),
              ],
            },
            answers: {
              'mood': Answers(MetricKind.scale, 'schlecht\ngut\nsehr gut'),
              'sport': Answers(MetricKind.yesNo, ''),
            },
            tags: const {'m': 'Mathe'},
          ),
          ignored: ignored,
        );

    test('a past day turns values into an entry', () {
      final e = entry('Laufen 5km 1h 30min gestern 18:15 im Regen #Mat')!;
      expect(e.activityId, 'run');
      expect((e.day, e.time), ('2026-12-23', '18:15'));
      expect(e.values, {'distance': 5000, 'time': 5400});
      expect(e.tags, {'m'});
      expect(e.note, 'im Regen');
      expect(entry('20 Liegestütze @vorgestern')!.day, '2026-12-22');
    });

    test('= looks back', () {
      const cases = {
        '': today,
        '@do': today,
        '@fr': '2026-12-18',
        '@3t': '2026-12-21',
        '@25.12.': '2025-12-25',
        '@heute': today,
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        expect(entry('= Lesen 20 $key')!.day, value, reason: key);
      }
      expect(entry('=Lesen 20 7:05')!.time, '07:05');
    });

    test('answers', () {
      expect(entry('= Befinden sehr gut ja')!.values, {'mood': 3, 'sport': 1});
      expect(entry('= Befinden gut nein')!.values, {'mood': 2, 'sport': 0});
    });

    test('everything else stays a task', () {
      for (final s in [
        'Laufen 5km',
        'Laufen gestern',
        'Bericht von gestern 5km',
        '= Milch 5',
        'Laufen 5km @morgen',
      ]) {
        expect(entry(s), isNull, reason: s);
      }
      expect(entry('Laufen 5km gestern', ignored: {'gestern'}), isNull);
    });
  });
}
