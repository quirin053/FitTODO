import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/period.dart';
import '../core/rewards.dart';
import '../core/units.dart';
import 'db.dart';
import 'goals.dart';
import 'providers.dart';
import 'roles.dart';
import 'store.dart';
import 'task_actions.dart';
import 'tracking.dart';
import 'tree.dart';

/// Account for experience that belongs to no skill, one per profile.
String generalXp(String profile) =>
    profile == mainProfile ? 'xp' : 'xp:$profile';

/// Sum of all bookings per account.
final balancesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  final sum = db.bookings.amount.sum();
  return (db.selectOnly(db.bookings)
        ..addColumns([db.bookings.account, sum])
        ..where(db.bookings.deleted.not())
        ..groupBy([db.bookings.account]))
      .map((r) => MapEntry(r.read(db.bookings.account)!, r.read(sum) ?? 0.0))
      .watch()
      .map(Map.fromEntries);
});

/// What others have on the accounts of a shared profile, by account and
/// person.
final othersProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db, roles = ref.watch(rolesProvider);
  return db
      .customSelect(
        'SELECT account, person_id, SUM(amount) amount FROM shared_bookings '
        'WHERE deleted = 0 GROUP BY account, person_id',
        readsFrom: {db.sharedBookings},
      )
      .watch()
      .map((rows) {
        final result = <String, Map<String, double>>{};
        for (final r in rows) {
          final person = r.read<String>('person_id');
          if (roles.isMe(person)) continue;
          (result[r.read<String>('account')] ??= {})[person] = r.read('amount');
        }
        return result;
      });
});

/// What each account has to offer: the own balance, or that of all together
/// where they keep one purse.
final pursesProvider = Provider((ref) {
  final own = ref.watch(balancesProvider).value ?? const <String, double>{};
  final others = ref.watch(othersProvider).value ?? const {};
  final tree = ref.watch(treeProvider);
  return {
    ...own,
    for (final a in tree.purses)
      if (a.pooled && tree.pays.containsKey(a.space))
        a.id: [
          own[a.id] ?? 0.0,
          ...?others[a.id]?.values,
        ].reduce((a, b) => a + b),
  };
});

/// Experience for the second level and how much each further one takes.
typedef Curve = ({double base, double factor});

Curve curveOf(Map<String, String> settings) => (
  base: double.tryParse(settings['levelBase'] ?? '') ?? 100,
  factor: double.tryParse(settings['levelFactor'] ?? '') ?? 1.2,
);

final curveProvider = Provider(
  (ref) => curveOf(ref.watch(settingsProvider).value ?? const {}),
);

final levelProvider = Provider.family<Level, double>((ref, xp) {
  final curve = ref.watch(curveProvider);
  return levelOf(xp, curve.base, curve.factor);
});

final skillLevelProvider = Provider.family<Level, String>(
  (ref, id) => ref.watch(levelProvider(ref.watch(pursesProvider)[id] ?? 0)),
);

/// Level of the character: all experience of the present profile together.
final totalLevelProvider = Provider<Level>((ref) {
  final balances = ref.watch(balancesProvider).value ?? const {};
  return ref.watch(
    levelProvider(experienceIn(ref.watch(hereProvider), balances)),
  );
});

/// All experience in the profile of [tree].
double experienceIn(Tree tree, Map<String, double> balances) {
  bool counts(String account) => switch (account.split(':')) {
    ['xp'] => tree.profile == mainProfile,
    ['xp', final profile] => tree.home(profile) == tree.profile,
    _ => tree.ownAccounts.any(
      (a) => a.id == account && a.kind == AccountKind.skill,
    ),
  };
  return [
    0.0,
    for (final MapEntry(:key, :value) in balances.entries)
      if (counts(key)) value,
  ].reduce((a, b) => a + b);
}

/// A reward as the shop shows it now.
class Offer {
  Offer(this.reward, this.prices, this.sold, this._now);

  final Reward reward;

  /// By account.
  final Map<String, Pricing> prices;

  /// Times of all purchases, also those of others if they pay from the same
  /// purse. Gifts are none.
  final List<int> sold;
  final int _now;

