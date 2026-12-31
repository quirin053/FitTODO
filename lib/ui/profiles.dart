import 'package:drift/drift.dart' show Insertable, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/ledger.dart';
import '../data/providers.dart';
import '../data/sharing.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import 'common.dart';
import 'fields.dart';
import 'icons.dart';
import 'selection.dart';
import 'sharing.dart';

/// Shows the present profile and switches it: a tap offers all of them, a long
/// press takes the next one. Null as long as there is only one.
Widget? profileButton(BuildContext context, WidgetRef ref) {
  final all = ref.watch(treeProvider).profiles;
  if (all.length < 2) return null;
  final id = ref.watch(profileProvider);
  final i = all.indexWhere((p) => p.id == id), present = all[i];
  void next() => showProfile(ref, all[(i + 1) % all.length].id);
  return Center(
    child: Semantics(
      label: 'Profil ${present.name}',
      button: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => showSheet<void>(
          context,
          title: 'Profil',
          builder: (sheet) => Column(
            children: [
              for (final p in all)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: IconBadge(p.icon, p.color),
                  title: Text(p.name),
                  selected: p.id == id,
                  trailing: p.id == id ? const Icon(Icons.check) : null,
                  onTap: () {
                    Navigator.pop(sheet);
                    showProfile(ref, p.id);
                  },
                ),
              SheetAction(
                Icons.tune,
                'Profile verwalten',
                () => openProfiles(context),
              ),
            ],
          ),
        ),
        onLongPress: next,
        onSecondaryTap: next,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: IconBadge(present.icon, present.color),
        ),
      ),
    ),
  );
}

Future<void> showProfile(WidgetRef ref, String id) {
  ref.read(selectionProvider.notifier).clear();
  return ref.read(storeProvider).setLocal('profile', id);
}

void openProfiles(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const ProfilesPage()),
);

/// Menu entry that moves something to another profile, if there is any.
List<Widget> moveToProfile(
  BuildContext context,
  WidgetRef ref,
  String present,
  Future<void> Function(String id) move,
) {
  final all = ref.read(treeProvider).profiles;
  return [
    if (all.length > 1)
      SheetAction(
        Icons.switch_account_outlined,
        'In anderes Profil …',
        () => showSheet<void>(
          context,
          title: 'In welches Profil?',
          builder: (_) => Column(
            children: [
              for (final p in all)
                if (p.id != present)
                  SheetAction(
                    appIcons[p.icon] ?? Icons.circle_outlined,
                    p.name,
                    () => move(p.id),
                  ),
            ],
          ),
        ),
      ),
  ];
}

/// Menu entry that shares something with other profiles, if there are any.
List<Widget> shareWithProfiles(
  BuildContext context,
  WidgetRef ref,
  String profiles,
  Insertable Function(Value<String> profiles) row,
) {
  final tree = ref.read(treeProvider), sharing = tree.sharing(profiles);
  return [
    if (tree.profiles.length > 1)
      SheetAction(
        Icons.switch_account_outlined,
        'Profile …',
        () => showSheet<void>(
          context,
          title: 'In welchen Profilen?',
          builder: (_) => StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                for (final p in tree.profiles)
                  CheckboxListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    secondary: IconBadge(p.icon, p.color),
                    title: Text(p.name),
                    value: sharing.contains(p.id),
                    // One has to stay.
                    onChanged: sharing.length == 1 && sharing.contains(p.id)
                        ? null
                        : (on) {
                            setState(
                              () => on!
                                  ? sharing.add(p.id)
                                  : sharing.remove(p.id),
                            );
                            ref.read(storeProvider).write([
                              row(Value(sharing.join(' '))),
                            ]);
                          },
                  ),
              ],
            ),
          ),
        ),
      ),
  ];
}

