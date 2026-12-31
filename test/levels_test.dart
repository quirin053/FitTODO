import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:fittodo/core/rewards.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/levels.dart';
import 'package:fittodo/data/trash.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  LevelSteps steps({
    int first = 2,
    int every = 1,
    int? last,
    double base = 10,
    double factor = 1,
    double surcharge = 0,
  }) => (
    first: first,
    every: every,
    last: last,
    base: base,
    factor: factor,
    surcharge: surcharge,
  );

  test('further levels bring more', () {
    List<double> of(LevelSteps s) => [for (var l = 2; l < 6; l++) s.at(l)];
    expect(of(steps()), [10, 10, 10, 10]);
    expect(of(steps(factor: 1.5)), [10, 15, 23, 34]);
    expect(of(steps(surcharge: 5)), [10, 15, 20, 25]);
    expect(of(steps(base: .5, factor: 1.5)), [.5, .75, 1.13, 1.69]);
    expect(steps(surcharge: -4).at(9), 0, reason: 'never below zero');
    expect(steps(factor: 1e9).at(1000), 1e9, reason: 'stays finite');
    expect(steps(first: 5, every: 5, factor: 2).at(15), 40);
  });

  test('only some levels bring something', () {
    final s = steps(first: 5, every: 5, last: 15);
    expect(
      [
        for (var l = 1; l < 25; l++)
          if (s.includes(l)) l,
      ],
      [5, 10, 15],
    );
    expect([1, 4, 5, 9, 10, 15].map(s.after), [5, 5, 10, 10, 15, null]);
    expect(steps(first: 20, last: 20).after(19), 20);
  });

  group('settling', () {
    late Harness h;

    Future<List<String>> settle() async {
      final ups = await h.container.read(levelLedger).settle();
      await h.settled();
      return [for (final u in ups) '${u.of} ${u.level} ${u.gain}'.trim()];
    }

    Future<double> coins() async {
      await h.settled();
      return h.container.read(balancesProvider).value?['coin'] ?? 0;
    }

    Future<void> xp(String account, double amount) async {
      await h.container.read(ledgerProvider).correct(account, amount);
      await h.settled();
    }

    Future<List<Purchase>> gifts() => (h.store.db.select(
      h.store.db.purchases,
    )..where((p) => p.deleted.not())).get();

    setUp(() async {
      h = await Harness.create(today: '2026-12-31');
      h.container
        ..listen(balancesProvider, (_, _) {})
        ..listen(inventoryProvider, (_, _) {})
        ..listen(offersProvider, (_, _) {});
      await h.store.write([
        // Level n takes 100 each.
        const SettingsCompanion(id: Value('levelFactor'), value: Value('1')),
        const AccountsCompanion(id: Value('coin'), name: Value('Münzen')),
        const RewardsCompanion(id: Value('kino'), name: Value('Kino')),
        const PricesCompanion(
          id: Value('kino:coin'),
          rewardId: Value('kino'),
          account: Value('coin'),
          amount: Value(10),
          factor: Value(2),
        ),
        for (final s in ['fit', 'mut'])
          AccountsCompanion(
            id: Value(s),
            name: Value(s),
            kind: const Value(AccountKind.skill),
          ),
      ]);
      await h.settled();
    });

    const total = LevelGainsCompanion(
      id: Value('g'),
      account: Value('coin'),
      amount: Value(10),
      surcharge: Value(5),
    );

    test('every level pays once', () async {
      await h.store.write([total]);
      final id = await h.add(
        'Kochen',
        more: const TasksCompanion(xp: Value(250)),
      );
      await h.tasks.close(h.task(id));
      expect(await settle(), ['2 +10 Münzen', '3 +15 Münzen']);
      expect(await settle(), isEmpty);
      expect(await coins(), 25);

      await h.tasks.reopen(h.task(id));
      expect(await settle(), isEmpty);
      expect(await coins(), 0, reason: 'taken back with the experience');

      await h.tasks.close(h.task(id));
      expect(await settle(), hasLength(2));
      expect(await coins(), 25);
    });

    test('two runs at once report it once', () async {
      await h.store.write([total]);
      await xp('xp', 100);
      final both = await Future.wait([settle(), settle()]);
      expect(both.expand((x) => x), ['2 +10 Münzen']);
    });

    test('two devices give a level once', () async {
      await h.store.write([total]);
      await xp('xp', 250);
      final other = await Harness.create(today: '2026-12-31');
      other.container.listen(balancesProvider, (_, _) {});
      await other.store.apply(await h.store.snapshot());
      await other.settled();
      // Both notice it before they hear from each other.
      expect(await settle(), hasLength(2));
      expect(await other.container.read(levelLedger).settle(), hasLength(2));
      await h.store.apply(await other.store.snapshot());
      await other.store.apply(await h.store.snapshot());
      expect(await settle(), isEmpty);
      expect(await other.container.read(levelLedger).settle(), isEmpty);
      await other.settled();
      expect(await coins(), 25);
      expect(other.container.read(balancesProvider).value?['coin'], 25);
    });

    test('skills count for themselves', () async {
      await h.store.write([
        const LevelGainsCompanion(
          id: Value('all'),
          kind: Value(LevelKind.skills),
          account: Value('coin'),
        ),
        const LevelGainsCompanion(
          id: Value('one'),
          skillId: Value('fit'),
          account: Value('coin'),
          amount: Value(100),
        ),
      ]);
      await xp('fit', 100);
      await xp('mut', 50);
      expect(
        await settle(),
        [
          'fit: 2 +1 Münzen',
          'fit: 2 +100 Münzen',
        ].map((t) => t.replaceFirst(':', '')),
      );
      await xp('mut', 100);
      expect(await settle(), ['mut 2 +1 Münzen']);
      expect(await coins(), 102);
    });

    test(
      'a reward lies in the inventory and does not raise its price',
      () async {
        await h.store.write([
          const LevelGainsCompanion(
            id: Value('g'),
            rewardId: Value('kino'),
            amount: Value(2),
          ),
        ]);
        await xp('xp', 100);
        expect(await settle(), ['2 2 × „Kino“']);
        expect(await gifts(), hasLength(2));
        expect((await gifts()).every((p) => p.isGift), true);
        expect(h.container.read(inventoryProvider).single.$2, hasLength(2));
        expect(h.container.read(offersProvider).single.cost(), {'coin': 10});

        await h.container.read(ledgerProvider).use((await gifts()).first);
        await xp('xp', 0);
        await settle();
        expect((await gifts()).single.usedAt, isNotNull, reason: 'it is used');
      },
    );

    test('a new or changed one counts from then on', () async {
      await xp('xp', 250);
      final later = DateTime.now().millisecondsSinceEpoch + 1000;
      await h.store.write([total.copyWith(since: Value(later))]);
      expect(await settle(), isEmpty);
      // Reached after that.
      await h.store.write([
        BookingsCompanion(
          id: const Value('x:xp'),
          source: const Value('x'),
          account: const Value('xp'),
          amount: const Value(100),
          at: Value(later + 1),
        ),
      ]);
      expect(await settle(), ['4 +20 Münzen']);

      await h.store.write([total.copyWith(since: const Value(0))]);
      expect(await settle(), ['2 +10 Münzen', '3 +15 Münzen']);
      expect(await coins(), 45);
    });

    test('another curve neither gives nor takes', () async {
      await h.store.write([total]);
      await xp('xp', 250);
      await settle();
      expect(await coins(), 25);
      for (final base in ['10', '1000']) {
        // Bookings of the same millisecond are still before.
        await h.store.write([
          SettingsCompanion(id: const Value('levelBase'), value: Value(base)),
          ...await h.container.read(levelLedger).fromNow(),
        ]);
        expect(await settle(), isEmpty);
        expect(await coins(), 25);
      }
    });

    test(
      'nothing happens without the currency, and it can come back',
      () async {
        await h.store.write([
          total,
          const AccountsCompanion(id: Value('coin'), deleted: Value(true)),
        ]);
        await xp('xp', 100);
        expect(await settle(), isEmpty);
        expect(h.container.read(levelGainsHereProvider), isEmpty);
        await h.store.write([
          const LevelGainsCompanion(id: Value('g'), deleted: Value(true)),
        ]);
        final gone = (await trashOf(h.store.db))
            .firstWhere((d) => d.kind == Kind.levelGains);
        expect(gone.name, 'Gesamtlevel: 10 Münzen');
        await recover(h.store, gone);
        await h.store.write([
          const AccountsCompanion(id: Value('coin'), deleted: Value(false)),
        ]);
        expect(await settle(), ['2 +10 Münzen']);
      },
    );
  });
}