  /// What the purchase after [more] others costs.
  Map<String, double> cost([int more = 0]) => prices.map(
    (account, p) => MapEntry(account, p.at(sold, _now, more: more)),
  );

  int? get left => reward.stock == null
      ? null
      : (reward.stock! - sold.length).clamp(0, 1 << 31);
}

final shopRowsProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  // Drift shares streams of equal queries, so the text must be unique.
  return db
      .customSelect(
        "SELECT 'shop'",
        readsFrom: {
          db.rewards, db.prices, db.purchases, db.sharedPurchases, //
        },
      )
      .watch()
      .asyncMap(
        (_) => db.transaction(
          () async => (
            rewards: await (db.select(
              db.rewards,
            )..orderBy([(r) => OrderingTerm(expression: r.sort)])).get(),
            prices: await (db.select(
              db.prices,
            )..where((p) => p.deleted.not())).get(),
            purchases: await (db.select(
              db.purchases,
            )..where((p) => p.deleted.not())).get(),
            shared: await (db.select(
              db.sharedPurchases,
            )..where((p) => p.deleted.not())).get(),
          ),
        ),
      );
});

/// Rewards of all profiles.
final rewardsProvider = Provider(
  (ref) => [
    for (final r in ref.watch(shopRowsProvider).value?.rewards ?? <Reward>[])
      if (!r.deleted) r,
  ],
);

final offersProvider = Provider((ref) {
  final rows = ref.watch(shopRowsProvider).value;
  if (rows == null) return <Offer>[];
  ref.watch(todayProvider); // prices cool down
  final tree = ref.watch(hereProvider);
  final now = DateTime.now().millisecondsSinceEpoch;
  bool pooled(Reward r) => rows.prices.any(
    (p) =>
        p.rewardId == r.id &&
        p.amount > 0 &&
        (tree.accounts[p.account]?.pooled ?? false),
  );
  return [
    for (final r in rows.rewards)
      if (!r.deleted && tree.shows(r.profiles))
        Offer(
          r,
          {
            for (final p in rows.prices)
              if (p.rewardId == r.id && p.amount > 0)
                p.account: (
                  base: p.amount,
                  factor: p.factor ?? r.factor,
                  surcharge: p.factor == null ? r.surcharge : p.surcharge,
                  coolDays: p.factor == null ? r.coolDays : p.coolDays,
                ),
          },
          [
            for (final p in rows.purchases)
              if (p.rewardId == r.id && !p.isGift) p.at,
            if (pooled(r))
              for (final p in rows.shared)
                if (p.rewardId == r.id && !tree.roles.isMe(p.personId)) p.at,
          ],
          now,
        ),
  ];
});

/// Unused purchases per reward. Rewards that left the shop stay usable.
final inventoryProvider = Provider((ref) {
  final rows = ref.watch(shopRowsProvider).value;
  if (rows == null) return <(Reward, List<Purchase>)>[];
  final tree = ref.watch(hereProvider);
  return [
    for (final r in rows.rewards.where((r) => tree.shows(r.profiles)))
      if ([
            for (final p in rows.purchases)
              if (p.rewardId == r.id && p.usedAt == null) p,
          ]
          case final items when items.isNotEmpty)
        (r, items),
  ];
});

/// A line of the journal. What brings less than 1 is [collected] until that
/// makes a whole one, and appears with the booking that did.
typedef JournalLine = ({int at, String note, double amount, bool collected});

final journalProvider = StreamProvider.autoDispose
    .family<List<JournalLine>, String>((ref, account) {
      final db = ref.watch(storeProvider).db;
      return db
          .customSelect(
            _journalSql,
            variables: [Variable(account)],
            readsFrom: {db.bookings},
          )
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                (
                  at: r.read<int>('at'),
                  note: r.read<String>('note'),
                  amount: r.read<double>('amount'),
                  collected: r.read<bool>('collected'),
                ),
            ],
          );
    });

