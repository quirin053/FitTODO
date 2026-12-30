import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/devices.dart';
import '../data/providers.dart';
import 'common.dart';
import 'edits_page.dart';

void openDevices(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const DevicesPage()),
);

/// Says in "Heute" what is wrong with other devices.
class DeviceBanner extends ConsumerWidget {
  const DeviceBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(troublesProvider);
    if (all.isEmpty) return const SizedBox();
    return Card(
      child: ListTile(
        dense: true,
        leading: Icon(
          Icons.sync_problem,
          color: Theme.of(context).colorScheme.error,
        ),
        title: Text(all.first.title),
        subtitle: Text(
          all.length == 1
              ? all.first.hint
              : 'Und ${all.length - 1} weitere Meldungen',
        ),
        onTap: () => openDevices(context),
      ),
    );
  }
}

/// Every device in the sync folder and how far it is.
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider), own = store.clock.device;
    final devices = ref.watch(devicesProvider).value ?? const <Device>[];
    final troubles = {
      for (final t in ref.watch(troublesProvider)) t.device.id: t,
    };
    final scheme = Theme.of(context).colorScheme;
    String files(int n) => n == 1 ? '1 Datei' : '$n Dateien';

    Future<void> rename(String id) async {
      final name = await askText(
        context,
        'Name des Geräts',
        initial: ref.read(settingsProvider).value?['device:$id'] ?? '',
      );
      if (name == null || name.trim().isEmpty) return;
      await store.write([
        SettingsCompanion(id: Value('device:$id'), value: Value(name.trim())),
      ]);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Geräte')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.smartphone),
                  title: Text(ref.watch(deviceNameProvider(own))),
                  subtitle: Text(
                    'Dieses Gerät · Datenstand ${store.db.schemaVersion}',
                  ),
                  onTap: () => rename(own),
                ),
              ),
              for (final d in devices)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            troubles.containsKey(d.id)
                                ? Icons.sync_problem
                                : Icons.devices,
                            color: troubles.containsKey(d.id)
                                ? scheme.error
                                : null,
                          ),
                          title: Text(ref.watch(deviceNameProvider(d.id))),
                          subtitle: Text(
                            [
                              if (troubles[d.id] case final t?)
                                '${t.title}. ${t.hint}',
                              'Zuletzt da: ${momentLabel(d.seen)}',
                              d.schema == null
                                  ? 'Datenstand unbekannt, älter als 19'
                                  : 'Datenstand ${d.schema}',
                              if (d.waiting > 0)
                                'Hier noch nicht gelesen: ${files(d.waiting)}',
                              if (d.schema != null)
                                d.behind == 0
                                    ? 'Kennt alles von hier'
                                    : 'Dort noch nicht gelesen: '
                                          '${files(d.behind)}',
                            ].join('\n'),
                          ),
                          onTap: () => rename(d.id),
                        ),
                        SwitchListTile(
                          secondary: const Icon(Icons.notifications_outlined),
                          title: const Text('Probleme melden'),
                          subtitle: const Text(
                            'Aus für Geräte, die du nicht mehr nutzt',
                          ),
                          value: !ref.watch(mutedProvider(d.id)),
                          onChanged: (on) => store.write([mute(d.id, on: !on)]),
                        ),
                      ],
                    ),
                  ),
                ),
              if (devices.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Im Ordner ist noch kein anderes Gerät.'),
                ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.notification_important_outlined),
                  title: const Text('Melden, wenn eines schweigt'),
                  trailing: DropdownButton<int>(
                    value: ref.watch(silentDaysProvider),
                    underline: const SizedBox(),
                    items: [
                      for (final d in {
                        0, 1, 2, 3, 5, 7, 14, 30, //
                        ref.watch(silentDaysProvider),
                      }.toList()..sort())
                        DropdownMenuItem(
                          value: d,
                          child: Text(switch (d) {
                            0 => 'Nie',
                            1 => 'Nach 1 Tag',
                            _ => 'Nach $d Tagen',
                          }),
                        ),
                    ],
                    onChanged: (d) => store.write([
                      SettingsCompanion(
                        id: const Value('silentDays'),
                        value: Value('$d'),
                      ),
                    ]),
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
