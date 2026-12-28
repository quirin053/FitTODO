import 'dart:async';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/dates.dart';
import '../core/readings.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/importer.dart';
import '../data/providers.dart';
import '../data/tracking.dart';
import '../platform/connectors.dart';
import 'common.dart';
import 'icons.dart';

/// The connectors in the settings.
class ConnectionTiles extends ConsumerWidget {
  const ConnectionTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Column(
      children: [
        for (final c in ref.watch(connectorsProvider))
          ListTile(
            leading: Icon(_icon(c)),
            title: Text(c.name),
            subtitle: Text(switch (ref.watch(connectionProvider(c.id)).value) {
              Connection(:final error?, :final wait) => _problem(error, wait),
              Connection(on: true) => 'Verbunden',
              _ => 'Nicht verbunden',
            }),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => ConnectionPage(c)),
            ),
          ),
      ],
    ),
  );
}

String _problem(String error, Wait? wait) =>
    wait == null || wait.until.isBefore(DateTime.now())
    ? error
    : '$error, nächster Versuch ab '
          '${DateFormat('d.M., HH:mm').format(wait.until)}';

IconData _icon(Connector c) => switch (c.id) {
  'garmin' => Icons.watch_outlined,
  'strava' => Icons.directions_bike,
  'screen' => Icons.phone_android,
  _ => Icons.favorite_outline,
};

/// Keeps what the user allowed on the page of Strava.
Future<void> finishStrava(WidgetRef ref, Uri answer) async {
  final store = ref.read(storeProvider);
  final strava = ref.read(connectorsProvider).whereType<Strava>().first;
  try {
    final key = await strava.finishLogin(answer);
    await ref.read(importer).connect(strava.id, key);
  } on ConnectorException catch (e) {
    await store.setLocal('strava.error', e.message);
  } on Exception {
    await store.setLocal('strava.error', 'Keine Verbindung');
  }
}

/// Connects one service and links what it delivers to metrics.
class ConnectionPage extends ConsumerStatefulWidget {
  const ConnectionPage(this.connector, {super.key});

  final Connector connector;

  @override
  ConsumerState<ConnectionPage> createState() => _ConnectionPageState();
}

class _ConnectionPageState extends ConsumerState<ConnectionPage> {
  bool _busy = false;

  Connector get _connector => widget.connector;

