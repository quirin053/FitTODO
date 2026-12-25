import 'package:fittodo/core/period.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/filter.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/platform/background.dart';
import 'package:fittodo/platform/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('de'));

  late Harness h;
  late ProviderContainer c;
  late String run, pushUps;

  setUp(() async {
    h = await Harness.create();
    c = h.container;
    await reload(c);
    final metrics = c.read(metricsProvider).value!;
    final tracking = c.read(trackingActions);
    run = await tracking.addActivity(
      'Laufen',
      metrics.where((m) => {'time', 'distance'}.contains(m.id)),
    );
    pushUps = await tracking.addActivity(
      'Liegestütze',
      metrics.where((m) => m.id == 'reps'),
    );
    await reload(c);
  });

  Future<Map<String, Object?>?> content(String kind, String id) async {
    await reload(c);
    return c.read(homeWidgets).content(kind, id);
  }

  test('a saved view shows its own tasks', () async {
    await h.store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Einkauf')),
      ViewsCompanion(
        id: const Value('v'),
        name: const Value('Wichtig'),
        filter: Value(const Filter(priority: 3).encode()),
      ),
    ]);
    await h.add('Milch', lists: {'l'});
    await h.add('Steuer', more: const TasksCompanion(priority: Value(3)));

    await reload(c);
    final choices = await c.read(homeWidgets).choices();
    expect(
      choices['view'],
      containsAll([
        ['today', 'Heute'],
        ['saved:v', 'Wichtig'],
        ['list:l', 'Einkauf'],
      ]),
    );
    List<Object?> titles(Map<String, Object?>? view) => [
      for (final t in view!['tasks']! as List) (t as Map)['title'],
    ];
    expect(titles(await content('view', 'list:l')), ['Milch']);
    final saved = await content('view', 'saved:v');
    expect((saved!['title'], saved['count']), ('Wichtig', 1));
    expect(titles(saved), ['Steuer']);
    expect(await content('view', 'list:weg'), isNull);
  });

  test('a goal shows its period', () async {
    await h.store.write([
      GoalsCompanion(
        id: const Value('g'),
        activityId: Value(run),
        metricId: const Value('distance'),
        value: const Value(20000),
        period: const Value(Period.week),
      ),
    ]);
    await reload(c);
    expect((await c.read(homeWidgets).choices())['goal'], [
      ['g', 'Laufen: Distanz 20 km pro Woche'],
    ]);
    await c
        .read(trackingActions)
        .saveEntry(
          activityId: run,
          at: DateTime.now(),
          sets: [
            {'distance': 5000},
          ],
        );
    final goal = (await content('goal', 'g'))!;
    expect(goal['text'], '5 von 20 km pro Woche');
    expect((goal['percent'], goal['state']), (25, ''));
  });

  test('one button starts, pauses and saves', () async {
    expect(await content('activity', run), {
      'id': run,
      'title': 'Laufen',
      'button': 'start',
      'text': 'Heute noch nichts',
    });
    await runAlone(c, 'toggle:$run');
    var shown = (await content('activity', run))!;
    expect((shown['button'], shown['down']), ('pause', false));
    expect(shown['clock'], isNotNull);

    await runAlone(c, 'toggle:$run');
    shown = (await content('activity', run))!;
    expect((shown['button'], shown['clock']), ('start', null));
    await runAlone(c, 'save:${shown['session']}');
    expect((await content('activity', run))!['session'], null);
  });

  test('without a clock it counts entries', () async {
    final before = (await content('activity', pushUps))!;
    expect((before['button'], before['step']), ('count', '+1'));
    await runAlone(c, 'count:$pushUps');
    await runAlone(c, 'count:$pushUps');
    expect((await content('activity', pushUps))!['text'], 'Heute 2 Wdh.');
    final entries = await h.store.db.select(h.store.db.entries).get();
    expect(entries, hasLength(2));
  });
}