/// What others booked last on a shared account.
final othersJournalProvider = StreamProvider.autoDispose
    .family<
      List<({String person, int at, String note, double amount})>,
      String
    >((ref, account) {
      final db = ref.watch(storeProvider).db, roles = ref.watch(rolesProvider);
      return (db.select(db.sharedBookings)
            ..where((b) => b.account.equals(account) & b.deleted.not())
            ..orderBy([(b) => OrderingTerm.desc(b.at)])
            ..limit(200))
          .watch()
          .map(
            (rows) => [
              for (final b in rows)
                if (!roles.isMe(b.personId))
                  (
                    person: b.personId,
                    at: b.at,
                    note: b.note,
                    amount: b.amount,
                  ),
            ],
          );
    });

/// The tiny part added to the sums hides binary rounding.
const _journalSql = '''
WITH small AS (
  SELECT id, at, note, amount, 1e-6 + SUM(amount) OVER (ORDER BY at, id) total
  FROM bookings WHERE account = ?1 AND deleted = 0 AND ABS(amount) < 1
)
SELECT id, at, note, amount, 0 collected FROM bookings
WHERE account = ?1 AND deleted = 0 AND ABS(amount) >= 1
UNION ALL
SELECT id, at, note,
  CAST(CAST(total AS INTEGER) - CAST(total - amount AS INTEGER) AS REAL), 1
FROM small WHERE CAST(total AS INTEGER) <> CAST(total - amount AS INTEGER)
ORDER BY at DESC, id DESC LIMIT 200''';

final ledgerProvider = Provider(Ledger.new);

/// Books what tasks and entries bring and what purchases cost.
class Ledger {
  Ledger(this.ref);
  final Ref ref;

  Store get store => ref.read(storeProvider);
  Tree get tree => ref.read(treeProvider);
  int get now => DateTime.now().millisecondsSinceEpoch;

  static YieldsCompanion gives(
    String owner,
    String account, {
    double amount = 0,
    Metric? metric,
    String unit = '',
    double exponent = 1,
    bool deleted = false,
  }) => YieldsCompanion(
    id: Value('$owner:$account:${metric?.id ?? ''}'),
    owner: Value(owner),
    account: Value(account),
    amount: Value(amount),
    metricId: Value(metric?.id),
    unit: Value(unit),
    exponent: Value(exponent),
    deleted: Value(deleted),
  );

  static BookingsCompanion _book(
    String source,
    String account,
    double amount, {
    required int at,
    required String note,
  }) => BookingsCompanion(
    id: Value('$source:$account'),
    source: Value(source),
    account: Value(account),
    amount: Value(amount),
    at: Value(at),
    note: Value(note),
    deleted: const Value(false),
  );

  /// Gains for closing [t]. The ids are fixed, so closing it on two devices
  /// books once.
  List<BookingsCompanion> ofTask(Task t, {int? at, Tree? within}) {
    final tree = within ?? this.tree;
    return [
      for (final MapEntry(:key, :value) in _gains(
        t.id,
        t.fullXp,
        tree.profileOf(t),
        tags: tree.tagsOf(t),
        skill: tree.purseOf(tree.roles.skill(t.space) ?? ''),
        within: tree,
      ).entries)
        _book(t.id, key, value, at: at ?? now, note: t.title),
    ];
  }

  /// Books what shared tasks bring to the user once anybody has closed them,
  /// and takes it back if somebody opens them again or says that it was not
  /// the user. [late] are tasks that arrived so long after they were closed
  /// that they are not loaded.
  Future<void> settleShared([Set<String> late = const {}]) async {
    var tree = this.tree;
    if (late.any((id) => !tree.byId.containsKey(id))) {
      tree = (await watchWholeTree(store.db).first).as(tree.roles);
    }
    final tasks = [
      for (final id in {
        for (final t in this.tree.tasks)
          if (t.space != null) t.id,
        ...late,
      })
        if (tree.byId[id] case final t?)
          if (t.space case final space?
              when !t.isTemplate &&
                  tree.meIn(t) != null &&
                  tree.roles.since(space) != null)
            t,
    ];
    if (tasks.isEmpty) return;
    final ids = Variable(jsonEncode([for (final t in tasks) t.id]));
    final booked = {
      for (final r
          in await store.db
              .customSelect(
                'SELECT DISTINCT source FROM bookings WHERE deleted = 0 '
                'AND source IN (SELECT value FROM json_each(?))',
                variables: [ids],
              )
              .get())
        r.read<String>('source'),
    };
    final rows = <Insertable>[];
    for (final t in tasks) {
      final paid = booked.contains(t.id), done = t.status == Status.done;
      // What the user did alone before that stays as it was.
      if (done && t.closedAt! < tree.roles.since(t.space!)!) continue;
      final earned = done && tree.earns(t, tree.doersOf(t));
      if (earned && !paid) {
        rows.addAll(ofTask(t, at: t.closedAt, within: tree));
      } else if (paid && !earned) {
        rows.addAll(await revoke([t.id]));
      }
    }
    if (rows.isNotEmpty) await store.write(auto: true, rows);
    await _showTime(tasks);
  }

