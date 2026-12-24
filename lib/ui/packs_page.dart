import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/repeat.dart';
import '../data/packs.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import 'common.dart';
import 'icons.dart';
import 'profiles.dart';

/// Ready-made packs, and the ways to get and to make others.
class PacksPage extends ConsumerWidget {
  const PacksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

    Future<void> fromFile() async {
      final file = await FilePicker.pickFile(dialogTitle: 'Pack auswählen');
      if (file == null) return;
      try {
        final text = utf8.decode(await file.readAsBytes());
        final pack = Pack.decode(text)..check(ref.read(storeProvider).db);
        if (context.mounted) open(ImportPackPage(pack));
      } on PackException catch (e) {
        if (context.mounted) showMessage(context, e.message);
      } on FormatException {
        if (context.mounted) showMessage(context, 'Das ist kein Pack');
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Packs')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(
                  'Ein Pack enthält fertige Listen, Vorlagen, Activities, '
                  'Skills und was dazugehört. Deine Einträge, Guthaben und '
                  'Orte sind nie dabei.',
                ),
              ),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.file_open_outlined),
                      title: const Text('Aus Datei importieren …'),
                      onTap: fromFile,
                    ),
                    ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: const Text('Pack erstellen …'),
                      subtitle: const Text('Aus Elementen eines Profils'),
                      onTap: () => open(const ExportPackPage()),
                    ),
                  ],
                ),
              ),
              const SectionTitle('Mitgeliefert'),
              for (final p in ref.watch(builtInPacksProvider).value ?? <Pack>[])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text(p.about),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => open(ImportPackPage(p)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Elements of a pack by kind, each with a check mark.
class _Choice extends StatelessWidget {
  const _Choice(
    this.pack,
    this.chosen,
    this.onChanged, {
    this.known = const {},
  });

  final Pack pack;
  final Set<String> chosen;
  final ValueChanged<Set<String>> onChanged;

  /// Already in the profile.
  final Set<String> known;

  @override
  Widget build(BuildContext context) {
    final all = pack.withNeeds(chosen);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final kind in PackKind.values)
          if ([
                for (final i in pack.items.values)
                  if (i.kind == kind) i,
              ]
              case final items when items.isNotEmpty) ...[
            SectionTitle(
              kind.label,
              trailing: TextButton(
                onPressed: () {
                  final ids = {for (final i in items) i.id};
                  onChanged(
                    chosen.containsAll(ids)
                        ? chosen.difference(ids)
                        : chosen.union(ids),
                  );
                },
                child: Text(
                  items.every((i) => chosen.contains(i.id)) ? 'Keine' : 'Alle',
                ),
              ),
            ),
            Card(
              child: Column(
                children: [
                  for (final i in items)
                    CheckboxListTile(
                      secondary: _icon(i),
                      title: Text(i.name),
                      subtitle: switch (_hint(i, all)) {
                        '' => null,
                        final hint => Text(hint),
                      },
                      value: all.contains(i.id),
                      // Others need it.
                      onChanged: all.contains(i.id) && !chosen.contains(i.id)
                          ? null
                          : (on) => onChanged(
                              on!
                                  ? {...chosen, i.id}
                                  : ({...chosen}..remove(i.id)),
                            ),
                    ),
                ],
              ),
            ),
          ],
      ],
    );
  }

  Widget? _icon(PackItem i) {
    final color = i.row['color'] as int?;
    return switch (i.row['icon']) {
      final String icon when color != null => IconBadge(icon, color),
      _ when color != null => SizedBox(
        width: 40,
        child: Icon(Icons.circle, size: 14, color: Color(color)),
      ),
      _ => null,
    };
  }

  String _hint(PackItem i, Set<String> all) => [
    if (i.row['rrule'] case final String rule) Repeat.parse(rule).label,
    if (known.contains(i.id))
      'schon vorhanden, bleibt wie es ist'
    else if (all.contains(i.id) && !chosen.contains(i.id))
      'wird gebraucht',
  ].join(' · ');
}

/// What of [pack] to add, and to which profile.
class ImportPackPage extends ConsumerStatefulWidget {
  const ImportPackPage(this.pack, {super.key});

  final Pack pack;

  @override
  ConsumerState<ImportPackPage> createState() => _ImportPackPageState();
}

class _ImportPackPageState extends ConsumerState<ImportPackPage> {
  late var _chosen = widget.pack.items.keys.toSet();
  late String _profile = ref.read(profileProvider);

  /// Id of the profile that may be created.
  final _new = newId();
  var _known = const <String>{};

  @override
  void initState() {
    super.initState();
    _compare();
  }

