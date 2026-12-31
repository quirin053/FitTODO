import 'dart:math' show max;

import 'package:drift/drift.dart' show Insertable, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/rewards.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/ledger.dart';
import '../data/levels.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../platform/notifications.dart';
import '../platform/publisher.dart';
import 'common.dart';
import 'fields.dart';
import 'folders.dart';
import 'icons.dart';
import 'level_gains.dart';
import 'profiles.dart';
import 'shared_items.dart';
import 'sorting.dart';

enum RewardSection {
  inventory('Inventar'),
  shop('Shop'),
  levels('Level Up'),
  skills('Skills'),
  currencies('Währungen');

  const RewardSection(this.label);
  final String label;
}

/// Sections in the order chosen by the user.
final rewardSectionsProvider = Provider((ref) {
  final saved = (ref.watch(settingsProvider).value?['rewardSections'] ?? '')
      .split(',');
  final byName = RewardSection.values.asNameMap();
  return {
    for (final name in saved) ?byName[name],
    ...RewardSection.values,
  }.toList();
});

/// Shop, inventory, skills and currencies.
class RewardsPage extends ConsumerStatefulWidget {
  const RewardsPage({super.key});

  @override
  ConsumerState<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends ConsumerState<RewardsPage> {
  /// Everything has handles and does nothing else.
  bool _sorting = false;

  @override
  Widget build(BuildContext context) {
    final offers = ref.watch(offersProvider);
    final compact = ref.watch(compactProvider(AppArea.rewards));
    final radius = compact ? 14.0 : 20.0;
    final inventory = ref.watch(inventoryProvider);
    final levelGains = ref.watch(levelGainsHereProvider);
    final accounts = ref.watch(hereProvider).ownAccounts;
    final ledger = ref.watch(ledgerProvider);

    Future<void> buy(Offer o) async {
      final missing = ledger.missing(o);
      if (o.left == 0 || missing.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                o.left == 0
                    ? 'Ausverkauft'
                    : 'Nicht genug ${missing.map((a) => a.name).join(' und ')}',
              ),
            ),
          );
        return;
      }
      final owed = [
        for (final MapEntry(:key, :value) in o.cost().entries)
          if (ledger.balanceOf(key) - value case final left when left < 0)
            '${formatNumber(left)} ${ref.read(treeProvider).accounts[key]?.name}',
      ];
      final change = await ledger.buy(o);
      if (context.mounted) {
        showUndo(
          context,
          [
            '„${o.reward.name}“ liegt im Inventar',
            if (owed.isNotEmpty) 'auf Kredit: ${owed.join(', ')}',
          ].join(' · '),
          change,
        );
      }
    }

    Future<void> use(Reward r, Purchase p) async {
      final change = await ledger.use(p);
      if (context.mounted) {
        showUndo(
          context,
          r.seconds == null
              ? '„${r.name}“ eingelöst'
              : '„${r.name}“ läuft ${durationLabel(r.seconds!)}',
          change,
        );
      }
      if (r.seconds != null &&
          (await ref.read(notificationsProvider)?.askPermission() ?? false)) {
        await ref.read(publisher).run();
      }
    }

    final shop = Foldered<Offer>(
      FolderKind.rewards,
      offers,
      id: (o) => o.reward.id,
      name: (o) => o.reward.name,
      folder: (o) => o.reward.folderId,
      move: (id, f) => RewardsCompanion(id: Value(id), folderId: f),
      sort: (o) => o.reward.sort,
      place: (id, f, sort) =>
          RewardsCompanion(id: Value(id), folderId: f, sort: sort),
    );
    Widget offer(Offer o) => _Swipe(
      compact: compact,
      key: ValueKey('offer-${o.reward.id}'),
      right: Icons.shopping_cart_outlined,
      left: Icons.delete_outline,
      onRight: () => buy(o),
      onLeft: () => _delete(
        context,
        ref,
        RewardsCompanion(id: Value(o.reward.id), deleted: const Value(true)),
      ),
      child: HoldAction(
        () => showSheet<void>(
          context,
          title: o.reward.name,
          builder: (_) => Column(
            children: [
              SheetAction(
                Icons.edit_outlined,
                'Bearbeiten',
                () => editReward(context, ref, o),
              ),
              shop.action(context, ref, o),
              ?shareItem(context, ref, reward: o.reward),
              ...shareWithProfiles(
                context,
                ref,
                o.reward.profiles,
                (p) => RewardsCompanion(id: Value(o.reward.id), profiles: p),
              ),
            ],
          ),
        ),
        (menu) => AreaTile(
          compact: compact,
          leading: IconBadge(
            o.reward.icon,
            o.reward.color,
            radius: radius,
            onPick: (icon, color) => ref.read(storeProvider).write([
              RewardsCompanion(
                id: Value(o.reward.id),
                icon: Value(icon),
                color: Value(color),
              ),
            ]),
          ),
          title: SharedName(o.reward.name, o.reward.space),
          subtitle: switch ([
            if (o.reward.seconds case final s?) durationLabel(s),
            if (o.left case final left?) 'Noch $left',
          ].join(' · ')) {
            '' => null,
            final text => Text(text),
          },
          trailing: FilledButton.tonal(
            onPressed: () => buy(o),
            child: PriceLabel(o.cost()),
          ),
          onTap: () => editReward(context, ref, o),
          onLongPress: menu,
        ),
      ),
    );
    final skills = Foldered<Account>(
      FolderKind.skills,
      [
        for (final a in accounts)
          if (a.kind == AccountKind.skill) a,
      ],
      id: (a) => a.id,
      name: (a) => a.name,
      folder: (a) => a.folderId,
      move: (id, f) => AccountsCompanion(id: Value(id), folderId: f),
      sort: (a) => a.sort,
      place: (id, f, sort) =>
          AccountsCompanion(id: Value(id), folderId: f, sort: sort),
    );
    Widget account(Account a) => _Swipe(
      compact: compact,
      key: ValueKey(a.id),
      left: Icons.delete_outline,
      onLeft: () => _delete(
        context,
        ref,
        AccountsCompanion(id: Value(a.id), deleted: const Value(true)),
      ),
      child: _AccountTile(
        a,
        folder: a.kind == AccountKind.skill
            ? skills.action(context, ref, a)
            : null,
      ),
    );

    Widget levelGain(LevelGain g) => _Swipe(
      compact: compact,
      key: ValueKey(g.id),
      left: Icons.delete_outline,
      onLeft: () => _delete(
        context,
        ref,
        LevelGainsCompanion(id: Value(g.id), deleted: const Value(true)),
      ),
      child: LevelGainTile(g, compact: compact),
    );

    Widget item((Reward, List<Purchase>) stored) {
      final (r, items) = stored;
      final bought = items.where((p) => !p.isGift).lastOrNull;
      return _Swipe(
        compact: compact,
        key: ValueKey('item-${r.id}'),
        right: Icons.redeem,
        onRight: () => use(r, items.first),
        child: HoldAction(
          bought == null
              ? null
              : () => showSheet<void>(
                  context,
                  title: r.name,
                  builder: (_) => SheetAction(
                    Icons.undo,
                    'Letzten Kauf zurückgeben',
                    () async {
                      final change = await ledger.refund(bought);
                      if (context.mounted) {
                        showUndo(context, 'Kauf zurückgegeben', change);
                      }
                    },
                  ),
                ),
          (menu) => AreaTile(
            compact: compact,
            leading: IconBadge(r.icon, r.color, radius: radius),
            title: Text(r.name),
            subtitle: items.length > 1 ? Text('${items.length} Stück') : null,
            trailing: FilledButton.tonal(
              onPressed: () => use(r, items.first),
              child: const Text('Einlösen'),
            ),
            onLongPress: menu,
          ),
        ),
      );
    }

    final currencies = [
      for (final a in accounts)
        if (a.kind == AccountKind.currency) a,
    ];
    final sections = ref.watch(rewardSectionsProvider);

    /// A list without folders.
    Widget plain<T>(
      List<T> items,
      Widget Function(T) tile, {
      required String Function(T) id,
      required double Function(T) sort,
      required Insertable Function(String id, double sort) place,
    }) {
      if (!_sorting) return SliverList.list(children: items.map(tile).toList());
      return SortableSliver(items, tile, id: id, sort: sort, place: place);
    }

    Widget foldered<T>(Foldered<T> f, Widget Function(T) tile) => _sorting
        ? f.sortable(context, ref, tile, compact: compact)
        : SliverList.list(
            children: f.build(context, ref, tile, compact: compact),
          );

    List<Widget> section(RewardSection s) {
      Widget title([Widget? trailing]) =>
          SliverToBoxAdapter(child: SectionTitle(s.label, trailing: trailing));
      return switch (s) {
        RewardSection.inventory => [
          if (inventory.isNotEmpty) title(),
          plain(
            inventory,
            item,
            id: (i) => i.$1.id,
            sort: (i) => i.$1.sort,
            place: (id, sort) =>
                RewardsCompanion(id: Value(id), sort: Value(sort)),
          ),
        ],
        RewardSection.shop => [
          title(offers.isEmpty ? null : shop.newButton(context, ref)),
          if (offers.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyHint(
                Icons.card_giftcard,
                'Lege erst eine Währung und dann einen Reward an, zum '
                'Beispiel einen Kinoabend.',
              ),
            ),
          foldered(shop, offer),
        ],
        RewardSection.levels => [
          if (levelGains.isNotEmpty) title(),
          plain(
            levelGains,
            levelGain,
            id: (g) => g.id,
            sort: (g) => g.sort,
            place: (id, sort) =>
                LevelGainsCompanion(id: Value(id), sort: Value(sort)),
          ),
        ],
        RewardSection.skills => [
          if (skills.items.isNotEmpty) title(skills.newButton(context, ref)),
          foldered(skills, account),
        ],
        RewardSection.currencies => [
          if (currencies.isNotEmpty) title(),
          plain(
            currencies,
            account,
            id: (a) => a.id,
            sort: (a) => a.sort,
            place: (id, sort) =>
                AccountsCompanion(id: Value(id), sort: Value(sort)),
          ),
        ],
      };
    }

    final slivers = [
      SliverToBoxAdapter(child: CharacterCard(compact: compact)),
      if (_sorting) ...[
        const SliverToBoxAdapter(child: SectionTitle('Bereiche')),
        HandleSliver(
          [
            for (final s in sections)
              Padding(
                key: ValueKey(s),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(s.label),
              ),
          ],
          onMove: (from, to) {
            final order = [...sections]
              ..removeAt(from)
              ..insert(to, sections[from]);
            ref.read(storeProvider).write([
              SettingsCompanion(
                id: const Value('rewardSections'),
                value: Value([for (final s in order) s.name].join(',')),
              ),
            ]);
          },
        ),
      ],
      for (final s in sections) ...section(s),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: profileButton(context, ref),
        title: const Text('Belohnungen'),
        actions: [
          const CompactButton(AppArea.rewards),
          if (_sorting ||
              offers.isNotEmpty ||
              inventory.isNotEmpty ||
              accounts.isNotEmpty)
            SortButton(_sorting, (on) => setState(() => _sorting = on)),
        ],
      ),
      // Would cover handles.
      floatingActionButton: _sorting
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: 'Neu',
              onPressed: () => showSheet<void>(
                context,
                title: 'Neu',
                builder: (_) => Column(
                  children: [
                    SheetAction(
                      Icons.card_giftcard,
                      'Reward',
                      () => editReward(context, ref),
                      hint: 'Etwas, das du dir kaufen kannst',
                    ),
                    SheetAction(
                      Icons.psychology_outlined,
                      'Skill',
                      () => addAccount(context, ref, AccountKind.skill),
                      hint: 'Sammelt Erfahrung und steigt im Level',
                    ),
                    SheetAction(
                      Icons.monetization_on_outlined,
                      'Währung',
                      () => addAccount(context, ref, AccountKind.currency),
                      hint: 'Damit bezahlst du Rewards',
                    ),
                    SheetAction(
                      Icons.military_tech_outlined,
                      'Level-Up-Belohnung',
                      () => editLevelGain(context, ref),
                      hint: 'Währung oder Reward für jedes neue Level',
                    ),
                  ],
                ),
              ),
              child: const Icon(Icons.add),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                sliver: SliverMainAxisGroup(slivers: slivers),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, dynamic row) async {
    final tree = ref.read(treeProvider);
    final space = switch (row) {
      AccountsCompanion() => tree.accounts[row.id.value]?.space,
      RewardsCompanion() =>
        ref
            .read(rewardsProvider)
            .where((r) => r.id == row.id.value)
            .firstOrNull
            ?.space,
      _ => null,
    };
    final change = await ref.read(storeProvider).write([row]);
    if (!context.mounted) return;
    showUndo(
      context,
      tree.pays.containsKey(space) ? 'Für alle gelöscht' : 'Gelöscht',
      change,
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile(this.account, {this.folder});

  final Account account;

  /// Menu entry that moves it into a folder.
  final Widget? folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = account, skill = a.kind == AccountKind.skill;
    final compact = ref.watch(compactProvider(AppArea.rewards));
    final balance = ref.watch(pursesProvider)[a.id] ?? 0;
    final level = ref.watch(skillLevelProvider(a.id));
    Future<void> save(AccountsCompanion c) =>
        ref.read(storeProvider).write([c.copyWith(id: Value(a.id))]);
    return HoldAction(
      () => showSheet<void>(
        context,
        title: a.name,
        builder: (_) => Column(
          children: [
            SheetAction(Icons.edit_outlined, 'Umbenennen …', () async {
              final name = await askText(context, 'Name', initial: a.name);
              if (name != null && name.trim().isNotEmpty) {
                await save(AccountsCompanion(name: Value(name.trim())));
              }
            }),
            if (skill)
              SheetAction(
                Icons.military_tech_outlined,
                'Level-Up-Belohnung …',
                () => editLevelGain(context, ref, skill: a.id),
              ),
            if (!skill)
              SheetAction(Icons.credit_score_outlined, 'Kredit …', () async {
                final text = await askText(
                  context,
                  'Kredit für „${a.name}“',
                  initial: formatNumber(a.credit),
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  hint:
                      'So weit darf der Stand beim Kaufen unter null fallen. '
                      'Mit 0 gibt es keinen Kredit.',
                );
                final credit = parseNumber(text ?? '');
                if (credit == null || credit < 0) return;
                await save(AccountsCompanion(credit: Value(credit)));
              }, hint: 'Auf Pump kaufen, neue Erträge zahlen ihn ab'),
            ?shareItem(context, ref, account: a),
            if (ref.read(treeProvider).pays.containsKey(a.space))
              SheetAction(
                a.pooled ? Icons.person_outline : Icons.savings_outlined,
                a.pooled
                    ? 'Jede Person für sich'
                    : skill
                    ? 'Gemeinsames Level'
                    : 'Gemeinsame Kasse',
                () => save(AccountsCompanion(pooled: Value(!a.pooled))),
                hint: a.pooled
                    ? 'Es geht nichts verloren, nur die Rechnung ändert sich'
                    : 'Alle zahlen ein${skill ? '' : ', alle kaufen daraus'}',
              ),
            ...shareWithProfiles(
              context,
              ref,
              a.profiles,
              (p) => AccountsCompanion(id: Value(a.id), profiles: p),
            ),
            ?folder,
          ],
        ),
      ),
      (menu) => AreaTile(
        compact: compact,
        leading: IconBadge(
          a.icon,
          a.color,
          radius: compact ? 14 : 20,
          onPick: (icon, color) =>
              save(AccountsCompanion(icon: Value(icon), color: Value(color))),
        ),
        title: SharedName(
          skill ? '${a.name} · Level ${level.level}' : a.name,
          a.space,
        ),
        subtitle: skill
            ? LevelBar(level, color: Color(a.color), compact: compact)
            : a.credit > 0 || balance < 0
            ? Text(
                balance < 0
                    ? '${formatNumber(-balance)} Schulden, noch '
                          '${formatNumber(max(0, a.credit + balance))} Kredit'
                    : 'Kredit bis ${formatNumber(a.credit)}',
              )
            : null,
        trailing: skill
            ? null
            : Text(
                formatNumber(balance),
                style: Theme.of(context).textTheme.titleMedium,
              ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => _BookingsPage(a)),
        ),
        onLongPress: menu,
      ),
    );
  }
}

