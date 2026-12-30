import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backup.dart';
import '../data/folder.dart';
import '../data/from_backup.dart';
import '../data/providers.dart';
import '../data/store.dart';
import '../data/sync.dart';
import '../data/trash.dart';
import 'common.dart';
import 'trash_page.dart';

/// Offers the automatic backups of this device or any other file.
Future<void> takeFromBackup(BuildContext context, WidgetRef ref) async {
  final path = (await ref.read(backupProvider.future)).folder;
  var names = const <String>[];
  if (path != null) {
    try {
      names = [
        for (final f in await Folder(path).files())
          if (f.startsWith('fittodo-') && f.endsWith('.jsonl')) f,
      ]..sort((a, b) => _day(b).compareTo(_day(a)));
    } on Exception {
      // Another file can still be chosen.
    }
  }
  if (!context.mounted) return;

  Future<void> open(Future<String> Function() read) async {
    Backup? backup;
    try {
      final lines = FolderSync.decode(await read());
      if (lines != null) backup = Backup(lines);
    } on Exception {
      backup = null;
    }
    if (!context.mounted) return;
    if (backup == null) {
      return showMessage(context, 'Die Datei ist beschädigt oder kein Backup');
    }
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => FromBackupPage(backup!)),
    );
  }

  Future<void> choose() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Backup auswählen');
    if (file == null) return;
    await open(() async => utf8.decode(await file.readAsBytes()));
  }

  if (names.isEmpty) return choose();
  await showSheet<void>(
    context,
    title: 'Aus welchem Backup?',
    builder: (_) => Column(
      children: [
        for (final name in names)
          SheetAction(
            Icons.history,
            _day(name).split('-').reversed.join('.'),
            () => open(() => Folder(path!).read(name)),
            hint: name,
          ),
        SheetAction(Icons.file_open_outlined, 'Andere Datei …', choose),
      ],
    ),
  );
}

String _day(String name) =>
    RegExp(r'\d{4}-\d\d-\d\d').firstMatch(name)?[0] ?? '';

/// Takes single elements out of a backup.
class FromBackupPage extends ConsumerStatefulWidget {
  const FromBackupPage(this.backup, {super.key});

  final Backup backup;

  @override
  ConsumerState<FromBackupPage> createState() => _FromBackupPageState();
}

class _FromBackupPageState extends ConsumerState<FromBackupPage> {
  var _text = '';
  Kind? _kind = Kind.lists;

  Future<void> _take(Piece e) async {
    final store = ref.read(storeProvider);
    final plans = {
      for (final reset in [false, true])
        reset: await widget.backup.plan(store.db, e, reset: reset),
    };
    if (!mounted) return;
    var reset = false;
    final sure = await showSheet<bool>(
      context,
      title: e.name.isEmpty ? e.kind.label : e.name,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final plan = plans[reset]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                plan.missing.isEmpty
                    ? 'Hiervon fehlt nichts.'
                    : 'Kommt zurück: ${[for (final MapEntry(:key, :value) in plan.missing.entries) '${key.label} $value'].join(', ')}',
              ),
              if (plan.changed > 0)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auch Geändertes zurücksetzen'),
                  subtitle: Text(
                    'Bei ${plan.changed} vorhandenen gilt dann der Stand aus '
                    'dem Backup',
                  ),
                  value: reset,
                  onChanged: (on) => setState(() => reset = on),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: plan.rows.isEmpty
                    ? null
                    : () => Navigator.pop(context, true),
                child: const Text('Zurückholen'),
              ),
            ],
          );
        },
      ),
    );
    if (sure != true) return;
    try {
      final change = await store.writeRows(plans[reset]!.rows);
      if (!mounted) return;
      change.isEmpty
          ? showMessage(context, 'Es ist schon alles da')
          : showUndo(context, 'Aus dem Backup geholt', change);
    } on NewerVersionException {
      if (mounted) {
        showMessage(context, 'Das Backup stammt aus einer neueren App-Version');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.backup.elements;
    final kinds = {for (final e in all) e.kind};
    final kind = kinds.contains(_kind) ? _kind : null;
    final shown = [
      for (final e in all)
        if ((kind == null || e.kind == kind) &&
            e.name.toLowerCase().contains(_text))
          e,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Aus Backup holen')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Suchen',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) =>
                          setState(() => _text = v.trim().toLowerCase()),
                    ),
                    KindFilter(kinds, kind, (k) => setState(() => _kind = k)),
                  ],
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? const EmptyHint(Icons.search_off, 'Nichts gefunden')
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 32),
                        itemCount: shown.length,
                        itemBuilder: (_, i) => ListTile(
                          leading: Icon(shown[i].kind.icon),
                          title: Text(
                            shown[i].name.isEmpty ? 'Ohne Name' : shown[i].name,
                          ),
                          onTap: () => _take(shown[i]),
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
