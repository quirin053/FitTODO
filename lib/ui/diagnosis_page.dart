import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/places.dart';
import '../data/providers.dart';
import '../platform/notifications.dart';
import '../platform/publisher.dart';
import 'common.dart';

final _logProvider = StreamProvider.autoDispose((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(
    db.logs,
  )..orderBy([(l) => OrderingTerm.desc(l.seq)])).watch();
});

/// Planned notes that the system really holds.
final _plannedProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(treeProvider);
  final ids = {
    for (final p
        in await ref.read(notificationsProvider)?.pending() ?? const [])
      p.id,
  };
  final notes = await ref.read(publisher).notes();
  return [
    for (final n in notes)
      if (n.at case final at? when at > DateTime.now().millisecondsSinceEpoch)
        (note: n, held: ids.contains(n.id)),
  ]..sort((a, b) => a.note.at!.compareTo(b.note.at!));
});

/// Ids of the place triggers that Android watches for this device.
final _fencesProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(watchedPlacesProvider);
  final fences = await ref.read(storeProvider).local('fences');
  return (jsonDecode(fences ?? '{}') as Map).keys.toSet();
});

final _liveProvider = FutureProvider.autoDispose(
  (ref) async => ref.watch(notificationsProvider)?.live(),
);

/// Makes visible what happens while the app is closed.
class DiagnosisPage extends ConsumerWidget {
  const DiagnosisPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planned = ref.watch(_plannedProvider).value ?? [];
    final places = ref.watch(watchedPlacesProvider);
    final fences = ref.watch(_fencesProvider).value ?? {};
    final tree = ref.watch(treeProvider);
    final log = ref.watch(_logProvider).value ?? <Log>[];
    final format = DateFormat('E, d.M. HH:mm:ss', 'de');
    String time(int at) =>
        format.format(DateTime.fromMillisecondsSinceEpoch(at));
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnose')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Text('Gerät: ${ref.watch(storeProvider).clock.device}'),
              if (ref.watch(_liveProvider).value case final live?)
                Text(
                  live
                      ? 'Live-Benachrichtigungen: an'
                      : 'Live-Benachrichtigungen: aus (gibt es ab Android 16)',
                ),
              const SectionTitle('Geplante Benachrichtigungen'),
              if (planned.isEmpty) const Text('Keine'),
              for (final p in planned)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    p.held ? Icons.alarm_on : Icons.alarm_off,
                    color: p.held ? null : Theme.of(context).colorScheme.error,
                  ),
                  title: Text(p.note.title),
                  subtitle: Text(time(p.note.at!)),
                ),
              if (places.isNotEmpty) const SectionTitle('Überwachte Orte'),
              for (final (trigger, place) in places)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: fences.contains(fenceOf(tree, trigger))
                      ? const Icon(Icons.location_on_outlined)
                      : Icon(
                          Icons.location_off_outlined,
                          color: Theme.of(context).colorScheme.error,
                        ),
                  title: Text(trigger.describe(place)),
                  subtitle: Text(
                    fences.contains(fenceOf(tree, trigger))
                        ? tree.byId[trigger.templateId]!.name
                        : 'Auf diesem Gerät nicht angemeldet',
                  ),
                ),
              const SectionTitle('Protokoll'),
              if (log.isEmpty) const Text('Leer'),
              for (final l in log)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.message),
                  subtitle: Text(time(l.at)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