  Future<void> _compare() async {
    final present = await ref.read(packActions).present(_profile);
    final known = widget.pack.matches(present, _profile).keys.toSet();
    if (mounted) setState(() => _known = known);
  }

  Future<void> _import() async {
    final pack = widget.pack, actions = ref.read(packActions);
    final profile = _profile, created = profile == _new;
    final before = ref.read(profileProvider);
    try {
      final change = await actions.import(
        pack.only(_chosen),
        profile,
        newName: created ? pack.name : null,
      );
      if (created || profile != before) await showProfile(ref, profile);
      if (!mounted) return;
      final pages = Navigator.of(context);
      showUndo(
        context,
        change.isEmpty ? 'Alles schon vorhanden' : '„${pack.name}“ importiert',
        change,
        undo: () => actions.undo(change),
      );
      pages.pop();
    } on PackException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pack = widget.pack;
    final count = pack.withNeeds(_chosen).difference(_known).length;
    final profiles = ref.watch(treeProvider).profiles;
    return Scaffold(
      appBar: AppBar(title: Text(pack.name)),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: count == 0
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: _import,
              icon: const Icon(Icons.download),
              label: Text('Importieren: $count'),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
            children: [
              if (pack.about.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                  child: Text(pack.about),
                ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.switch_account_outlined),
                  title: const Text('In Profil'),
                  trailing: DropdownButton<String>(
                    value: _profile,
                    underline: const SizedBox(),
                    items: [
                      for (final p in profiles)
                        DropdownMenuItem(value: p.id, child: Text(p.name)),
                      // Until the import has created it.
                      if (profiles.every((p) => p.id != _new))
                        DropdownMenuItem(
                          value: _new,
                          child: const Text('Neues Profil'),
                        ),
                    ],
                    onChanged: (id) {
                      _profile = id!;
                      _compare();
                    },
                  ),
                ),
              ),
              _Choice(
                pack,
                _chosen,
                (v) => setState(() => _chosen = v),
                known: _known,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Puts elements of a profile into a file.
class ExportPackPage extends ConsumerStatefulWidget {
  const ExportPackPage({super.key});

  @override
  ConsumerState<ExportPackPage> createState() => _ExportPackPageState();
}

class _ExportPackPageState extends ConsumerState<ExportPackPage> {
  late String _profile = ref.read(profileProvider);
  final _name = TextEditingController(), _about = TextEditingController();
  Pack? _pack;
  var _chosen = const <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final pack = await ref.read(packActions).present(_profile);
    if (mounted) {
      setState(() {
        _pack = pack;
        _chosen = const {};
      });
    }
  }

  Future<void> _export() async {
    final name = _name.text.trim().isEmpty ? 'Mein Pack' : _name.text.trim();
    final pack = _pack!.only(_chosen, name: name, about: _about.text.trim());
    final file = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9äöüß]+'), '-');
    final target = await FilePicker.saveFile(
      dialogTitle: 'Pack speichern',
      fileName: 'fittodo-pack-$file.json',
      bytes: utf8.encode(pack.encode()),
    );
    if (target == null || !mounted) return;
    showMessage(context, 'Pack mit ${pack.items.length} Elementen gespeichert');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(treeProvider).profiles, pack = _pack;
    return Scaffold(
      appBar: AppBar(title: const Text('Pack erstellen')),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _chosen.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: _export,
              icon: const Icon(Icons.save_alt),
              label: Text('Speichern: ${pack!.withNeeds(_chosen).length}'),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
            children: [
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _about,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Beschreibung'),
              ),
              const SizedBox(height: 12),
              if (profiles.length > 1)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.switch_account_outlined),
                    title: const Text('Aus Profil'),
                    trailing: DropdownButton<String>(
                      value: _profile,
                      underline: const SizedBox(),
                      items: [
                        for (final p in profiles)
                          DropdownMenuItem(value: p.id, child: Text(p.name)),
                      ],
                      onChanged: (id) {
                        _profile = id!;
                        _load();
                      },
                    ),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
                child: Text(
                  'Was ein Element braucht, kommt von selbst mit. Tasks '
                  'verlieren ihre Termine, Vorlagen behalten sie. In ihrer '
                  'Liste bleiben beide nur, wenn du sie auch auswählst.',
                ),
              ),
              if (pack != null && pack.items.isEmpty)
                const EmptyHint(
                  Icons.inventory_2_outlined,
                  'In diesem Profil gibt es noch nichts zum Weitergeben.',
                ),
              if (pack != null)
                _Choice(pack, _chosen, (v) => setState(() => _chosen = v)),
            ],
          ),
        ),
      ),
    );
  }
}
