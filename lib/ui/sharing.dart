import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/folder.dart';
import '../data/providers.dart';
import '../data/roles.dart';
import '../data/sharing.dart';
import '../data/sync_runner.dart';
import 'common.dart';
import 'icons.dart';
import 'people.dart';
import 'settings_page.dart' show chooseFolder;
import 'shared_items.dart';
import 'space_stats_page.dart';

/// Replaced in tests, which cannot open the dialog of the system.
final folderChooser = Provider((_) => chooseFolder);

void openSpace(BuildContext context, String id) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => SpacePage(id)),
);

/// Marks what others see as well, or that they do not at the moment.
class SharedBadge extends ConsumerWidget {
  const SharedBadge(this.id, {super.key});

  /// That of the folder or profile.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = ref.watch(spacesProvider)[id];
    if (space == null) return const SizedBox();
    final broken =
        space.path == null || ref.watch(syncProvider).spaces.containsKey(id);
    return Icon(
      broken ? Icons.sync_problem : Icons.group_outlined,
      size: 18,
      color: broken ? Theme.of(context).colorScheme.error : null,
      semanticLabel: broken ? 'Geteilt, aber nicht abgeglichen' : 'Geteilt',
    );
  }
}

/// Says after a move who sees the element now.
String movedText(WidgetRef ref, String? space) =>
    switch (ref.read(spacesProvider)[space]) {
      null => 'Verschoben',
      final s => 'Verschoben, alle in „${s.name}“ sehen es jetzt',
    };

/// Runs [action] and tells what is in the way of it.
Future<bool> _try(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action,
) async {
  final sync = ref.read(syncProvider.notifier);
  try {
    await action();
  } on SharingException catch (e) {
    if (context.mounted) showMessage(context, e.message);
    return false;
  }
  await sync.restart();
  return true;
}

/// Entry for the menu of a folder or profile.
SheetAction shareAction(
  BuildContext context,
  WidgetRef ref,
  String id,
  String name, {
  required bool isProfile,
}) => ref.read(spacesProvider).containsKey(id)
    ? SheetAction(
        Icons.group_outlined,
        'Geteilt …',
        () => openSpace(context, id),
        hint: 'Personen, Belohnungen und Verlassen',
      )
    : SheetAction(
        Icons.group_add_outlined,
        'Teilen …',
        () => startSharing(context, ref, id, name, isProfile: isProfile),
        hint: 'Mit anderen über einen Syncthing-Ordner',
      );

Future<void> startSharing(
  BuildContext context,
  WidgetRef ref,
  String id,
  String title, {
  required bool isProfile,
}) async {
  if (!Folder.supported) {
    return showMessage(context, 'Dieser Browser kann keine Ordner öffnen');
  }
  final share = ref.read(sharing);
  final (:lists, :tasks) = await share.extent(id, isProfile: isProfile);
  if (!context.mounted) return;
  final name = await _askPerson(
    context,
    ref,
    title: '„$title“ teilen',
    text:
        'Alle mit Zugriff auf den Syncthing-Ordner sehen und ändern dann '
        '${lists == 1 ? '1 Liste' : '$lists Listen'} und '
        '${tasks == 1 ? '1 Task' : '$tasks Tasks'}, auch erledigte, mit '
        'Notizen und Terminen. Zeiten, Erinnerungen und Verknüpfungen mit '
        'Activities bleiben bei dir.\n\n'
        'Nimm einen eigenen, leeren Ordner, nicht deinen privaten '
        'Sync-Ordner.',
    action: 'Ordner wählen …',
  );
  if (name == null || !context.mounted) return;
  final path = await ref.read(folderChooser)(context, 'Ordner zum Teilen');
  if (path == null || !context.mounted) return;
  final done = await _try(
    context,
    ref,
    () => share.share(id, isProfile: isProfile, path: path, name: name),
  );
  if (!done || !context.mounted) return;
  openSpace(context, id);
  if (isProfile) await offerItems(context, ref, id, quiet: true);
}