Future<void> addAccount(
  BuildContext context,
  WidgetRef ref,
  AccountKind kind,
) async {
  final skill = kind == AccountKind.skill;
  final name = await askText(context, skill ? 'Neuer Skill' : 'Neue Währung');
  if (name == null || name.trim().isEmpty || !context.mounted) return;
  final space = ref.read(hereProvider).sharedProfile;
  final shared = space != null && (await askShared(context) ?? false);
  await ref.read(storeProvider).write([
    AccountsCompanion(
      id: Value(newId()),
      space: Value(shared ? space : null),
      kind: Value(kind),
      name: Value(name.trim()),
      profiles: Value(ref.read(profileProvider)),
      icon: Value(skill ? 'idea' : 'coin'),
      color: Value(skill ? 0xFF4F46E5 : 0xFFCA8A04),
      sort: Value(DateTime.now().millisecondsSinceEpoch.toDouble()),
    ),
  ]);
}

/// Card that reacts to swipes without disappearing by itself.
class _Swipe extends StatelessWidget {
  const _Swipe({
    super.key,
    required this.compact,
    this.right,
    this.left,
    this.onRight,
    this.onLeft,
    required this.child,
  });

  final bool compact;
  final IconData? right, left;
  final VoidCallback? onRight, onLeft;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget hint(IconData? icon, Alignment alignment) => Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Icon(icon),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 3 : 6),
      child: Dismissible(
        key: ValueKey(key),
        direction: right == null
            ? DismissDirection.endToStart
            : left == null
            ? DismissDirection.startToEnd
            : DismissDirection.horizontal,
        background: hint(
          right ?? left,
          right == null ? Alignment.centerRight : Alignment.centerLeft,
        ),
        secondaryBackground: right == null || left == null
            ? null
            : hint(left, Alignment.centerRight),
        confirmDismiss: (d) async {
          (d == DismissDirection.startToEnd ? onRight : onLeft)?.call();
          return false;
        },
        child: Card(child: child),
      ),
    );
  }
}