  Future<void> _wait(Future<void> work) async {
    if (!mounted) return work;
    setState(() => _busy = true);
    try {
      await work;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connect() async {
    final import = ref.read(importer);
    switch (_connector) {
      case final HealthConnect health:
        if (await health.connect()) {
          await _wait(import.connect(health.id, '1'));
        }
      case final ScreenTime screen:
        if (await screen.connect()) {
          await _wait(import.connect(screen.id, '1'));
        }
      case final Strava strava:
        final login = await _askStrava();
        if (login == null) return;
        final answer = await strava.login(login.$1, login.$2);
        if (answer != null && mounted) await _wait(finishStrava(ref, answer));
      case final other:
        final key = await askText(context, 'Schlüssel von ${other.name}');
        if (key == null || key.trim().isEmpty) return;
        await _wait(import.connect(other.id, key.trim()));
    }
  }

  Future<(String, String)?> _askStrava() {
    final id = TextEditingController(), secret = TextEditingController();
    return showSheet<(String, String)>(
      context,
      title: 'Bei Strava anmelden',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            controller: id,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Client-ID'),
          ),
          TextField(
            controller: secret,
            decoration: const InputDecoration(labelText: 'Client-Secret'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, (id.text.trim(), secret.text.trim())),
            child: const Text('Im Browser anmelden'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _connector;
    final state = ref.watch(connectionProvider(c.id)).value;
    final links = ref.watch(linksProvider).value ?? const {};
    final since = ref.watch(sinceProvider(c.id));
    final on = state?.on ?? false;
    final resting =
        _busy ||
        (state?.wait?.busy ?? false) &&
            DateTime.now().isBefore(state!.wait!.until);
    // "kind.stat", as far as something was found or linked.
    final known = {
      ...?state?.found.keys,
      for (final l in links.keys)
        if (l.startsWith('${c.id}:')) l.substring(c.id.length + 1),
    };
    final kinds =
        {for (final k in known) k.split('.').first}
            .where((k) => k != Reading.dayKind)
            .toList()
          ..sort((a, b) => _label(a, state).compareTo(_label(b, state)));
    return Scaffold(
      appBar: AppBar(
        title: Text(c.name),
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(_icon(c)),
                      title: Text(on ? 'Verbunden' : 'Nicht verbunden'),
                      subtitle: Text(switch (state) {
                        Connection(:final error?, :final wait) => _problem(
                          error,
                          wait,
                        ),
                        Connection(on: true, :final last?) =>
                          'Abgerufen ${DateFormat('d.M., HH:mm').format(last)}',
                        Connection(on: true) => 'Noch nichts abgerufen',
                        _ => _hint,
                      }),
                      trailing: on
                          ? IconButton(
                              tooltip: 'Jetzt abrufen',
                              icon: const Icon(Icons.refresh),
                              onPressed: resting
                                  ? null
                                  : () => _wait(
                                      ref
                                          .read(importer)
                                          .run(only: c.id, now: true),
                                    ),
                              onLongPress: resting
                                  ? null
                                  : () => _wait(
                                      ref
                                          .read(importer)
                                          .run(only: c.id, all: true),
                                    ),
                            )
                          : null,
                    ),
                    if (on)
                      ListTile(
                        leading: const Icon(Icons.event_outlined),
                        title: const Text('Daten ab'),
                        trailing: Text(
                          since == null
                              ? ''
                              : DateFormat('d.M.yyyy')
                                    .format(DateTime.parse(since)),
                        ),
                        onTap: () => _chooseSince(since),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        spacing: 8,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: on
                            ? [
                                TextButton(
                                  onPressed: () =>
                                      ref.read(importer).disconnect(c.id),
                                  child: const Text('Trennen'),
                                ),
                              ]
                            : [
                                if (_keyPage case final page?)
                                  TextButton(
                                    onPressed: () => launchUrl(
                                      page,
                                      mode: LaunchMode.externalApplication,
                                    ),
                                    child: const Text('Schlüssel erzeugen'),
                                  ),
                                FilledButton(
                                  onPressed: _busy ? null : _connect,
                                  child: const Text('Verbinden'),
                                ),
                              ],
                      ),
                    ),
                  ],
                ),
              ),
              if (on || known.isNotEmpty) ...[
                if (c is ScreenTime)
                  ..._section('Apps', state, links, [
                    for (final kind in _byUse(kinds, state, links))
                      (kind, Stat.time),
                  ])
                else
                  for (final kind in kinds)
                    ..._section(_label(kind, state), state, links, [
                      for (final s in Stat.values)
                        if (known.contains('$kind.${s.name}')) (kind, s),
                    ]),
                if (c.daily.isNotEmpty) ...[
                  ..._section(kindLabel(Reading.dayKind), state, links, [
                    for (final s in c.daily) (Reading.dayKind, s),
                  ]),
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'Tageswerte sind Summen des ganzen Tages. Sie zählen '
                      'zusätzlich zu einzelnen Einträgen derselben Activity.',
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  String get _hint => switch (_connector) {
    HealthConnect() => 'Liest, was andere Apps auf diesem Handy freigeben.',
    ScreenTime() =>
      'Liest, wie lange welche App offen war. Android fragt dafür nach dem '
          'Nutzungszugriff. Verbinde jedes Handy, sie zählen zusammen.',
    Strava() =>
      'Braucht eine eigene API-Anwendung bei Strava. Als „Authorization '
          'Callback Domain“ dort localhost eintragen. Ein Gerät genügt.',
    _ =>
      'Braucht einen persönlichen API-Schlüssel aus Garmin Connect. Er bleibt '
          'auf diesem Gerät, und ein Gerät genügt.',
  };

  Uri? get _keyPage => switch (_connector) {
    Garmin() => Garmin.keyPage,
    Strava() => Strava.keyPage,
    _ => null,
  };

  Future<void> _chooseSince(String? since) async {
    final day = await showDatePicker(
      context: context,
      initialDate: since == null ? null : DateTime.parse(since),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (day == null) return;
    await ref.read(storeProvider).write([
      SettingsCompanion(
        id: Value('since:${_connector.id}'),
        value: Value(dayOf(day)),
      ),
    ]);
    if (mounted) await _wait(ref.read(importer).run(only: _connector.id));
  }

  static String _label(String kind, Connection? state) =>
      state?.names[kind] ?? kindLabel(kind);

  /// Linked apps first, then those used most on their last day.
  static List<String> _byUse(
    List<String> kinds,
    Connection? state,
    Map<String, Link> links,
  ) {
    double rank(String kind) {
      if (links.containsKey('screen:$kind.${Stat.time.name}')) {
        return double.infinity;
      }
      return state?.found['$kind.${Stat.time.name}']?.$1 ?? 0;
    }

    return kinds.sorted((a, b) => rank(b).compareTo(rank(a)));
  }

  List<Widget> _section(
    String title,
    Connection? state,
    Map<String, Link> links,
    List<(String kind, Stat stat)> stats,
  ) {
    final activities = {
      for (final a in ref.watch(activitiesProvider).value ?? <Activity>[])
        a.id: a.name,
    };
    final metrics = {
      for (final m in ref.watch(metricsProvider).value ?? <Metric>[])
        m.id: m.name,
    };
    final today = ref.watch(todayProvider);
    return [
      SectionTitle(title),
      Card(
        child: Column(
          children: [
            for (final (kind, s) in stats)
              if (links['${_connector.id}:$kind.${s.name}'] case final link)
                ListTile(
                  title: Text(
                    _connector is ScreenTime && s == Stat.time
                        ? _label(kind, state)
                        : s.label,
                  ),
                  subtitle: Text(
                    [
                      switch (state?.found['$kind.${s.name}']) {
                        (final value, final day) =>
                          '${s.format(value)}, ${whenLabel(day, today)}',
                        null => 'Noch kein Wert',
                      },
                      if (link != null)
                        if (Importer.betterThan(links, link) case final better?)
                          'kommt schon von ${connectorNames[better.id.split(':').first]}',
                    ].join(' · '),
                  ),
                  trailing: link == null
                      ? const Icon(Icons.add_link)
                      : Text(
                          '${activities[link.activityId] ?? '?'}\n'
                          '${metrics[link.metricId] ?? '?'}',
                          textAlign: TextAlign.end,
                        ),
                  onTap: () => _chooseActivity(
                    kind,
                    s,
                    link,
                    kind == Reading.dayKind ? s.label : _label(kind, state),
                  ),
                ),
          ],
        ),
      ),
    ];
  }

  void _chooseActivity(String kind, Stat stat, Link? old, String label) =>
      showSheet<void>(
        context,
        title: '$label: welche Activity?',
        builder: (_) => Column(
          children: [
            if (old != null)
              SheetAction(Icons.link_off, 'Nicht übernehmen', () async {
                final change = await ref.read(storeProvider).write([
                  LinksCompanion(id: Value(old.id), deleted: const Value(true)),
                ]);
                if (mounted) showUndo(context, 'Zuordnung entfernt', change);
              }),
            for (final a in ref.read(ownActivitiesProvider))
              if (!a.archived)
                SheetAction(
                  appIcons[a.icon] ?? Icons.bolt,
                  a.name,
                  () => _chooseMetric(kind, stat, a.id, a.name),
                ),
            SheetAction(Icons.add, 'Neue Activity …', () async {
              final name = await askText(
                context,
                'Neue Activity',
                initial: label,
              );
              if (name == null || name.trim().isEmpty) return;
              final id = await ref
                  .read(trackingActions)
                  .addActivity(name.trim(), const []);
              if (mounted) _chooseMetric(kind, stat, id, name.trim());
            }),
          ],
        ),
      );

  /// Only metrics that can hold the value, those of the activity first.
  void _chooseMetric(String kind, Stat stat, String activity, String name) {
    final own = {
      for (final m in ref.read(measuresProvider)[activity] ?? <Measure>[])
        if (m.setup != null) m.id,
    };
    final fitting = [
      for (final m in ref.read(metricsProvider).value ?? <Metric>[])
        if (m.kind == MetricKind.amount && m.dimension == stat.dimension) m,
    ];
    showSheet<void>(
      context,
      title: '$name: welche Metrik?',
      builder: (_) => Column(
        children: [
          for (final present in [true, false])
            for (final m in fitting)
              if (own.contains(m.id) == present)
                SheetAction(
                  Icons.straighten,
                  m.name,
                  hint: present ? null : 'Kommt neu zur Activity dazu',
                  () async {
                    final change = await ref.read(storeProvider).write([
                      if (!present)
                        TrackingActions.setup(
                          activity,
                          m,
                          own.length.toDouble(),
                        ),
                      LinksCompanion(
                        id: Value('${_connector.id}:$kind.${stat.name}'),
                        activityId: Value(activity),
                        metricId: Value(m.id),
                        deleted: const Value(false),
                      ),
                    ]);
                    if (mounted) {
                      showUndo(context, 'Zählt jetzt für „$name“', change);
                    }
                  },
                ),
        ],
      ),
    );
  }
}
