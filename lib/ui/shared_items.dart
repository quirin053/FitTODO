import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/units.dart';
import '../data/db.dart';
import '../data/ledger.dart';
import '../data/providers.dart';
import '../data/sharing.dart';
import '../data/store.dart';
import 'common.dart';
import 'people.dart';

/// Marks what everybody in the profile has as well.
class SharedName extends ConsumerWidget {
  const SharedName(this.name, this.space, {super.key});

  final String name;
  final String? space;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(treeProvider.select((t) => t.pays.containsKey(space)))
      ? Text.rich(
          TextSpan(
            text: '$name ',
            children: const [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(
                  Icons.group_outlined,
                  size: 16,
                  semanticLabel: 'Für alle',
                ),
              ),
            ],
          ),
        )
      : Text(name);
}

/// Asks whether something new is for everybody. Null counts as no.
Future<bool?> askShared(BuildContext context) => showSheet<bool>(
  context,
  title: 'Für wen?',
  builder: (context) => Column(
    children: [
      ListTile(
        leading: const Icon(Icons.group_outlined),
        title: const Text('Für alle'),
        subtitle: const Text('Alle in diesem Profil sehen es, mit ihrem Stand'),
        onTap: () => Navigator.pop(context, true),
      ),
      ListTile(
        leading: const Icon(Icons.person_outline),
        title: const Text('Nur für mich'),
        subtitle: const Text('Bleibt privat, auch an gemeinsamen Tasks'),
        onTap: () => Navigator.pop(context, false),
      ),
    ],
  ),
);

/// Asks whether the user begins at zero. Null to do nothing.
Future<bool?> _askBalance(BuildContext context) => showSheet<bool>(
  context,
  title: 'Dein bisheriger Stand',
  builder: (context) => Column(
    children: [
      ListTile(
        leading: const Icon(Icons.savings_outlined),
        title: const Text('Mitnehmen'),
        subtitle: const Text('Die anderen sehen die Summe, nicht woher'),
        onTap: () => Navigator.pop(context, true),
      ),
      ListTile(
        leading: const Icon(Icons.restart_alt),
        title: const Text('Bei null beginnen'),
        subtitle: const Text('Wie alle anderen'),
        onTap: () => Navigator.pop(context, false),
      ),
    ],
  ),
);

/// Menu entry that gives something to everybody or takes it back. Null
/// outside of shared profiles.
SheetAction? shareItem(
  BuildContext context,
  WidgetRef ref, {
  Account? account,
  Reward? reward,
}) {
  final tree = ref.read(hereProvider), share = ref.read(sharing);
  final space = account?.space ?? reward?.space;
  void done(String text, Change change) {
    if (context.mounted) showUndo(context, text, change);
  }

  if (tree.pays.containsKey(space)) {
    return SheetAction(
      Icons.group_remove_outlined,
      'Nur für mich behalten',
      () async => done(
        'Nur noch für dich, bei den anderen gelöscht',
        await share.close(
          account == null ? 'rewards' : 'accounts',
          account?.id ?? reward!.id,
        ),
      ),
      hint: 'Die anderen verlieren es',
    );
  }
  final here = tree.sharedProfile;
  if (here == null) return null;
  return SheetAction(
    Icons.group_add_outlined,
    'Für alle freigeben …',
    () async {
      final keep = await _askBalance(context);
      if (keep == null) return;
      done(
        'Für alle freigegeben',
        await share.open(
          here,
          accounts: {?account?.id},
          rewards: {?reward?.id},
          keep: keep,
        ),
      );
    },
    hint: reward == null ? null : 'Mit den Währungen, die er kostet',
  );
}

