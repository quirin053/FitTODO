import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/dates.dart';
import '../core/units.dart';
import '../data/backup.dart';
import '../data/db.dart';
import '../data/export.dart';
import '../data/folder.dart';
import '../data/ledger.dart';
import '../data/providers.dart';
import '../data/store.dart';
import '../data/sync.dart';
import '../data/sync_runner.dart';
import '../data/tracking.dart';
import '../platform/system.dart';
import 'activity_page.dart';
import 'common.dart';
import 'connections.dart';
import 'diagnosis_page.dart';
import 'packs_page.dart';
import 'places.dart';
import 'profiles.dart';
import 'rewards_page.dart';
import 'task_menu.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? {};
    final dayStart = ref.watch(dayStartProvider);
    final curve = ref.watch(curveProvider);
    final swipe = ref.watch(swipeProvider);
    final device = ref.watch(storeProvider).clock.device;
    void save(String key, String value) => ref.read(storeProvider).write([
      SettingsCompanion(id: Value(key), value: Value(value)),
    ]);

    return Scaffold(
      appBar: AppBar(title: const Text('Mehr')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 32),
            children: [
              const SectionTitle('Abgleich'),
              const _SyncCard(),
              const SectionTitle('Daten'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.save_alt),
                      title: const Text('Backup speichern …'),
                      onTap: () => _export(context, ref),
                    ),
                    const _AutoBackup(),
                    ListTile(
                      leading: const Icon(Icons.table_chart_outlined),
                      title: const Text('Exportieren …'),
                      subtitle: const Text('Einträge und Tasks zur Auswertung'),
                      onTap: () => showSheet<void>(
                        context,
                        title: 'Exportieren',
                        builder: (_) => Column(
                          children: [
                            SheetAction(
                              Icons.table_chart_outlined,
                              'CSV',
                              () => _exportData(context, ref, 'csv', exportCsv),
                              hint: 'Einträge, eine Zeile je Satz, für Excel',
                            ),
                            SheetAction(
                              Icons.data_object,
                              'JSON',
                              () =>
                                  _exportData(context, ref, 'json', exportJson),
                              hint: 'Einträge und Tasks',
                            ),
                          ],
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings_backup_restore),
                      title: const Text('Backup einspielen …'),
                      onTap: () => _import(context, ref),
                    ),
                    ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: const Text('Packs'),
                      subtitle: const Text(
                        'Fertige Vorlagen, Activities und mehr',
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const PacksPage(),
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.switch_account_outlined),
                      title: const Text('Profile'),
                      subtitle: const Text('Zum Beispiel privat und Arbeit'),
                      onTap: () => openProfiles(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: const Text('Orte'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const PlacesPage(),
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.straighten),
                      title: const Text('Metriken'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const _MetricsPage(),
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.bedtime_outlined),
                      title: const Text('Neuer Tag beginnt um'),
                      trailing: DropdownButton<int>(
                        value: dayStart,
                        underline: const SizedBox(),
                        items: [
                          for (var h = 0; h <= 6; h++)
                            DropdownMenuItem(value: h, child: Text('$h:00')),
                        ],
                        onChanged: (h) => save('dayStart', '$h'),
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle('Bedienung'),
              Card(
                child: Column(
                  children: [
                    for (final (key, title, icon, value) in [
                      (
                        'swipeRight',
                        'Nach rechts wischen',
                        Icons.swipe_right_alt,
                        swipe.right,
                      ),
                      (
                        'swipeLeft',
                        'Nach links wischen',
                        Icons.swipe_left_alt,
                        swipe.left,
                      ),
                    ])
                      ListTile(
                        leading: Icon(icon),
                        title: Text(title),
                        trailing: DropdownButton<SwipeAction>(
                          value: value,
                          underline: const SizedBox(),
                          items: [
                            for (final a in SwipeAction.values)
                              DropdownMenuItem(value: a, child: Text(a.label)),
                          ],
                          onChanged: (a) => save(key, a!.name),
                        ),
                      ),
                    ListTile(
                      leading: const Icon(Icons.account_tree_outlined),
                      title: const Text('Offene Subtasks beim Abhaken'),
                      trailing: DropdownButton<String>(
                        value: settings['openChildren'] ?? 'ask',
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: 'ask', child: Text('Fragen')),
                          DropdownMenuItem(
                            value: 'with',
                            child: Text('Mit abhaken'),
                          ),
                          DropdownMenuItem(
                            value: 'leave',
                            child: Text('Offen lassen'),
                          ),
                        ],
                        onChanged: (v) => save('openChildren', v!),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.archive_outlined),
                      title: const Text('Erledigte archivieren nach'),
                      subtitle: const Text(
                        'Danach nur noch in „Erledigt“ und der Suche',
                      ),
                      trailing: DropdownButton<int>(
                        value: ref.watch(archiveDaysProvider),
                        underline: const SizedBox(),
                        items: [
                          for (final d in const [1, 3, 7, 14])
                            DropdownMenuItem(
                              value: d,
                              child: Text(d == 1 ? '1 Tag' : '$d Tagen'),
                            ),
                        ],
                        onChanged: (d) => save('archiveDays', '$d'),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.devices),
                      title: const Text('Name dieses Geräts'),
                      trailing: Text(ref.watch(deviceNameProvider(device))),
                      onTap: () async {
                        final name = await askText(
                          context,
                          'Name dieses Geräts',
                          initial: settings['device:$device'] ?? '',
                        );
                        if (name != null && name.trim().isNotEmpty) {
                          save('device:$device', name.trim());
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SectionTitle('Erinnern und Tracken'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Bei Uhrzeit erinnern'),
                      subtitle: const Text('Gilt für schnell angelegte Tasks'),
                      value: ref.watch(autoRemindProvider),
                      onChanged: (on) => save('autoRemind', on ? '1' : '0'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.schedule),
                      title: const Text('Uhrzeit für ganze Tage'),
                      subtitle: const Text('Wenn der Termin keine Uhrzeit hat'),
                      trailing: Text(ref.watch(reminderTimeProvider)),
                      onTap: () async {
                        final [hour, minute] = ref
                            .read(reminderTimeProvider)
                            .split(':')
                            .map(int.parse)
                            .toList();
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(hour: hour, minute: minute),
                        );
                        if (picked == null) return;
                        String two(int n) => n.toString().padLeft(2, '0');
                        save(
                          'reminderTime',
                          '${two(picked.hour)}:${two(picked.minute)}',
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.hourglass_bottom),
                      title: const Text('Vergessene Sitzung melden nach'),
                      trailing: DropdownButton<int>(
                        value: ref.watch(longSessionProvider),
                        underline: const SizedBox(),
                        items: [
                          for (final h in [1, 2, 3, 4, 6, 8, 12])
                            DropdownMenuItem(value: h, child: Text('$h h')),
                        ],
                        onChanged: (h) => save('longSession', '$h'),
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle('Belohnungen'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.account_circle_outlined),
                      title: const Text('Level und Guthaben in „Heute“'),
                      value: ref.watch(showCharacterProvider),
                      onChanged: (on) => save('character', on ? '1' : '0'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.star_outline),
                      title: const Text('XP für neue Tasks'),
                      trailing: DropdownButton<int>(
                        value: ref.watch(defaultXpProvider),
                        underline: const SizedBox(),
                        items: [
                          for (var xp = 0; xp <= 100; xp += 5)
                            DropdownMenuItem(value: xp, child: Text('$xp')),
                        ],
                        onChanged: (xp) => save('defaultXp', '$xp'),
                      ),
                    ),
                    ExpansionTile(
                      leading: const Icon(Icons.tune),
                      title: const Text('Erweitert'),
                      shape: const Border(),
                      children: [
                        for (final (key, title, value) in [
                          ('levelBase', 'XP für das zweite Level', curve.base),
                          (
                            'levelFactor',
                            'Faktor je weiteres Level',
                            curve.factor,
                          ),
                        ])
                          ListTile(
                            leading: const Icon(Icons.trending_up),
                            title: Text(title),
                            trailing: Text(formatNumber(value)),
                            onTap: () async {
                              final text = await askText(
                                context,
                                title,
                                initial: formatNumber(value),
                                keyboard: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              );
                              final number = parseNumber(text ?? '');
                              // Levels must not become cheaper and cheaper.
                              if (number != null && number >= 1) {
                                save(key, '$number');
                              }
                            },
                          ),
                        ListTile(
                          leading: const Icon(Icons.edit_note),
                          title: const Text('XP anpassen'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const CorrectXpPage(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!kIsWeb) ...[
                const SectionTitle('Verbindungen'),
                const ConnectionTiles(),
              ],
              if (isAndroid) ...[
                const SectionTitle('Berechtigungen'),
                const _Permissions(),
              ],
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.monitor_heart_outlined),
                  title: const Text('Diagnose'),
                  subtitle: const Text('Geplante Alarme und Hintergrundläufe'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const DiagnosisPage(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final lines = await ref.read(storeProvider).snapshot();
    final saved = await saveFile(
      'Backup speichern',
      'fittodo-${dayOf(DateTime.now())}.jsonl',
      FolderSync.encode(lines.map(jsonEncode)),
    );
    if (saved && context.mounted) {
      showMessage(
        context,
        'Backup mit ${lines.length} Datensätzen gespeichert',
      );
    }
  }

  Future<void> _exportData(
    BuildContext context,
    WidgetRef ref,
    String type,
    Future<String> Function(Db) write,
  ) async {
    final text = await write(ref.read(storeProvider).db);
    final name = 'fittodo-${dayOf(DateTime.now())}.$type';
    if (await saveFile('Exportieren', name, text) && context.mounted) {
      showMessage(context, 'Export gespeichert');
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final file = await FilePicker.pickFile(dialogTitle: 'Backup auswählen');
    if (file == null) return;
    List<Json>? lines;
    try {
      lines = FolderSync.decode(utf8.decode(await file.readAsBytes()));
    } on FormatException {
      lines = null;
    }
    if (!context.mounted) return;
    if (lines == null || lines.isEmpty) {
      return showMessage(context, 'Die Datei ist beschädigt oder kein Backup');
    }
    final count = lines.length;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup einspielen?'),
        content: Text(
          'Alle Geräte erhalten den Stand aus dem Backup mit $count '
          'Datensätzen. Spätere Änderungen gehen verloren.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Einspielen'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      final change = await ref.read(storeProvider).restore(lines);
      if (context.mounted) showUndo(context, 'Backup eingespielt', change);
    } on NewerVersionException {
      if (context.mounted) {
        showMessage(context, 'Das Backup stammt aus einer neueren App-Version');
      }
    }
  }
}

/// Asks for a folder that the app can also reach in the background.
Future<String?> _chooseFolder(BuildContext context, String title) async {
  if (isAndroid &&
      !await Permission.manageExternalStorage.request().isGranted) {
    if (context.mounted) {
      showMessage(context, 'Das geht nur mit Zugriff auf Dateien');
    }
    return null;
  }
  return Folder.choose(title);
}

/// Regular backups of this device.
class _AutoBackup extends ConsumerWidget {
  const _AutoBackup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(backupProvider).value, store = ref.watch(storeProvider);
    final scheme = Theme.of(context).colorScheme;
    Future<void> set(Map<String, String?> values) async {
      for (final MapEntry(:key, :value) in values.entries) {
        await store.setLocal(key, value);
      }
      await ref.read(syncProvider.notifier).restart();
    }

    Future<void> choose() async {
      final path = await _chooseFolder(context, 'Ordner für Backups');
      if (path != null) await set({'backupDir': path, 'backupLast': null});
    }

    if (!Folder.supported) return const SizedBox();
    if (s?.folder == null) {
      return ListTile(
        leading: const Icon(Icons.update),
        title: const Text('Automatisches Backup …'),
        subtitle: const Text('Regelmäßig in einen Ordner dieses Geräts'),
        onTap: choose,
      );
    }
    return Column(
      children: [
        ListTile(
          leading: Icon(
            s!.error == null ? Icons.update : Icons.warning_amber,
            color: s.error == null ? null : scheme.error,
          ),
          title: const Text('Automatisches Backup'),
          subtitle: Text(
            '${s.folder}\n'
            '${s.error ?? 'Zuletzt: ${s.last == null ? 'noch keines' : whenLabel(s.last!, dayOf(DateTime.now()))}'}',
          ),
          onTap: choose,
          trailing: IconButton(
            tooltip: 'Automatisches Backup beenden',
            icon: const Icon(Icons.close),
            onPressed: () => set({'backupDir': null, 'backupError': null}),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 56, right: 16, bottom: 8),
          child: Wrap(
            spacing: 16,
            children: [
              for (final (key, value, choices) in [
                (
                  'backupDays',
                  s.days,
                  {1: 'Täglich', 7: 'Wöchentlich', 30: 'Monatlich'},
                ),
                (
                  'backupKeep',
                  s.keep,
                  {
                    for (final n in const [3, 7, 14, 30]) n: '$n behalten',
                  },
                ),
              ])
                DropdownButton<int>(
                  value: value,
                  underline: const SizedBox(),
                  items: [
                    for (final MapEntry(:key, :value) in choices.entries)
                      DropdownMenuItem(value: key, child: Text(value)),
                  ],
                  onChanged: (v) => set({key: '$v'}),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SyncCard extends ConsumerWidget {
  const _SyncCard();

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final path = await _chooseFolder(
      context,
      'Ordner, den Syncthing abgleicht',
    );
    if (path != null) await ref.read(syncProvider.notifier).setFolder(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncProvider);
    final scheme = Theme.of(context).colorScheme;
    if (!Folder.supported) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.sync_disabled),
          title: Text('Dieser Browser kann keine Ordner öffnen'),
          subtitle: Text(
            'Chrome und Edge können es. Hier bleibt der Weg über ein Backup.',
          ),
        ),
      );
    }
    if (sync.folder == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.sync_disabled),
          title: const Text('Ordner wählen …'),
          subtitle: const Text(
            'Derselbe Syncthing-Ordner auf allen Geräten hält sie gleich',
          ),
          onTap: () => _choose(context, ref),
        ),
      );
    }
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              sync.error == null ? Icons.sync : Icons.sync_problem,
              color: sync.error == null ? scheme.primary : scheme.error,
            ),
            title: Text(
              sync.error ??
                  (sync.last == null
                      ? 'Gleicht ab …'
                      : 'Abgeglichen um ${DateFormat.Hms('de').format(sync.last!)}'),
            ),
            subtitle: Text(sync.folder!),
            trailing: IconButton(
              tooltip: 'Jetzt abgleichen',
              icon: const Icon(Icons.refresh),
              onPressed: ref.read(syncProvider.notifier).run,
            ),
            onTap: () => _choose(context, ref),
          ),
          const ListTile(
            leading: Icon(Icons.inbox_outlined),
            title: Text('Eingang'),
            subtitle: Text(
              'Textdateien im Unterordner „eingang“ werden zu Tasks, einer je '
              'Zeile mit Kurzsyntax. Danach wird die Datei gelöscht.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.link_off),
            title: const Text('Abgleich beenden'),
            subtitle: const Text('Daten und Ordner bleiben erhalten'),
            onTap: () => ref.read(syncProvider.notifier).setFolder(null),
          ),
        ],
      ),
    );
  }
}

class _Permissions extends StatefulWidget {
  const _Permissions();

  @override
  State<_Permissions> createState() => _PermissionsState();
}

class _PermissionsState extends State<_Permissions> {
  static const _all = [
    (Permission.notification, 'Benachrichtigungen', 'Timer und Erinnerungen'),
    (
      Permission.manageExternalStorage,
      'Zugriff auf alle Dateien',
      'Nur für den Sync-Ordner',
    ),
    (
      Permission.ignoreBatteryOptimizations,
      'Akku nicht einschränken',
      'Sonst kommen Abgleich und Erinnerungen verspätet',
    ),
    (Permission.locationAlways, 'Standort immer', 'Nur für Orte als Auslöser'),
  ];
  final _granted = <Permission>{};
  late final _lifecycle = AppLifecycleListener(onResume: _check);

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final granted = {
      for (final (p, _, _) in _all)
        if (await p.isGranted) p,
    };
    if (mounted) {
      setState(
        () => _granted
          ..clear()
          ..addAll(granted),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (p, name, hint) in _all)
          ListTile(
            leading: Icon(
              _granted.contains(p) ? Icons.check_circle : Icons.cancel_outlined,
              color: _granted.contains(p)
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
            ),
            title: Text(name),
            subtitle: Text(hint),
            onTap: () async {
              if (p == Permission.locationAlways) {
                await askForLocation(context);
              } else if ((await p.request()).isPermanentlyDenied) {
                await openAppSettings();
              }
              await _check();
            },
          ),
        ListTile(
          leading: const Icon(Icons.battery_alert_outlined),
          title: const Text('Erinnerungen bleiben aus?'),
          subtitle: const Text(
            'Viele Hersteller beenden Apps zusätzlich. Anleitung je Marke '
            'auf dontkillmyapp.com',
          ),
          onTap: () => launchUrl(Uri.parse('https://dontkillmyapp.com')),
        ),
      ],
    ),
  );
}

class _MetricsPage extends ConsumerWidget {
  const _MetricsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = {
      for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
        a.id: a.name,
    };
    final uses = <String, List<String>>{};
    ref.watch(measuresProvider).forEach((activity, measures) {
      for (final m in measures) {
        if (activities[activity] case final name?) {
          (uses[m.id] ??= []).add(name);
        }
      }
    });
    return Scaffold(
      appBar: AppBar(title: const Text('Metriken')),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Eigene Metrik',
        onPressed: () => editMetric(context, ref),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final m in ref.watch(metricsProvider).value ?? <Metric>[])
                ListTile(
                  title: Text(
                    m.unit.isEmpty ? m.name : '${m.name} in ${m.unit}',
                  ),
                  subtitle: Text(
                    uses[m.id]?.join(', ') ?? 'Noch nicht verwendet',
                  ),
                  trailing: uses.containsKey(m.id) || m.id.length < 20
                      ? null
                      : IconButton(
                          tooltip: 'Löschen',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final change = await ref.read(storeProvider).write([
                              MetricsCompanion(
                                id: Value(m.id),
                                deleted: const Value(true),
                              ),
                            ]);
                            if (context.mounted) {
                              showUndo(context, 'Metrik gelöscht', change);
                            }
                          },
                        ),
                  onTap: () => editMetric(context, ref, m),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
