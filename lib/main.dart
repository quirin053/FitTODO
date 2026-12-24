import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'data/db.dart';
import 'data/providers.dart';
import 'data/recurrence.dart';
import 'data/store.dart';
import 'data/sync_runner.dart';
import 'data/task_actions.dart';
import 'data/tracking.dart';
import 'platform/notifications.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';
import 'ui/tracking_sheet.dart';

final navigatorKey = GlobalKey<NavigatorState>();

/// Null in tests.
final notificationsProvider = Provider<Notifications?>((_) => null);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de');
  final store = await Store.open(Db());
  runApp(
    ProviderScope(
      overrides: [
        storeProvider.overrideWithValue(store),
        notificationsProvider.overrideWithValue(Notifications()),
      ],
      child: const App(),
    ),
  );
}

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final Future<void>? _ready = ref
      .read(notificationsProvider)
      ?.init(_openSession);

  /// Changes should be in the folder before the system stops the app.
  late final _lifecycle = AppLifecycleListener(
    onResume: () {
      ref.invalidate(todayProvider);
      ref.read(syncProvider.notifier).run();
    },
    onHide: () => ref.read(syncProvider.notifier).run(),
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _lifecycle;
    // Reactions to data, whether it was changed here or on another device.
    ref
      ..listenManual(treeProvider, (_, _) async {
        await ref.read(taskActions).settle();
        await ref.read(recurrence).run();
      })
      ..listenManual(sessionsProvider, (_, sessions) async {
        if (_ready == null) return;
        await _ready;
        await ref
            .read(notificationsProvider)!
            .update(sessions.value ?? [], (s) => sessionTitle(ref, s));
      }, fireImmediately: true)
      ..listenManual(syncProvider, (_, _) {})
      ..listenManual(activitiesProvider, (_, _) {});
  }

  Future<void> _openSession(String id) async {
    final db = ref.read(storeProvider).db;
    final session = (await db.select(db.sessions).get())
        .where((s) => s.id == id && !s.deleted)
        .firstOrNull;
    // The app may just be starting because of the notification.
    if (navigatorKey.currentContext == null) {
      await WidgetsBinding.instance.endOfFrame;
    }
    final context = navigatorKey.currentContext;
    if (session == null || context == null || !context.mounted) return;
    showTracking(
      context,
      activityId: session.activityId,
      taskId: session.taskId,
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FitTODO',
    navigatorKey: navigatorKey,
    debugShowCheckedModeBanner: false,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    locale: const Locale('de'),
    supportedLocales: const [Locale('de')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (_, child) => SessionBar(child: child!),
    home: const Shell(),
  );
}