/// Goes through everything private in a shared profile. Says so if there is
/// nothing, unless [quiet].
Future<void> offerItems(
  BuildContext context,
  WidgetRef ref,
  String space, {
  bool quiet = false,
}) async {
  final tree = ref.read(treeProvider).within(space);
  final accounts = [
    for (final a in tree.ownAccounts)
      if (!tree.pays.containsKey(a.space)) a,
  ];
  final rewards = [
    for (final r in ref.read(rewardsProvider))
      if (tree.shows(r.profiles) && !tree.pays.containsKey(r.space)) r,
  ];
  if (accounts.isEmpty && rewards.isEmpty) {
    if (!quiet) showMessage(context, 'Hier ist nichts Privates zum Freigeben');
    return;
  }
  final chosen = <String>{};
  var keep = true;
  final done = await showSheet<bool>(
    context,
    title: 'Was ist für alle?',
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        Widget tile(String id, String name) => CheckboxListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(name),
          value: chosen.contains(id),
          onChanged: (on) =>
              setState(() => on! ? chosen.add(id) : chosen.remove(id)),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ohne Haken bleibt es nur für dich. Rewards nehmen die '
              'Währungen mit, die sie kosten.',
            ),
            for (final (kind, title) in const [
              (AccountKind.currency, 'Währungen'),
              (AccountKind.skill, 'Skills'),
            ])
              if (accounts.any((a) => a.kind == kind)) ...[
                SectionTitle(title),
                for (final a in accounts)
                  if (a.kind == kind) tile(a.id, a.name),
              ],
            if (rewards.isNotEmpty) const SectionTitle('Rewards'),
            for (final r in rewards) tile(r.id, r.name),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: const Text('Mein Stand kommt mit'),
              subtitle: const Text('Sonst beginnst du dort bei null'),
              value: keep,
              onChanged: (on) => setState(() => keep = on),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Übernehmen'),
            ),
          ],
        );
      },
    ),
  );
  if (done != true || chosen.isEmpty) return;
  final change = await ref
      .read(sharing)
      .open(
        space,
        accounts: {
          for (final a in accounts)
            if (chosen.contains(a.id)) a.id,
        },
        rewards: {
          for (final r in rewards)
            if (chosen.contains(r.id)) r.id,
        },
        keep: keep,
      );
  if (context.mounted) showUndo(context, 'Für alle freigegeben', change);
}

/// What each person has on a shared account, and what the others booked last.
class Shares extends ConsumerWidget {
  const Shares(this.account, {super.key});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider), a = tree.accounts[account.id];
    if (a == null || !tree.pays.containsKey(a.space)) return const SizedBox();
    final others = ref.watch(othersProvider).value?[a.id] ?? const {};
    final own = ref.watch(balancesProvider).value?[a.id] ?? 0;
    final lines = ref.watch(othersJournalProvider(a.id)).value ?? const [];
    final skill = a.kind == AccountKind.skill;
    final format = DateFormat('E, d.M.yyyy HH:mm', 'de');
    String text(double amount) => skill
        ? 'Level ${ref.watch(levelProvider(amount)).level} · '
              '${formatNumber(amount)} XP'
        : formatNumber(amount);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Card(
        child: Column(
          children: [
            for (final p in tree.people.values)
              if (p.space == a.space)
                ListTile(
                  dense: true,
                  leading: PersonBadge(p),
                  title: Text(p.name),
                  trailing: Text(
                    text(tree.roles.isMe(p.id) ? own : others[p.id] ?? 0),
                  ),
                ),
            if (a.pooled)
              ListTile(
                dense: true,
                leading: const Icon(Icons.savings_outlined),
                title: const Text('Zusammen'),
                trailing: Text(text(ref.watch(pursesProvider)[a.id] ?? 0)),
              ),
            if (lines.isNotEmpty)
              ExpansionTile(
                leading: const Icon(Icons.receipt_long),
                title: const Text('Buchungen der anderen'),
                shape: const Border(),
                children: [
                  for (final l in lines)
                    ListTile(
                      dense: true,
                      title: Text(
                        [
                          tree.people[l.person]?.name ?? '?',
                          if (l.note.isNotEmpty) l.note,
                        ].join(': '),
                      ),
                      subtitle: Text(
                        format.format(
                          DateTime.fromMillisecondsSinceEpoch(l.at),
                        ),
                      ),
                      trailing: Text(
                        '${l.amount > 0 ? '+' : ''}${formatNumber(l.amount)}',
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