/// Takes part in what somebody else has shared.
Future<void> joinSpace(BuildContext context, WidgetRef ref) async {
  if (!Folder.supported) {
    return showMessage(context, 'Dieser Browser kann keine Ordner öffnen');
  }
  final path = await ref.read(folderChooser)(context, 'Geteilter Ordner');
  if (path == null || !context.mounted) return;
  final share = ref.read(sharing);
  String? id;
  final done = await _try(context, ref, () async {
    final (space, names) = await share.look(path);
    // Known from another own device, only the folder was missing.
    var name = ref.read(spacesProvider)[space.id]?.me?.name;
    if (name == null && context.mounted) {
      name = await _askPerson(
        context,
        ref,
        title: '„${space.name}“ beitreten',
        text:
            '${space.kind == 'profiles' ? 'Ein ganzes Profil' : 'Ein Ordner mit Listen'}'
            '${names.isEmpty ? '.' : ', geteilt mit ${names.keys.join(', ')}.'} '
            'Bist du mit einem anderen Gerät schon dabei, nimm denselben '
            'Namen.',
        names: [...names.keys],
        action: 'Beitreten',
      );
    }
    if (name == null) return;
    await share.join(space, path, name);
    id = space.id;
  });
  if (done && id != null && context.mounted) openSpace(context, id!);
}

/// Asks who the user is among [names], or how the others shall see them.
Future<String?> _askPerson(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String text,
  required String action,
  List<String> names = const [],
}) {
  final before = ref
      .read(spacesProvider)
      .values
      .map((s) => s.me?.name)
      .nonNulls
      .firstOrNull;
  final controller = TextEditingController(text: before);
  return showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final name = controller.text.trim();
        void done() => Navigator.pop(context, name);
        return AlertDialog(
          title: Text(title),
          scrollable: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Text(text),
              if (names.isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final n in names)
                      ChoiceChip(
                        label: Text(n),
                        selected: n == name,
                        onSelected: (_) => setState(() => controller.text = n),
                      ),
                  ],
                ),
              TextField(
                controller: controller,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Dein Name'),
                onChanged: (_) => setState(() {}),
                onSubmitted: name.isEmpty ? null : (_) => done(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: name.isEmpty ? null : done,
              child: Text(action),
            ),
          ],
        );
      },
    ),
  );
}

/// Offers the ways to get rid of a shared folder or profile.
void endSharing(BuildContext context, WidgetRef ref, Space space) {
  final share = ref.read(sharing);
  Future<void> leave({required bool keep}) async {
    await share.leave(space.id, keep: keep);
    if (context.mounted) showMessage(context, '„${space.name}“ verlassen');
  }

  showSheet<void>(
    context,
    title: '„${space.name}“ ist geteilt',
    builder: (_) => Column(
      children: [
        SheetAction(
          Icons.logout,
          'Verlassen und behalten',
          () => leave(keep: true),
          hint: 'Alles bleibt als private Kopie, die anderen teilen weiter',
        ),
        SheetAction(
          Icons.group_remove_outlined,
          'Verlassen und bei mir löschen',
          () => leave(keep: false),
          hint: 'Nur auf deinen Geräten, später wieder beitreten geht',
        ),
        SheetAction(
          Icons.delete_forever_outlined,
          'Für alle löschen',
          () async {
            final change = await share.deleteForAll(space.id);
            if (context.mounted) {
              showUndo(context, '„${space.name}“ für alle gelöscht', change);
            }
          },
          hint: 'Mit allen Listen und Tasks darin, bei jeder Person',
        ),
      ],
    ),
  );
}

/// Every shared folder and profile, in the settings.
class SpacesCard extends ConsumerWidget {
  const SpacesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Column(
      children: [
        for (final s in ref.watch(spacesProvider).values)
          ListTile(
            leading: SharedBadge(s.id),
            title: Text(s.name),
            subtitle: Text(_status(ref, s)),
            onTap: () => openSpace(context, s.id),
          ),
        ListTile(
          leading: const Icon(Icons.group_add_outlined),
          title: const Text('Geteiltem Ordner beitreten …'),
          subtitle: const Text(
            'Eigenes teilst du im Menü eines Ordners oder Profils',
          ),
          onTap: () => joinSpace(context, ref),
        ),
      ],
    ),
  );
}