  /// Tells the others how much time the user has spent on shared tasks, where
  /// that is wanted.
  Future<void> _showTime(List<Task> tasks) async {
    final tree = this.tree, rows = <Insertable>[];
    for (final t in tasks) {
      final me = tree.meIn(t)!;
      final told = tree
          .involvedIn(t)
          .where((i) => i.personId == me)
          .firstOrNull
          ?.seconds;
      final spent = tree.roles.showsTime(t.space!)
          ? tree.spent[t.id]?.round()
          : null;
      if (told == spent || told == null && (spent ?? 0) == 0) continue;
      rows.add(TaskActions.involve(t.id, me).copyWith(seconds: Value(spent)));
    }
    if (rows.isNotEmpty) await store.write(auto: true, rows);
  }

  /// What [owner] brings per account. Its skills share the [xp], without any
  /// those of its [tags] do, or [skill].
  Map<String, double> _gains(
    String owner,
    double xp,
    String profile, {
    Iterable<String> tags = const [],
    String? skill,
    Tree? within,
  }) {
    final tree = within ?? this.tree;
    final gains = <String, double>{};
    final skills = <String>{};
    for (final y in tree.yieldsOf(owner)) {
      final account = tree.purseOf(y.account);
      if (account == null) continue;
      if (tree.accounts[account]!.kind == AccountKind.skill) {
        skills.add(account);
      } else {
        gains[account] = (gains[account] ?? 0) + y.amount;
      }
    }
    if (skills.isEmpty) skills.addAll(tree.skillsOf(tags));
    if (skills.isEmpty && skill != null) skills.add(skill);
    if (skills.isEmpty) skills.add(generalXp(profile));
    for (final s in skills) {
      gains[s] = xp / skills.length;
    }
    return gains..removeWhere((_, amount) => amount == 0);
  }

  /// Books every span in which a goal was kept, and takes that back if entries
  /// change later. Fixed ids let several devices do this.
  Future<void> settleGoals() async {
    final db = store.db, today = ref.read(todayProvider);
    final goals = await (db.select(
      db.goals,
    )..where((g) => g.deleted.not() & g.rewardFrom.isNotNull())).get();
    if (goals.isEmpty) return;
    final names = GoalNames(
      await db.select(db.activities).get(),
      await db.select(db.folders).get(),
      tree,
    );
    final metrics = {
      for (final m in await db.select(db.metrics).get()) m.id: m.aggregation,
    };
    for (final g in goals) {
      final name = names.of(g);
      final how = g.counts == GoalCount.value
          ? metrics[g.metricId]
          : Aggregation.sum;
      if (name == null || how == null) continue;
      final gains = _gains(g.id, g.xp, tree.sharing(names.profilesOf(g)).first);
      if (gains.isEmpty) continue;
      final from = g.period.startOf(g.rewardFrom!);
      final current = g.period.startOf(today);
      final totals = totalsBy(
        g.period,
        await daysOf(db, g.counted, from: from).get(),
        how,
      );
      final booked = {
        for (final b
            in await (db.select(db.bookings)..where(
                  (b) =>
                      b.id.isBetweenValues('${g.id}@', '${g.id}@~') &
                      b.deleted.not(),
                ))
                .get())
          b.source,
      };
      // Only these cannot fall below what was reached.
      final grows = how == Aggregation.sum || how == Aggregation.max;
      final rows = <Insertable>[];
      for (var start = from; ; start = g.period.shift(start, 1)) {
        final source = '${g.id}@$start', over = start != current;
        final total = totals[start] ?? (how == Aggregation.sum ? 0 : null);
        final met = total != null && g.bounds.contains(total);
        final paid = booked.contains(source);
        if (met && !paid) {
          if (over || (grows ? g.most == null : g.period == Period.total)) {
            rows.addAll([
              for (final MapEntry(:key, :value) in gains.entries)
                _book(
                  source,
                  key,
                  value,
                  at: now,
                  note: 'Goal „$name“ ${g.period.per}',
                ),
            ]);
          }
        } else if (paid && !met && (over || grows)) {
          rows.addAll(await revoke([source]));
        }
        if (start.compareTo(current) >= 0) break;
      }
      if (rows.isNotEmpty) await store.write(auto: true, rows);
    }
  }

