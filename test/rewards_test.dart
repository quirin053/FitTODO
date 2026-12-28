import 'package:fittodo/core/rewards.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/recurrence.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('long distances bring more', () {
    expect(earn(5, 10, 1.2), closeTo(68.99, .01));
    expect(earn(10, 10, 1.2), closeTo(158.49, .01));
    expect(earn(3, 10, 1), 30);
    expect(earn(0, 10, 1.2), 0);
    expect(earn(.3, 10, 1), 3, reason: 'no rounding error');
    expect(earn(2, .003, 1), .006, reason: 'small steps count');
  });

  test('every purchase raises the price', () {
    expect(
      [for (var n = 0; n < 4; n++) priceAt(100, n.toDouble(), 1.1, 0)],
      [100, 110, 121, 133],
    );
    expect(priceAt(100, 3, 1, 25), 175);
  });

  test('prices cool down', () {
    const day = Duration.millisecondsPerDay;
    expect(heat([0, 0, 0], 100 * day, null), 3, reason: 'without cooling');
    expect(heat([0, 0], day, 2), 1.5);
    expect(heat([0, 0], 10 * day, 2), 0);
    expect(heat([0, 10 * day], 10 * day, 2), 1, reason: 'never below zero');
    expect(heat([], day, 2), 0);
  });

  test('levels', () {
    expect(levelOf(0, 100, 1.5), (level: 1, xp: 0, needed: 100));
    expect(levelOf(99, 100, 1.5), (level: 1, xp: 99, needed: 100));
    expect(levelOf(100, 100, 1.5), (level: 2, xp: 0, needed: 150));
    expect(levelOf(260, 100, 1.5), (level: 3, xp: 10, needed: 225));
    expect(levelOf(-50, 100, 1.5).xp, 0);
  });

  test('a balance is corrected by hand', () {
    expect(correctedBalance('250', 100), 250);
    expect(correctedBalance('+50', 100), 150);
    expect(correctedBalance('- 20,5', 100), 79.5);
    expect(correctedBalance('-200', 100), 0, reason: 'never below zero');
    expect(correctedBalance('viel', 100), null);
    expect(correctedBalance('', 100), null);
  });

  group('ledger', () {
    late Harness h;

    Future<Map<String, double>> balances() async {
      await h.settled();
      return {...h.container.read(balancesProvider).value ?? {}}
        ..removeWhere((_, v) => v == 0);
    }

    setUp(() async {
      h = await Harness.create(today: '2026-12-24');
      h.container
        ..listen(balancesProvider, (_, _) {})
        ..listen(inventoryProvider, (_, _) {})
        ..listen(offersProvider, (_, _) {})
        ..listen(measuresProvider, (_, _) {})
        ..listen(activitiesProvider, (_, _) {});
      await h.store.write([
        const AccountsCompanion(id: Value('coin'), name: Value('Münzen')),
        for (final s in ['fit', 'mut'])
          AccountsCompanion(
            id: Value(s),
            name: Value(s),
            kind: const Value(AccountKind.skill),
          ),
        const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
      ]);
      await h.settled();
    });

    Ledger ledger() => h.container.read(ledgerProvider);

    test('closing books, reopening takes everything back', () async {
      final parent = await h.add(
        'Projekt',
        more: const TasksCompanion(xp: Value(50), autoComplete: Value(true)),
      );
      final child = await h.add('Teil', parent: parent);
      expect(h.task(child).xp, 25, reason: 'half of the whole');
      await h.store.write([
        Ledger.gives(parent, 'coin', amount: 5),
        Ledger.gives(parent, 'fit'),
        Ledger.gives(parent, 'mut'),
      ]);
      await h.settled();
      final change = await h.tasks.close(h.task(child));
      expect(change.gain, '+75 XP · +5 Münzen');
      expect(await balances(), {'xp': 25, 'fit': 25, 'mut': 25, 'coin': 5});
      expect(h.container.read(totalLevelProvider), levelOf(75, 100, 1.2));

      // Changed settings do not change the past.
      await h.tasks.update(h.task(parent), const TasksCompanion(xp: Value(9)));
      await h.store.write([Ledger.gives(parent, 'coin', deleted: true)]);
      await h.settled();
      await h.tasks.reopen(h.task(child));
      expect(await balances(), isEmpty);
      await h.tasks.close(h.task(child), status: Status.dropped);
      expect(await balances(), isEmpty, reason: 'nothing for giving up');
    });

    test('corrections add up with everything else', () async {
      final id = await h.add('Kochen');
      await h.tasks.close(h.task(id));
      expect(await balances(), {'xp': 10});
      await ledger().correct('xp', 250);
      await ledger().correct('fit', 40);
      expect(await balances(), {'xp': 250, 'fit': 40});
      expect(h.container.read(totalLevelProvider), levelOf(290, 100, 1.2));
      await h.tasks.reopen(h.task(id));
      expect(await balances(), {'xp': 240, 'fit': 40});
      final change = await ledger().correct('xp', 0);
      expect(await balances(), {'fit': 40});
      await change.undo();
      expect(await balances(), {'xp': 240, 'fit': 40});
      expect((await ledger().correct('fit', 40)).isEmpty, true);
    });

    test('undo takes a gain back, two devices book once', () async {
      final id = await h.add('Kochen');
      final other = await Harness.create(today: '2026-12-24');
      await other.store.apply(await h.store.snapshot());
      await other.settled();
      final change = await h.tasks.close(h.task(id));
      await other.tasks.close(other.task(id));
      await h.store.apply(await other.store.snapshot());
      expect(await balances(), {'xp': 10});
      await h.tasks.reopen(h.task(id));
      expect(await balances(), isEmpty);
      await change.undo();
      expect(await balances(), isEmpty);
    });

    test('instances bring what their template says', () async {
      final template = await h.add(
        'Lesen',
        more: const TasksCompanion(isTemplate: Value(true), xp: Value(30)),
      );
      await h.store.write([
        Ledger.gives(template, 'fit'),
        Ledger.gives(template, 'coin', amount: 2),
      ]);
      await h.settled();
      final (id, _) = await h.container
          .read(recurrence)
          .create(h.tree, h.task(template), '2026-12-24');
      await h.settled();
      await h.tasks.close(h.task(id));
      expect(await balances(), {'fit': 30, 'coin': 2});
    });

    test('entries are booked again when they are corrected', () async {
      final metrics = h.container.read(metricsProvider).value!;
      await h.store.write([
        Ledger.gives(
          'run',
          'fit',
          amount: 10,
          exponent: 1.2,
          metric: metrics.firstWhere((m) => m.id == 'distance'),
          unit: 'km',
        ),
        Ledger.gives(
          'run',
          'coin',
          amount: 1,
          metric: metrics.firstWhere((m) => m.id == 'time'),
          unit: 'min',
        ),
      ]);
      await h.settled();
      final track = h.container.read(trackingActions);
      Future<Tracked> entry() async {
        await h.settled();
        const origin = (activityId: 'run', taskId: null);
        h.container.listen(trackedProvider(origin), (_, _) {});
        return (await h.container.read(trackedProvider(origin).future)).single;
      }

      Future<void> save(Map<String, double> values, [Tracked? old]) =>
          track.saveEntry(
            old: old,
            activityId: 'run',
            at: DateTime(2026, 12, 24, 12),
            sets: [values],
          );
      await save({'distance': 5000, 'time': 1800});
      expect(await balances(), {'fit': closeTo(68.99, .01), 'coin': 30});
      await save({'distance': 10000}, await entry());
      expect(await balances(), {
        'fit': closeTo(158.49, .01),
      }, reason: 'time was removed');
      await track.deleteEntry((await entry()).entry);
      expect(await balances(), isEmpty);
    });

    test('small amounts add up, the journal waits for a whole one', () async {
      expect(
        h.container.read(journalProvider('fit').future),
        completion(isEmpty),
      );
      h.container.listen(journalProvider('fit'), (_, _) {});
      final ids = [
        for (var i = 0; i < 5; i++) await h.add('T$i', more: withXp(.4)),
      ];
      final big = await h.add('Groß', more: withXp(2.5));
      await h.store.write([
        for (final id in [...ids, big]) Ledger.gives(id, 'fit'),
      ]);
      await h.settled();
      List<(String, double, bool)> journal() => [
        for (final l in h.container.read(journalProvider('fit')).value!)
          (l.note, l.amount, l.collected),
      ];
      for (final (i, id) in ids.indexed) {
        await h.tasks.close(h.task(id));
        await h.settled();
        expect(journal().length, [0, 0, 1, 1, 2][i]);
      }
      expect(journal().first, ('T4', 1, true));
      await h.tasks.close(h.task(big));
      expect(await balances(), {'fit': closeTo(4.5, 1e-6)});
      expect(journal().first, ('Groß', 2.5, false));
    });

    test('parts are worth half, typed amounts win', () async {
      final a = await h.add('a', more: withXp(5));
      final b = await h.add('b', parent: a), c = await h.add('c', parent: b);
      expect(h.task(b).fullXp, 2.5);
      expect(h.task(c).fullXp, 1.25);
      expect(h.task(await h.add('d')).fullXp, 10, reason: 'default');
      expect(h.task(await h.add('e', parent: a, more: withXp(7))).fullXp, 7);
    });

    test('currencies can be spent on credit', () async {
      await h.store.write([
        const RewardsCompanion(id: Value('film'), name: Value('Film')),
        const PricesCompanion(
          id: Value('film:coin'),
          rewardId: Value('film'),
          account: Value('coin'),
          amount: Value(30),
        ),
      ]);
      await h.settled();
      Offer film() => h.container.read(offersProvider).single;
      expect(ledger().missing(film()).single.id, 'coin');
      await h.store.write([
        const AccountsCompanion(id: Value('coin'), credit: Value(50)),
      ]);
      await h.settled();
      expect(ledger().missing(film()), isEmpty);
      await ledger().buy(film());
      expect(await balances(), {'coin': -30});
      expect(
        ledger().missing(film()).single.id,
        'coin',
        reason: 'only 20 left',
      );
      expect(correctedBalance('+10', -30), -20);
      expect(correctedBalance('-10', -30), -30);
    });

    group('goals', () {
      Future<void> track(String day, double meters) async {
        final (y, m, d) = (
          int.parse(day.substring(0, 4)),
          int.parse(day.substring(5, 7)),
          int.parse(day.substring(8)),
        );
        await h.container
            .read(trackingActions)
            .saveEntry(
              activityId: 'run',
              at: DateTime(y, m, d, 12),
              sets: [
                {'distance': meters},
              ],
            );
      }

      Future<Map<String, double>> settled() async {
        await h.settled();
        await ledger().settleGoals();
        return balances();
      }

      GoalsCompanion goal({double least = 0, double? most}) => GoalsCompanion(
        id: const Value('g'),
        activityId: const Value('run'),
        metricId: const Value('distance'),
        value: Value(least),
        most: Value(most),
        xp: const Value(20),
        rewardFrom: const Value('2026-12-21'),
      );

      test('bring something once per week, and only while kept', () async {
        await track('2026-12-18', 9000); // before the reward existed
        await h.store.write([
          goal(least: 5000),
          Ledger.gives('g', 'coin', amount: 3),
          Ledger.gives('g', 'fit'),
        ]);
        expect(await settled(), isEmpty);
        await track('2026-12-22', 3000);
        expect(await settled(), isEmpty);
        await track('2026-12-23', 3000);
        expect(await settled(), {'fit': 20, 'coin': 3});
        await track('2026-12-24', 3000);
        expect(await settled(), {'fit': 20, 'coin': 3}, reason: 'once');
        await h.goTo('2026-12-29');
        await track('2026-12-28', 6000);
        expect(await settled(), {'fit': 40, 'coin': 6});

        await h.store.write([goal(least: 7000)]);
        expect(await settled(), {'fit': 20, 'coin': 3}, reason: 'missed now');
      });

      test('with a limit are settled when the time is over', () async {
        await h.store.write([goal(most: 5000)]);
        expect(await settled(), isEmpty);
        await h.goTo('2026-12-29');
        expect(await settled(), {'xp': 20}, reason: 'nothing is within it');
        await track('2026-12-25', 9000);
        expect(await settled(), isEmpty, reason: 'added later');
      });
    });

    test('shop and inventory', () async {
      await h.store.write([
        const RewardsCompanion(
          id: Value('film'),
          name: Value('Film'),
          factor: Value(1.1),
          stock: Value(2),
        ),
        const PricesCompanion(
          id: Value('film:coin'),
          rewardId: Value('film'),
          account: Value('coin'),
          amount: Value(100),
        ),
        const BookingsCompanion(
          id: Value('start'),
          account: Value('coin'),
          amount: Value(250),
        ),
      ]);
      await h.settled();
      Offer offer() => h.container.read(offersProvider).single;
      expect(offer().cost(), {'coin': 100});
      expect(ledger().missing(offer()), isEmpty);
      await ledger().buy(offer());
      await h.settled();
      expect((offer().cost()['coin'], offer().left), (110, 1));
      final mistake = await ledger().buy(offer());
      expect(await balances(), {'coin': 40});
      expect(offer().left, 0);
      expect(ledger().missing(offer()).single.name, 'Münzen');
      await mistake.undo();
      expect(await balances(), {'coin': 150});

      final (reward, items) = h.container.read(inventoryProvider).single;
      expect((reward.name, items.length), ('Film', 1));
      await ledger().use(items.single);
      await h.settled();
      expect(h.container.read(inventoryProvider), isEmpty);
      expect(offer().cost(), {'coin': 110}, reason: 'using changes no price');
    });

    test('every currency has its own rules, old prices keep theirs', () async {
      const day = Duration.millisecondsPerDay;
      final now = DateTime.now().millisecondsSinceEpoch;
      await h.store.write([
        const RewardsCompanion(
          id: Value('film'),
          factor: Value(2),
          surcharge: Value(5),
          coolDays: Value(1),
        ),
        for (final id in ['old', 'grows', 'cools'])
          PricesCompanion(
            id: Value('film:$id'),
            rewardId: const Value('film'),
            account: Value(id),
            amount: const Value(100),
          ),
        const PricesCompanion(
          id: Value('film:grows'),
          factor: Value(1),
          surcharge: Value(20),
        ),
        const PricesCompanion(
          id: Value('film:cools'),
          factor: Value(3),
          coolDays: Value(10),
        ),
        for (final (id, days) in [('a', 6), ('b', 5)])
          PurchasesCompanion(
            id: Value(id),
            rewardId: const Value('film'),
            at: Value(now - days * day),
          ),
      ]);
      await h.settled();
      final offer = h.container.read(offersProvider).single;
      expect(offer.cost(), {'old': 100, 'grows': 140, 'cools': 466});
      expect(offer.cost(1)['old'], 205);
    });
  });
}
