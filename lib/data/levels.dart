import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/rewards.dart';
import '../core/units.dart';
import 'db.dart';
import 'ledger.dart';
import 'providers.dart';
import 'tree.dart';

extension StepsOf on LevelGain {
  LevelSteps get steps => (
    first: firstLevel,
    every: every,
    last: lastLevel,
    base: amount,
    factor: factor,
    surcharge: surcharge,
  );
}

/// Of all profiles.
final levelGainsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.levelGains)
        ..where((g) => g.deleted.not())
        ..orderBy([(g) => OrderingTerm(expression: g.sort)]))
      .watch();
});

/// Those that can bring something in the present profile. Without the skill,
/// currency or reward they need the others wait for it to come back.
final levelGainsHereProvider = Provider((ref) {
  final here = ref.watch(hereProvider);
  final rewards = {for (final r in ref.watch(rewardsProvider)) r.id};
  return [
    for (final g in ref.watch(levelGainsProvider).value ?? <LevelGain>[])
      if (here.shows(g.profiles) &&
          (g.skillId == null || here.accounts.containsKey(g.skillId)) &&
          (here.accounts.containsKey(g.account) ||
              rewards.contains(g.rewardId)))
        g,
  ];
});

/// What somebody has just got for a level.
typedef LevelUp = ({String of, int level, String gain});

final levelLedger = Provider(LevelLedger.new);

/// Gives what [LevelGains] promise. Each level of each skill or profile has a
/// fixed source, "rule@skill@level", so several devices give it once.
class LevelLedger {
  LevelLedger(this.ref);
  final Ref ref;

  Future<void> _last = Future.value();