  /// Gains for an entry, replacing what it brought before. Without [tags] those
  /// count that it has already.
  Future<List<BookingsCompanion>> ofEntry(
    String id,
    String? activityId,
    Map<String, double> values, {
    int? at,
    Set<String>? tags,
  }) async {
    final t = store.db.taggings;
    tags ??= {
      for (final x in await (store.db.select(
        t,
      )..where((t) => t.owner.equals(id) & t.deleted.not())).get())
        x.tagId,
    };
    final metrics = {
      for (final m in ref.read(metricsProvider).value ?? <Metric>[]) m.id: m,
    };
    final gains = <String, double>{};
    final yields = [
      ...tree.yieldsOf(activityId ?? ''),
      for (final id in tags)
        if (tree.tags.containsKey(id)) ...tree.yieldsOf(id),
    ];
    for (final y in yields) {
      final metric = metrics[y.metricId], value = values[y.metricId];
      if (metric == null || value == null) continue;
      final units = value / metric.dimension.factor(y.unit);
      gains[y.account] =
          (gains[y.account] ?? 0) + earn(units, y.amount, y.exponent);
    }
    final name = (ref.read(activitiesProvider).value ?? <Activity>[])
        .where((a) => a.id == activityId)
        .firstOrNull
        ?.name;
    final rows = [
      for (final MapEntry(:key, :value) in gains.entries)
        if (value > 0) _book(id, key, value, at: at ?? now, note: name ?? ''),
    ];
    final ids = {for (final r in rows) r.id};
    return [
      for (final r in await revoke([id]))
        if (!ids.contains(r.id)) r,
      ...rows,
    ];
  }

  /// Takes back everything that was booked for [sources].
  Future<List<BookingsCompanion>> revoke(List<String> sources) async => [
    for (final b in await (store.db.select(
      store.db.bookings,
    )..where((b) => b.source.isIn(sources) & b.deleted.not())).get())
      BookingsCompanion(id: Value(b.id), deleted: const Value(true)),
  ];

  /// "+10 XP · +5 Münzen" for the bookings among [rows].
  String describe(Iterable<Insertable> rows) {
    var xp = 0.0;
    final other = <String, double>{};
    for (final r in rows) {
      if (r is! BookingsCompanion || r.deleted.value) continue;
      final account = tree.accounts[r.account.value];
      if (account?.kind == AccountKind.currency) {
        other[account!.name] = (other[account.name] ?? 0) + r.amount.value;
      } else {
        xp += r.amount.value;
      }
    }
    return [
      if (xp > 0) '+${formatNumber(xp)} XP',
      for (final MapEntry(:key, :value) in other.entries)
        '+${formatNumber(value)} $key',
    ].join(' · ');
  }

  /// Corrects a balance by hand. Only the difference is booked, so what other
  /// devices earn meanwhile still counts.
  Future<Change> correct(String account, double balance) {
    final old = balanceOf(account);
    return store.write([
      if (balance != old)
        _book(
          newId(),
          account,
          balance - old,
          at: now,
          note: 'Von Hand angepasst',
        ),
    ]);
  }

  double balanceOf(String account) => ref.read(pursesProvider)[account] ?? 0;

