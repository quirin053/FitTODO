import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/folder.dart';
import '../data/providers.dart';
import '../data/sharing.dart';
import '../data/sync_runner.dart';
import 'common.dart';
import 'settings_page.dart' show chooseFolder;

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
  if (done && context.mounted) openSpace(context, id);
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
        : [for (final x in s.people) x.name].join(', '));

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
      appBar: AppBar(title: Text(space.name)),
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
                            : null,
                        onTap: () => rename(x),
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

const paysNames = {
  Pays.doer: ('Wer erledigt', 'Nur wer beteiligt war'),
  Pays.assigned: ('Wer zugewiesen ist', 'Ohne Zuweisung, wer erledigt'),
  Pays.everyone: ('Alle', 'Jede Person bekommt die volle Belohnung'),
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
        for (final MapEntry(key: v, value: (name, hint)) in paysNames.entries)
          RadioListTile(value: v, title: Text(name), subtitle: Text(hint)),
      ],
    ),
  );
}

/// The first letters of a name in the color of the person.
class PersonBadge extends StatelessWidget {
  const PersonBadge(this.person, {super.key, this.radius = 16});

  final Person person;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: Color(person.color),
    foregroundColor: Colors.white,
    child: Text(
      person.name.characters.take(radius < 12 ? 1 : 2).toString(),
      semanticsLabel: person.name,
      style: TextStyle(fontSize: radius * 0.8),
    ),
  );
}