String _status(WidgetRef ref, Space s) =>
    ref.watch(syncProvider).spaces[s.id] ??
    (s.path == null
        ? 'Auf diesem Gerät fehlt noch der Ordner'
        : [
            for (final x in s.people)
              if (x.leftAt == null) x.name,
          ].join(', '));

/// How a folder or profile is shared, and with whom.
class SpacePage extends ConsumerWidget {
  const SpacePage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = ref.watch(spacesProvider)[id];
    // Left or deleted, maybe by somebody else.
    if (space == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyHint(Icons.group_off_outlined, 'Nicht mehr geteilt'),
      );
    }
    final store = ref.watch(storeProvider),
        scheme = Theme.of(context).colorScheme;
    final error = ref.watch(syncProvider).spaces[id];
    final broken = error != null || space.path == null;

    Future<void> relocate() async {
      final path = await ref.read(folderChooser)(context, 'Geteilter Ordner');
      if (path == null || !context.mounted) return;
      await _try(context, ref, () => ref.read(sharing).relocate(space, path));
    }

    Future<void> rename(Person x) async {
      final name = await askText(context, 'Name', initial: x.name);
      if (name == null || name.trim().isEmpty) return;
      final change = await ref.read(sharing).rename(x, name);
      if (context.mounted) showUndo(context, 'Person umbenannt', change);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(space.name),
        actions: [
          IconButton(
            tooltip: 'Statistik',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => openSpaceStats(context, id),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 32),
            children: [
              Card(
                child: ListTile(
                  leading: Icon(
                    broken ? Icons.sync_problem : Icons.sync,
                    color: broken ? scheme.error : scheme.primary,
                  ),
                  title: Text(
                    error ??
                        (space.path == null
                            ? 'Ordner auf diesem Gerät wählen …'
                            : 'Wird abgeglichen'),
                  ),
                  subtitle: space.path == null ? null : Text(space.path!),
                  onTap: relocate,
                ),
              ),
              const SectionTitle('Personen'),
              Card(
                child: Column(
                  children: [
                    for (final x in space.people)
                      ListTile(
                        leading: PersonBadge(x),
                        title: Text(x.name),
                        subtitle: x.id == space.me?.id
                            ? const Text('Das bist du')
                            : x.leftAt == null
                            ? null
                            : const Text('Nicht mehr dabei'),
                        onTap: () => showSheet<void>(
                          context,
                          title: x.name,
                          builder: (sheet) => Column(
                            children: [
                              ColorChoice(x.color, colors: Sharing.colors, (
                                c,
                              ) async {
                                Navigator.pop(sheet);
                                await store.write([
                                  PeopleCompanion(
                                    id: Value(x.id),
                                    color: Value(c),
                                  ),
                                ]);
                              }),
                              const SizedBox(height: 8),
                              ListTile(
                                leading: const Icon(Icons.edit_outlined),
                                title: const Text('Umbenennen …'),
                                onTap: () {
                                  Navigator.pop(sheet);
                                  rename(x);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (space.me == null)
                      ListTile(
                        leading: const Icon(Icons.person_add_alt),
                        title: const Text('Wer bist du?'),
                        onTap: () async {
                          final name = await _askPerson(
                            context,
                            ref,
                            title: 'Wer bist du?',
                            text: 'So sehen dich die anderen.',
                            names: [for (final x in space.people) x.name],
                            action: 'Übernehmen',
                          );
                          if (name != null) {
                            await ref.read(sharing).introduce(id, name);
                          }
                        },
                      ),
                  ],
                ),
              ),
              const SectionTitle('Belohnung für erledigte Tasks'),
              Card(
                child: PaysChoice(
                  space.pays,
                  (v) => store.write([
                    if (space.isProfile)
                      ProfilesCompanion(id: Value(id), pays: Value(v))
                    else
                      FoldersCompanion(id: Value(id), pays: Value(v)),
                  ]),
                ),
              ),
              if (space.isProfile)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.redeem_outlined),
                      title: const Text('Währungen, Skills und Rewards …'),
                      subtitle: const Text('Vorhandene für alle freigeben'),
                      onTap: () => offerItems(context, ref, id),
                    ),
                  ),
                ),
              const SectionTitle('Nur für dich'),
              _Own(space),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(Icons.logout, color: scheme.error),
                  title: const Text('Verlassen oder löschen …'),
                  onTap: () => endSharing(context, ref, space),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _paysHints = {
  Pays.doer: 'Mehrere bekommen sie jeweils ganz',
  Pays.assigned: 'Ohne Zuweisung, wer erledigt hat',
  Pays.everyone: 'Jede Person bekommt die ganze Belohnung',
};

class PaysChoice extends StatelessWidget {
  const PaysChoice(this.value, this.onChanged, {super.key});

  final Pays value;
  final void Function(Pays) onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<Pays>(
    groupValue: value,
    onChanged: (v) => onChanged(v!),
    child: Column(
      children: [
        for (final MapEntry(key: v, value: hint) in _paysHints.entries)
          RadioListTile(value: v, title: Text(v.label), subtitle: Text(hint)),
      ],
    ),
  );
}

/// What the user has chosen for a space. Nobody else sees it.
class _Own extends ConsumerWidget {
  const _Own(this.space);

  final Space space;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider), roles = tree.roles, id = space.id;
    final skills = [
      for (final a in tree.purses)
        if (a.kind == AccountKind.skill) a,
    ];
    final news = roles.news(id);
    Future<void> save(String key, String? value) =>
        ref.read(storeProvider).write([
          SettingsCompanion(id: Value('$key:$id'), value: Value(value ?? '')),
        ]);
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.trending_up),
            title: const Text('Skill für die XP'),
            subtitle: const Text('Wenn der Task keinen eigenen nennt'),
            trailing: _Choice(
              value: tree.accounts[roles.skill(id)]?.id ?? '',
              options: {'': 'Keiner', for (final a in skills) a.id: a.name},
              onChanged: (v) => save('skill', v),
            ),
          ),
          for (final a in tree.accounts.values)
            if (a.standIn && a.space == id)
              ListTile(
                leading: Icon(
                  a.kind == AccountKind.skill
                      ? Icons.trending_up
                      : Icons.payments_outlined,
                ),
                title: Text('„${a.name}“ geht an'),
                trailing: _Choice(
                  value: tree.purseOf(a.id) ?? '',
                  options: {
                    '': 'Nichts',
                    for (final x in tree.purses)
                      if (x.kind == a.kind) x.id: x.name,
                  },
                  onChanged: (v) => ref.read(storeProvider).write([
                    SettingsCompanion(
                      id: Value('purse:${a.id}'),
                      value: Value(v),
                    ),
                  ]),
                ),
              ),
          SwitchListTile(
            secondary: const Icon(Icons.today_outlined),
            title: const Text('Tasks der anderen in „Heute“'),
            subtitle: const Text(
              'Auch was nur anderen zugewiesen ist, mit Erinnerungen',
            ),
            value: roles.sees(id),
            onChanged: (on) => save('today', on ? '1' : '0'),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.timelapse),
            title: const Text('Meine erfasste Zeit zeigen'),
            subtitle: const Text('Die anderen sehen nur die Summe je Task'),
            value: roles.showsTime(id),
            onChanged: (on) async {
              await save('times', on ? '1' : '0');
              if (!on) await ref.read(sharing).hideTime(space);
            },
          ),
          for (final n in News.values)
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: Text('Melden: ${n.label}'),
              value: news.contains(n),
              onChanged: (on) => save(
                'news',
                [
                  for (final x in News.values)
                    if (x == n ? on : news.contains(x)) x.name,
                ].join(','),
              ),
            ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final Map<String, String> options;
  final void Function(String) onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<String>(
    value: options.containsKey(value) ? value : options.keys.first,
    underline: const SizedBox(),
    items: [
      for (final MapEntry(:key, :value) in options.entries)
        DropdownMenuItem(value: key, child: Text(value)),
    ],
    onChanged: (v) => onChanged(v!),
  );
}