class LevelBar extends StatelessWidget {
  const LevelBar(this.level, {super.key, this.color, this.compact = false});

  final Level level;
  final Color? color;

  /// Puts the numbers beside the bar.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bar = LinearProgressIndicator(
      value: (level.xp / level.needed).clamp(0, 1),
      minHeight: compact ? 6 : 8,
      borderRadius: BorderRadius.circular(4),
      color: color,
    );
    final numbers = Text(
      '${level.xp.floor()} / ${level.needed.ceil()} XP',
      style: Theme.of(context).textTheme.bodySmall,
    );
    return compact
        ? Row(
            spacing: 8,
            children: [
              Expanded(child: bar),
              numbers,
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [bar, numbers],
          );
  }
}

/// Amounts with the symbols of their currencies.
class PriceLabel extends ConsumerWidget {
  const PriceLabel(this.amounts, {super.key});

  final Map<String, double> amounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(treeProvider).accounts;
    if (amounts.isEmpty) return const Text('Gratis');
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        for (final MapEntry(:key, :value) in amounts.entries)
          if (accounts[key] case final a?)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Icon(
                  appIcons[a.icon] ?? Icons.star,
                  size: 18,
                  color: Color(a.color),
                  semanticLabel: a.name,
                ),
                Text(formatNumber(value)),
              ],
            ),
      ],
    );
  }
}

