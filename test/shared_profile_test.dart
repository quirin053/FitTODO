import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/folder.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/sharing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('fittodo_wg'));
  tearDown(() => dir.delete(recursive: true));

  Future<Harness> person() async {
    final h = await Harness.create();
    await h.store.setLocal('profile', 'wg');
    h.container
      ..listen(spacesProvider, (_, _) {})
      ..listen(foldersProvider, (_, _) {})
      ..listen(pursesProvider, (_, _) {})
      ..listen(shopRowsProvider, (_, _) {})
      ..listen(offersProvider, (_, _) {});
    return h;
  }

  Future<void> exchange(List<Harness> all) async {
    for (var i = 0; i < 2; i++) {
      for (final h in all) {
        await h.settled();
        await h.container.read(ledgerProvider).settleShared();
        await h.container.read(ledgerProvider).publish();
        expect((await syncSpaces(h.store)).$2, isEmpty);
        await h.settled();
      }
    }
  }

  Map<String, double> purses(Harness h) => h.container.read(pursesProvider);
  Map<String, double> others(Harness h, String account) => {
    for (final MapEntry(:key, :value)
        in (h.container.read(othersProvider).value?[account] ??
                const <String, double>{})
            .entries)
      h.tree.people[key]!.name: value,
  };
  Offer offer(Harness h, String id) =>
      h.container.read(offersProvider).firstWhere((o) => o.reward.id == id);
  Future<String> files() async => [
    for (final sub in await Folder(dir.path).folders())
      for (final f in await Folder(dir.path).files(sub))
        await Folder(dir.path).read('$sub/$f'),
  ].join('\n');

  /// Anna has shared the profile "WG" with a currency and a reward. She had 7
  /// coins before.
  Future<(Harness, Harness)> pair({bool keep = true}) async {
    final a = await person(), b = await person();
    await a.store.write([
      const ProfilesCompanion(id: Value('wg'), name: Value('WG')),
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Putzen'),
        profile: Value('wg'),
      ),
      const AccountsCompanion(
        id: Value('gold'),
        name: Value('Gold'),
        profiles: Value('main wg'),
      ),
      const AccountsCompanion(
        id: Value('own'),
        name: Value('Taschengeld'),
        profiles: Value('main wg'),
      ),
      const RewardsCompanion(
        id: Value('film'),
        name: Value('Kino'),
        profiles: Value('wg'),
      ),
      const RewardsCompanion(
        id: Value('secret'),
        name: Value('Geheim'),
        profiles: Value('wg'),
      ),
      for (final r in ['film', 'secret'])
        PricesCompanion(
          id: Value('$r:gold'),
          rewardId: Value(r),
          account: const Value('gold'),
          amount: const Value(4),
          factor: const Value(2),
        ),
      const BookingsCompanion(
        id: Value('old:gold'),
        source: Value('old'),
        account: Value('gold'),
        amount: Value(7),
        at: Value(1),
        note: Value('Geburtstag'),
      ),
    ]);
    await a.settled();
    final share = a.container.read(sharing);
    await share.share('wg', isProfile: true, path: dir.path, name: 'Anna');
    await a.settled();
    await share.open('wg', rewards: {'film'}, keep: keep);
    await exchange([a]);
    final join = b.container.read(sharing);
    final (space, _) = await join.look(dir.path);
    await join.join(space, dir.path, 'Ben');
    await exchange([b, a, b]);
    return (a, b);
  }

  Future<String> bath(Harness h) async {
    final id = await h.add(
      'Bad',
      lists: {'l'},
      more: const TasksCompanion(profile: Value('wg'), xp: Value(10)),
    );
    await h.store.write([
      Ledger.gives(id, 'gold', amount: 5),
      Ledger.gives(id, 'own', amount: 3),
    ]);
    await h.settled();
    return id;
  }

  test('balances are for each person, private things stay private', () async {
    final (a, b) = await pair();
    expect(b.tree.accounts.keys, ['gold']);
    expect(b.container.read(rewardsProvider).single.name, 'Kino');
    expect((purses(a)['gold'], purses(b)['gold']), (7, null));
    expect(others(b, 'gold'), {'Anna': 7});

    final id = await bath(a);
    await exchange([a, b]);
    await b.tasks.close(b.task(id));
    await exchange([b, a]);
    expect((purses(a)['gold'], purses(b)['gold']), (7, 5));
    expect(purses(a)['own'], isNull);
    expect(others(a, 'gold'), {'Ben': 5});
    expect(others(a, generalXp('wg')), {'Ben': 10});
    // Levels are the own ones alone.
    expect(purses(a)[generalXp('wg')], isNull);

    // Prices rise for each person alone.
    await b.container.read(ledgerProvider).buy(offer(b, 'film'));
    await exchange([b, a]);
    expect(offer(b, 'film').cost(), {'gold': 8});
    expect(offer(a, 'film').cost(), {'gold': 4});
    await a.container.read(ledgerProvider).buy(offer(a, 'secret'));
    await exchange([a, b]);
    expect(others(b, 'gold'), {'Anna': 3});
    final text = await files();
    for (final word in ['Geburtstag', 'Geheim', 'Taschengeld']) {
      expect(text, isNot(contains(word)));
    }
    expect(text, contains('Kino'));
  });

  test('a common purse adds up and raises prices for all', () async {
    final (a, b) = await pair();
    await b.store.write([
      const AccountsCompanion(id: Value('gold'), pooled: Value(true)),
    ]);
    await exchange([b, a]);
    expect((purses(a)['gold'], purses(b)['gold']), (7, 7));
    final ledger = b.container.read(ledgerProvider);
    expect(ledger.missing(offer(b, 'film')), isEmpty);
    await ledger.buy(offer(b, 'film'));
    await exchange([b, a]);
    expect((purses(a)['gold'], purses(b)['gold']), (3, 3));
    expect(offer(a, 'film').cost(), {'gold': 8});
    expect(a.container.read(inventoryProvider), isEmpty);
    // Back again, everybody has what is left of the own.
    await a.store.write([
      const AccountsCompanion(id: Value('gold'), pooled: Value(false)),
    ]);
    await exchange([a, b]);
    expect((purses(a)['gold'], purses(b)['gold']), (7, -4));
  });

  test('sharing can begin at zero and end again', () async {
    final (a, b) = await pair(keep: false);
    expect(purses(a)['gold'], 0);
    expect(others(b, 'gold'), {'Anna': 0});
    final id = await bath(a);
    await a.tasks.close(a.task(id));
    await exchange([a, b]);
    expect(others(b, 'gold'), {'Anna': 5});
    final change = await a.container.read(sharing).close('accounts', 'gold');
    await exchange([a, b]);
    expect(b.tree.accounts, isEmpty);
    expect(purses(a)['gold'], 5);
    await change.undo();
    await exchange([a, b]);
    expect(b.tree.accounts.keys, ['gold']);
    // Leaving with everything keeps the own balance.
    await a.container.read(sharing).leave('wg', keep: true);
    await exchange([a, b]);
    expect(purses(a)['gold'], 5);
    expect(a.tree.profiles, hasLength(2));
    expect(b.tree.accounts.keys, ['gold']);
  });
}