  /// Gives what is due, and takes back what belongs to levels that are lost
  /// again, such as after opening a task once more. One run after the other,
  /// so that nothing is reported twice.
  Future<List<LevelUp>> settle() {
    final run = _last.then((_) => _settle());
    _last = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Everything is read at once and from the database. Parts of it, such as
  /// while the app starts, would make levels look lost.
  Future<List<LevelUp>> _settle() async {
    final store = ref.read(storeProvider), db = store.db;
    final now = DateTime.now().millisecondsSinceEpoch;
    final (rows, ups) = await db.transaction(() async {
      final rows = <Insertable>[], ups = <LevelUp>[];
      final rules = await (db.select(
        db.levelGains,
      )..where((g) => g.deleted.not())).get();
      if (rules.isEmpty) return (rows, ups);
      final tree = Tree(
        accounts: await (db.select(
          db.accounts,
        )..where((a) => a.deleted.not())).get(),
        profiles: await (db.select(
          db.profiles,
        )..where((p) => p.deleted.not())).get(),
      );
      final rewards = {
        for (final r in await (db.select(
          db.rewards,
        )..where((r) => r.deleted.not())).get())
          r.id: r.name,
      };
      final curve = curveOf({
        for (final s in await db.select(db.settings).get()) s.id: s.value,
      });
      final all = await _balances(db);
      final past = <int, Map<String, double>>{};
      int level(double xp) => levelOf(xp, curve.base, curve.factor).level;

      for (final g in rules) {
        final currency = tree.accounts[g.account], reward = rewards[g.rewardId];
        if (currency == null && reward == null) continue;
        final before = past[g.since] ??= await _balances(db, g.since);
        // By source, those that can still be taken back have a row for that.
        final given = <String, List<Insertable>>{};
        for (final b
            in await (db.select(db.bookings)..where(
                  (b) =>
                      b.id.isBetweenValues('${g.id}@', '${g.id}@~') &
                      b.deleted.not(),
                ))
                .get()) {
          (given[b.source] ??= []).addAll([
            if (b.at > g.since)
              BookingsCompanion(id: Value(b.id), deleted: const Value(true)),
          ]);
        }
        for (final p
            in await (db.select(db.purchases)..where(
                  (p) =>
                      p.id.isBetweenValues('${g.id}@', '${g.id}@~') &
                      p.deleted.not(),
                ))
                .get()) {
          (given[p.id.split(':').first] ??= []).addAll([
            if (p.at > g.since && p.usedAt == null)
              PurchasesCompanion(id: Value(p.id), deleted: const Value(true)),
          ]);
        }

        for (final (:id, :name, :xp) in _owners(tree, g)) {
          final reached = level(xp(all)), steps = g.steps;
          for (final MapEntry(key: source, value: back) in given.entries) {
            final [_, owner, at] = source.split('@');
            if (owner == id && int.parse(at) > reached) rows.addAll(back);
          }
          int? next = steps.after(level(xp(before)));
          for (; next != null && next <= reached; next = steps.after(next)) {
            final source = '${g.id}@$id@$next', amount = steps.at(next);
            if (given.containsKey(source)) continue;
            final note = name.isEmpty ? 'Level $next' : '$name: Level $next';
            if (currency != null && amount > 0) {
              rows.add(
                BookingsCompanion(
                  id: Value('$source:${currency.id}'),
                  source: Value(source),
                  account: Value(currency.id),
                  amount: Value(amount),
                  at: Value(now),
                  note: Value(note),
                  deleted: const Value(false),
                ),
              );
            }
            final pieces = currency == null ? amount.clamp(0, 100).round() : 0;
            rows.addAll([
              for (var i = 0; i < pieces; i++)
                PurchasesCompanion(
                  id: Value('$source:$i'),
                  rewardId: Value(g.rewardId!),
                  at: Value(now),
                  deleted: const Value(false),
                ),
            ]);
            if (currency != null && amount > 0 || pieces > 0) {
              ups.add((
                of: name,
                level: next,
                gain: currency != null
                    ? '+${formatNumber(amount)} ${currency.name}'
                    : pieces == 1
                    ? '„$reward“'
                    : '$pieces × „$reward“',
              ));
            }
          }
        }
      }
      if (rows.isNotEmpty) await store.write(auto: true, rows);
      return (rows, ups);
    });
    return rows.isEmpty ? const [] : ups;
  }

  /// Whose levels [g] counts. The whole profile has no name.
  static List<
    ({String id, String name, double Function(Map<String, double>) xp})
  >
  _owners(Tree tree, LevelGain g) {
    final skills = [
      for (final a in tree.accounts.values)
        if (a.kind == AccountKind.skill)
          if (g.skillId != null
              ? a.id == g.skillId
              : g.kind == LevelKind.skills &&
                    tree
                        .sharing(g.profiles)
                        .intersection(tree.sharing(a.profiles))
                        .isNotEmpty)
            a,
    ];
    return [
      for (final s in skills)
        (id: s.id, name: s.name, xp: (balances) => balances[s.id] ?? 0),
      if (g.skillId == null && g.kind == LevelKind.total)
        for (final p in tree.sharing(g.profiles))
          (
            id: p,
            name: '',
            xp: (balances) => experienceIn(tree.within(p), balances),
          ),
    ];
  }

  /// Sum of all bookings per account, or of those until [until].
  static Future<Map<String, double>> _balances(Db db, [int? until]) async => {
    for (final r
        in await db
            .customSelect(
              'SELECT account, SUM(amount) amount FROM bookings '
              'WHERE deleted = 0 AND (?1 IS NULL OR at <= ?1) GROUP BY account',
              variables: [Variable<int>(until)],
            )
            .get())
      r.read<String>('account'): r.read<double>('amount'),
  };

  /// Changed terms or a changed curve only count from now on. Without this,
  /// levels would seem to be reached or lost by that.
  Future<List<Insertable>> fromNow() async {
    final db = ref.read(storeProvider).db;
    return [
      for (final g in await (db.select(
        db.levelGains,
      )..where((g) => g.deleted.not())).get())
        LevelGainsCompanion(
          id: Value(g.id),
          since: Value(DateTime.now().millisecondsSinceEpoch),
        ),
    ];
  }
}