class ProfilesPage extends ConsumerWidget {
  const ProfilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    void open(String id) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ProfilePage(id)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Neues Profil',
        onPressed: () async {
          final name = await askText(context, 'Neues Profil');
          if (name == null || name.trim().isEmpty) return;
          final id = newId();
          await store.write([
            ProfilesCompanion(
              id: Value(id),
              name: Value(name.trim()),
              sort: Value(DateTime.now().millisecondsSinceEpoch.toDouble()),
            ),
          ]);
          if (context.mounted) open(id);
        },
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
            children: [
              for (final p in ref.watch(treeProvider).profiles)
                Padding(
                  key: ValueKey(p.id),
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Dismissible(
                    key: ValueKey('swipe-${p.id}'),
                    direction: p.id == mainProfile
                        ? DismissDirection.none
                        : DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete_outline),
                    ),
                    confirmDismiss: (_) async {
                      if (ref.read(spacesProvider)[p.id] case final space?) {
                        endSharing(context, ref, space);
                        return false;
                      }
                      final change = await ref
                          .read(taskActions)
                          .deleteProfile(p.id);
                      if (context.mounted) {
                        final main = ref.read(treeProvider).profiles.first;
                        showUndo(
                          context,
                          'Profil gelöscht, sein Inhalt liegt in '
                          '„${main.name}“',
                          change,
                        );
                      }
                      return false;
                    },
                    child: Card(
                      child: ListTile(
                        leading: _badge(ref, p),
                        title: Text(p.name),
                        subtitle: p.id == mainProfile
                            ? const Text('Standardprofil')
                            : null,
                        trailing: SharedBadge(p.id),
                        onTap: () => open(p.id),
                      ),
                    ),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Tasks, Listen und Ansichten gehören zu einem Profil. '
                  'Activities, Skills, Währungen und Rewards können sich '
                  'mehrere teilen.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _badge(WidgetRef ref, Profile p) => IconBadge(
  p.icon,
  p.color,
  onPick: (icon, color) => ref.read(storeProvider).write([
    ProfilesCompanion(id: Value(p.id), icon: Value(icon), color: Value(color)),
  ]),
);

/// Name of a profile and what it shares with the others.
class ProfilePage extends ConsumerWidget {
  const ProfilePage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider), tree = ref.watch(treeProvider);
    final profile = tree.profiles.where((p) => p.id == id).firstOrNull;
    if (profile == null) {
      // Left or deleted on a page above this one, or by somebody else.
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyHint(
          Icons.group_off_outlined,
          'Dieses Profil gibt es nicht mehr',
        ),
      );
    }
    final activities = ref.watch(activitiesProvider).value ?? <Activity>[];
    final rewards = ref.watch(rewardsProvider);
    final shared = ref.watch(spacesProvider).containsKey(id);

    List<Widget> section(
      String title,
      Iterable<
        ({
          String name,
          String icon,
          int color,
          String profiles,
          Insertable Function(Value<String> profiles) row,
        })
      >
      items,
    ) => [
      if (items.isNotEmpty) SectionTitle(title),
      Wrap(
        spacing: 8,
        children: [
          for (final x in items)
            FilterChip(
              avatar: Icon(
                appIcons[x.icon] ?? Icons.circle_outlined,
                size: 18,
                color: Color(x.color),
              ),
              label: Text(x.name),
              showCheckmark: false,
              selected: tree.sharing(x.profiles).contains(id),
              onSelected: (on) async {
                final next = tree.sharing(x.profiles);
                on ? next.add(id) : next.remove(id);
                if (next.isEmpty) {
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          '„${x.name}“ gibt es nur in diesem Profil',
                        ),
                      ),
                    );
                  return;
                }
                await store.write([x.row(Value(next.join(' ')))]);
              },
            ),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Row(
                spacing: 12,
                children: [
                  _badge(ref, profile),
                  Expanded(
                    child: AutoSaveField(
                      value: profile.name,
                      hint: 'Name',
                      style: Theme.of(context).textTheme.headlineSmall,
                      onSave: (v) => store.write([
                        ProfilesCompanion(id: Value(id), name: Value(v.trim())),
                      ]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: Text(shared ? 'Geteilt' : 'Teilen …'),
                  subtitle: Text(
                    id == mainProfile
                        ? 'Das Standardprofil bleibt privat. Lege ein weiteres '
                              'an und verschiebe dorthin, was du teilen willst.'
                        : shared
                        ? 'Personen, Belohnungen und Verlassen'
                        : 'Mit anderen über einen Syncthing-Ordner',
                  ),
                  enabled: id != mainProfile,
                  onTap: () => shared
                      ? openSpace(context, id)
                      : startSharing(
                          context,
                          ref,
                          id,
                          profile.name,
                          isProfile: true,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Was gibt es in diesem Profil?'),
              ...section('Activities', [
                for (final a in activities)
                  if (!a.archived)
                    (
                      name: a.name,
                      icon: a.icon,
                      color: a.color,
                      profiles: a.profiles,
                      row: (p) =>
                          ActivitiesCompanion(id: Value(a.id), profiles: p),
                    ),
              ]),
              for (final (kind, title) in const [
                (AccountKind.skill, 'Skills'),
                (AccountKind.currency, 'Währungen'),
              ])
                ...section(title, [
                  for (final a in tree.purses)
                    if (a.kind == kind)
                      (
                        name: a.name,
                        icon: a.icon,
                        color: a.color,
                        profiles: a.profiles,
                        row: (p) =>
                            AccountsCompanion(id: Value(a.id), profiles: p),
                      ),
                ]),
              ...section('Rewards', [
                for (final r in rewards)
                  (
                    name: r.name,
                    icon: r.icon,
                    color: r.color,
                    profiles: r.profiles,
                    row: (p) => RewardsCompanion(id: Value(r.id), profiles: p),
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