/// Level, experience and the balances of the first three currencies in one
/// line.
class CharacterCard extends ConsumerWidget {
  const CharacterCard({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(totalLevelProvider);
    final balances = ref.watch(pursesProvider);
    final scheme = Theme.of(context).colorScheme;
    final currencies = [
      for (final a in ref.watch(hereProvider).ownAccounts)
        if (a.kind == AccountKind.currency) a.id,
    ];
    return Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          compact ? 4 : 10,
          14,
          compact ? 4 : 10,
        ),
        child: Row(
          spacing: 12,
          children: [
            CircleAvatar(
              radius: compact ? 14 : 20,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: Semantics(
                label: 'Level ${level.level}',
                excludeSemantics: true,
                child: Text('${level.level}'),
              ),
            ),
            Expanded(child: LevelBar(level, compact: compact)),
            if (currencies.isNotEmpty)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .45,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: PriceLabel({
                    for (final id in currencies.take(3)) id: balances[id] ?? 0,
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Corrects experience by hand, see [Ledger.correct].
class CorrectXpPage extends ConsumerWidget {
  const CorrectXpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(hereProvider);
    final balances = ref.watch(pursesProvider);
    final skills = [
      for (final a in tree.ownAccounts)
        if (a.kind == AccountKind.skill) a,
    ];

    Future<void> change(String account, String name) async {
      final balance = balances[account] ?? 0, old = formatNumber(balance);
      final input = await askText(
        context,
        'XP für „$name“',
        initial: old,
        hint: 'Neuer Stand, oder Änderung wie +50 und -20',
      );
      // What is shown is rounded and must not become the balance by itself.
      if (input == null || input == old) return;
      final next = correctedBalance(input, balance);
      if (next == null) return;
      final change = await ref.read(ledgerProvider).correct(account, next);
      if (context.mounted) {
        showUndo(context, '$name: ${formatNumber(next)} XP', change);
      }
    }

    Widget tile(String account, String name, {Widget? icon, String? hint}) =>
        ListTile(
          leading: icon,
          title: Text(name),
          subtitle: Text(
            [
              'Level ${ref.watch(skillLevelProvider(account)).level}',
              ?hint,
            ].join(' · '),
          ),
          trailing: Text(
            '${formatNumber(balances[account] ?? 0)} XP',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          onTap: () => change(account, name),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('XP anpassen')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
            children: [
              const CharacterCard(),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    tile(
                      generalXp(tree.profile!),
                      'Allgemein',
                      icon: const IconBadge('star', 0xFFD97706),
                      hint: 'ohne Skill',
                    ),
                    for (final a in skills)
                      tile(a.id, a.name, icon: IconBadge(a.icon, a.color)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the balance of an account comes from.
class _BookingsPage extends ConsumerWidget {
  const _BookingsPage(this.account);

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(journalProvider(account.id)).value ?? const [];
    final shares = Shares(account);
    final format = DateFormat('E, d.M.yyyy HH:mm', 'de');
    return Scaffold(
      appBar: AppBar(title: Text(account.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: bookings.isEmpty
              ? ListView(
                  children: [
                    shares,
                    const EmptyHint(
                      Icons.receipt_long,
                      'Noch keine Buchungen.',
                    ),
                  ],
                )
              : ListView(
                  children: [
                    shares,
                    for (final b in bookings)
                      ListTile(
                        title: Text(
                          b.collected ? 'Gesammelt, zuletzt ${b.note}' : b.note,
                        ),
                        subtitle: Text(
                          format.format(
                            DateTime.fromMillisecondsSinceEpoch(b.at),
                          ),
                        ),
                        trailing: Text(
                          '${b.amount > 0 ? '+' : ''}${formatNumber(b.amount)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

Future<void> editReward(BuildContext context, WidgetRef ref, [Offer? old]) =>
    showSheet<void>(
      context,
      title: old == null ? 'Neuer Reward' : 'Reward ändern',
      builder: (_) => _RewardForm(old),
    );

class _RewardForm extends ConsumerStatefulWidget {
  const _RewardForm(this.old);

  final Offer? old;

  @override
  ConsumerState<_RewardForm> createState() => _RewardFormState();
}

/// What is entered for one currency.
class _PriceLine {
  _PriceLine(
    this.currency,
    this.amount,
    this.factor,
    this.surcharge,
    this.cool,
  );

  String currency;
  final TextEditingController amount, factor, surcharge, cool;

  Pricing? get pricing => switch (parseNumber(amount.text)) {
    final base? when base > 0 => (
      base: base,
      factor: parseNumber(factor.text) ?? 1,
      surcharge: parseNumber(surcharge.text) ?? 0,
      coolDays: parseNumber(cool.text),
    ),
    _ => null,
  };
}

class _RewardFormState extends ConsumerState<_RewardForm> {
  late final Reward? _old = widget.old?.reward;
  late final _here = ref.read(hereProvider);

  /// Asked for new ones in a shared profile.
  late bool _shared = _here.pays.containsKey(_old?.space ?? _space);
  late final String? _space = _here.sharedProfile;

  /// Others cannot pay with what only the user has.
  List<Account> get _currencies => [
    for (final a in _here.purses)
      if (a.kind == AccountKind.currency)
        if ((_here.shows(a.profiles) &&
                (!_shared || a.space == (_old?.space ?? _space))) ||
            (widget.old?.prices.containsKey(a.id) ?? false))
          a,
  ];
  static String _text(num? v) => v == null ? '' : formatNumber(v.toDouble());
  TextEditingController _field(String text) =>
      TextEditingController(text: text)..addListener(() => setState(() {}));
  _PriceLine _line(String currency, [Pricing? p]) => _PriceLine(
    currency,
    _field(_text(p?.base)),
    _field(_text(p?.factor ?? 1.1)),
    _field(_text(p?.surcharge ?? 0)),
    _field(_text(p?.coolDays)),
  );

  late final _name = _field(_old?.name ?? '');
  late final _stock = _field(_text(_old?.stock));

  /// Minutes.
  late final _time = _field(switch (_old?.seconds) {
    final seconds? => _text(seconds / 60),
    null => '',
  });
  late String? _activity = _old?.activityId;

  /// One per currency, with at least one to fill in.
  late final _lines = [
    for (final c in _currencies)
      if (widget.old?.prices[c.id] case final p?) _line(c.id, p),
  ];

  @override
  void initState() {
    super.initState();
    if (_lines.isEmpty && _currencies.isNotEmpty) {
      _lines.add(_line(_currencies.first.id));
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final id = _old?.id ?? newId();
    final prices = {for (final l in _lines) l.currency: ?l.pricing};
    Navigator.pop(context);
    await ref.read(storeProvider).write([
      RewardsCompanion(
        id: Value(id),
        name: Value(name),
        sort: Value(
          _old?.sort ?? DateTime.now().millisecondsSinceEpoch.toDouble(),
        ),
        stock: Value(parseNumber(_stock.text)?.round()),
        seconds: Value(_seconds),
        activityId: Value(_seconds == null ? null : _activity),
        profiles: Value(_old?.profiles ?? _here.profile!),
        space: _old == null && _shared ? Value(_space) : const Value.absent(),
      ),
      for (final c in _currencies)
        if (prices[c.id] case final p?)
          PricesCompanion(
            id: Value('$id:${c.id}'),
            rewardId: Value(id),
            account: Value(c.id),
            amount: Value(p.base),
            factor: Value(p.factor),
            surcharge: Value(p.surcharge),
            coolDays: Value(p.coolDays),
          )
        else if (widget.old?.prices.containsKey(c.id) ?? false)
          PricesCompanion(id: Value('$id:${c.id}'), amount: const Value(0)),
    ]);
  }

  bool _isTimed(Activity a) =>
      ref.read(measuresProvider)[a.id]?.any((m) => m.isTime) ?? false;

  int? get _seconds => switch (parseNumber(_time.text)) {
    final minutes? when minutes > 0 => (minutes * 60).round(),
    _ => null,
  };

  /// The next prices, as the shop would show them.
  String _preview(Pricing p) {
    final sold = widget.old?.sold ?? const <int>[];
    final now = DateTime.now().millisecondsSinceEpoch;
    return [for (var n = 0; n < 5; n++) formatNumber(p.at(sold, now, more: n))]
        .join(', ');
  }

  Widget _number(
    TextEditingController c,
    String label, {
    String? helper,
    String? hint,
    String? suffix,
    bool narrow = false,
  }) => TextField(
    controller: c,
    inputFormatters: numberInput,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      hintText: hint,
      suffixText: suffix,
      floatingLabelBehavior: hint == null ? null : FloatingLabelBehavior.always,
      contentPadding: narrow
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 14)
          : null,
    ),
  );

  Widget _currency(_PriceLine l, Set<String> used) =>
      DropdownButtonFormField<String>(
        initialValue: l.currency,
        isExpanded: true,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: const InputDecoration(labelText: 'Währung'),
        items: [
          for (final c in _currencies)
            if (c.id == l.currency || !used.contains(c.id))
              DropdownMenuItem(
                value: c.id,
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(
                      appIcons[c.icon] ?? Icons.star,
                      size: 18,
                      color: Color(c.color),
                    ),
                    Expanded(
                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
        ],
        onChanged: (id) => setState(() => l.currency = id!),
      );

  @override
  Widget build(BuildContext context) {
    final used = {for (final l in _lines) l.currency};
    final free = _currencies.where((c) => !used.contains(c.id)).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        TextField(
          controller: _name,
          autofocus: _old == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        if (_old == null && _space != null)
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                icon: Icon(Icons.group_outlined),
                label: Text('Für alle'),
              ),
              ButtonSegment(
                value: false,
                icon: Icon(Icons.person_outline),
                label: Text('Nur für mich'),
              ),
            ],
            selected: {_shared},
            onSelectionChanged: (s) => setState(() {
              _shared = s.single;
              final known = {for (final c in _currencies) c.id};
              _lines.removeWhere((l) => !known.contains(l.currency));
              if (_lines.isEmpty && known.isNotEmpty) {
                _lines.add(_line(known.first));
              }
            }),
          ),
        if (_currencies.isEmpty)
          const Text('Ohne Währung ist der Reward gratis.'),
        for (final l in _lines)
          Card(
            key: ObjectKey(l),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(child: _number(l.amount, 'Grundpreis')),
                      Expanded(child: _currency(l, used)),
                    ],
                  ),
                  Row(
                    spacing: 10,
                    children: [
                      for (final (c, label, hint, suffix) in [
                        (l.factor, 'Faktor', '1', null),
                        (l.surcharge, 'Aufschlag', '0', null),
                        (l.cool, 'Abkühlung', 'nie', 'Tage'),
                      ])
                        Expanded(
                          child: _number(
                            c,
                            label,
                            hint: hint,
                            suffix: c.text.isEmpty ? null : suffix,
                            narrow: true,
                          ),
                        ),
                    ],
                  ),
                  if (l.pricing case final p?)
                    Text('Nächste Preise: ${_preview(p)}'),
                ],
              ),
            ),
          ),
        if (free != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _lines.add(_line(free.id))),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Weitere Währung'),
            ),
          ),
        _number(_stock, 'Stückzahl', helper: 'Leer: unbegrenzt'),
        _number(
          _time,
          'Laufzeit',
          helper: 'Startet beim Einlösen einen Timer. Leer: ohne',
          suffix: 'min',
        ),
        if (_seconds != null)
          DropdownButtonFormField<String?>(
            initialValue: _activity,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Zeit zählt für',
              helperText: 'Die Activity bekommt am Ende einen Eintrag',
            ),
            items: [
              const DropdownMenuItem(child: Text('Keine Activity')),
              for (final a
                  in ref.read(activitiesProvider).value ?? <Activity>[])
                if (a.id == _activity ||
                    !a.archived && _here.shows(a.profiles) && _isTimed(a))
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (id) => setState(() => _activity = id),
          ),
        FilledButton(onPressed: _save, child: const Text('Speichern')),
      ],
    );
  }
}