  /// Tells the others what the user has gained, spent and bought of what is
  /// shared. For something private they only see the amount.
  Future<void> publish() async {
    final db = store.db, roles = ref.read(rolesProvider);
    final rows = <(String, Json)>[];
    for (final space in tree.pays.keys) {
      final me = roles.me(space);
      if (me == null || !tree.profiles.any((p) => p.id == space)) continue;
      final accounts = jsonEncode([
        generalXp(space),
        for (final a in tree.purses)
          if (a.space == space) a.id,
      ]);
      // What was there before an account was shared goes as one sum.
      final found = await db
          .customSelect(
            '''
WITH mine AS (
  SELECT b.id, b.source, b.account, b.amount, b.at, b.note, b.deleted,
    CAST(s.value AS INTEGER) shared
  FROM bookings b LEFT JOIN settings s ON s.id = 'shared:' || b.account
  WHERE b.account IN (SELECT value FROM json_each(?1))
), wanted AS (
  SELECT id, account, amount, at, deleted, CASE
    WHEN EXISTS (SELECT 1 FROM tasks t WHERE t.id = source AND t.space = ?3)
      OR EXISTS (SELECT 1 FROM purchases p JOIN rewards r ON r.id = p.reward_id
        WHERE p.id = source AND r.space = ?3) THEN note ELSE '' END note
  FROM mine WHERE shared IS NULL OR at > shared
  UNION ALL
  SELECT 'start:' || account, account, SUM(amount), MAX(shared), 0, ''
  FROM mine WHERE at <= shared AND deleted = 0 GROUP BY account
)
SELECT ?2 || '/' || w.id id, w.account, w.amount, w.at, w.note, w.deleted
FROM wanted w LEFT JOIN shared_bookings o ON o.id = ?2 || '/' || w.id
WHERE CASE WHEN o.id IS NULL THEN w.deleted = 0
  ELSE o.deleted <> w.deleted OR o.amount <> w.amount OR o.note <> w.note
    OR o.account <> w.account END''',
            variables: [Variable(accounts), Variable(me), Variable(space)],
          )
          .get();
      rows.addAll([
        for (final r in found)
          ('shared_bookings', {...r.data, 'person_id': me}),
      ]);
      final bought = await db
          .customSelect(
            '''
SELECT ?1 || '/' || p.id id, p.reward_id, p.at, p.used_at, p.deleted
FROM purchases p JOIN rewards r ON r.id = p.reward_id AND r.space = ?2
LEFT JOIN shared_purchases o ON o.id = ?1 || '/' || p.id
WHERE p.id NOT LIKE '%@%' AND CASE WHEN o.id IS NULL THEN p.deleted = 0
  ELSE o.deleted <> p.deleted OR o.used_at IS NOT p.used_at END''',
            variables: [Variable(me), Variable(space)],
          )
          .get();
      rows.addAll([
        for (final r in bought)
          ('shared_purchases', {...r.data, 'person_id': me}),
      ]);
    }
    if (rows.isNotEmpty) await store.writeRows(auto: true, rows);
  }

  /// Accounts whose balance is too low for [o], even on credit.
  List<Account> missing(Offer o) {
    return [
      for (final MapEntry(:key, :value) in o.cost().entries)
        if (tree.accounts[key] case final a?
            // Fractions add up to a little less than they should.
            when balanceOf(key) + a.credit < value - 1e-6)
          a,
    ];
  }

  Future<Change> buy(Offer o) {
    final id = newId();
    return store.write([
      PurchasesCompanion(
        id: Value(id),
        rewardId: Value(o.reward.id),
        at: Value(now),
      ),
      for (final MapEntry(:key, :value) in o.cost().entries)
        _book(id, key, -value, at: now, note: o.reward.name),
    ]);
  }

  /// Starts the time of the reward, if it has one.
  Future<Change> use(Purchase p) async {
    final reward = await (store.db.select(
      store.db.rewards,
    )..where((r) => r.id.equals(p.rewardId))).getSingleOrNull();
    return store.write([
      PurchasesCompanion(id: Value(p.id), usedAt: Value(now)),
      if (reward?.seconds != null)
        ...await ref.read(trackingActions).timed(reward!),
    ]);
  }

  /// Gives back what was paid.
  Future<Change> refund(Purchase p) async => store.write([
    PurchasesCompanion(id: Value(p.id), deleted: const Value(true)),
    ...await revoke([p.id]),
  ]);
}
