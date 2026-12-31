import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quick_actions/quick_actions.dart';

import 'data/db.dart';
import 'data/devices.dart';
import 'data/importer.dart';
import 'data/goals.dart';
import 'data/ledger.dart';
import 'data/levels.dart';
import 'data/news.dart';
import 'data/places.dart';
import 'data/prompts.dart';
import 'data/providers.dart';
import 'data/recurrence.dart';
import 'data/routines.dart';
import 'data/store.dart';
import 'data/sync_runner.dart';
import 'data/task_actions.dart';
import 'data/tracking.dart';
import 'platform/background.dart';
import 'platform/connectors.dart';
import 'platform/notifications.dart';
import 'platform/publisher.dart';
import 'platform/system.dart';
import 'ui/activity_page.dart';
import 'ui/codes.dart';
import 'ui/connections.dart';
import 'ui/devices_page.dart';
import 'ui/level_gains.dart';
import 'ui/palette.dart';
import 'ui/shell.dart';
import 'ui/task_tile.dart';
import 'ui/task_view.dart';
import 'ui/theme.dart';
import 'ui/tracking_sheet.dart';
import 'ui/training_page.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de');
  // A right click opens the menus of the app.
  if (kIsWeb) await BrowserContextMenu.disableContextMenu();
  final store = await Store.open(Db());
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    store.log('Fehler: ${details.exception}');
  };
  PlatformDispatcher.instance.onError = (error, _) {
    store.log('Fehler: $error');
    return false;
  };
  runApp(
    ProviderScope(
      overrides: [
        storeProvider.overrideWithValue(store),
        notificationsProvider.overrideWithValue(Notifications(store)),
        connectorsProvider.overrideWithValue(allConnectors(store)),
        announcer.overrideWith(announce),
      ],
      child: App(colors: await systemColors()),
    ),
  );
}

class App extends ConsumerStatefulWidget {
  const App({super.key, this.colors = ownColors});

  final AppColors colors;

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  /// Browsers only give access to a folder again after a tap.
  bool _tapped = false;

  /// Changes should be in the folder before the system stops the app.
  late final _lifecycle = AppLifecycleListener(
    onResume: () {
      ref.invalidate(todayProvider);
      ref.read(syncProvider.notifier).run();
      takeInbox(ref.read(storeProvider));
      ref.read(routineActions).finishOver();
      // A permission may have been granted in the meantime.
      ref.read(publisher).run();
      ref.read(importer).run();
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
    void publish() {
      // What is being waited for may take longer than the app lives.
      if (mounted) ref.read(publisher).run();
    }

    Future<void> settleLevels() async {
      if (!mounted) return;
      final ups = await ref.read(levelLedger).settle();
      final overlay = navigatorKey.currentState?.overlay;
      if (ups.isNotEmpty && mounted && overlay != null) {
        showLevelUps(overlay, ups);
      }
    }

    // Reactions to data, whether it was changed here or on another device.
    ref
      ..listenManual(treeProvider, (_, _) async {
        await ref.read(taskActions).settle();
        await ref.read(recurrence).run();
        await ref.read(ledgerProvider).settleShared();
        await ref.read(ledgerProvider).settleGoals();
        // Skills and profiles decide about levels as well.
        await settleLevels();
        await ref.read(ledgerProvider).publish();
        publish();
      })
      ..listenManual(balancesProvider, (_, _) async {
        await settleLevels();
        if (mounted) await ref.read(ledgerProvider).publish();
      })
      ..listenManual(levelGainsProvider, (_, _) => settleLevels())
      ..listenManual(profileProvider, (_, _) => publish())
      ..listenManual(sessionsProvider, (_, _) => publish())
      ..listenManual(routinesProvider, (_, _) => publish())
      ..listenManual(routineStepsProvider, (_, _) {})
      ..listenManual(guidedProvider, (_, _) => publish())
      ..listenManual(voiceProvider, (_, _) => publish())
      ..listenManual(measuresProvider, (_, _) => publish())
      ..listenManual(reminderTimeProvider, (_, _) => publish())
      ..listenManual(longSessionProvider, (_, _) => publish())
      ..listenManual(snoozeProvider, (_, _) => publish())
      ..listenManual(quickInputProvider, (_, _) => publish())
      ..listenManual(goalsProvider, (_, _) async {
        await ref.read(ledgerProvider).settleGoals();
        publish();
      })
      ..listenManual(viewsProvider, (_, _) => publish())
      ..listenManual(foldersProvider, (_, _) => publish())
      ..listenManual(shopRowsProvider, (_, _) async {
        await ref.read(ledgerProvider).publish();
        publish();
      })
      ..listenManual(promptsProvider, (_, _) => publish())
      ..listenManual(answeredProvider, (_, _) => publish())
      ..listenManual(watchedPlacesProvider, (_, _) => publish())
      ..listenManual(devicesProvider, (_, _) {})
      ..listenManual(troublesProvider, (_, _) => publish())
      ..listenManual(syncProvider, (_, _) {})
      ..listenManual(linksProvider, (_, _) => ref.read(importer).run())
      ..listenManual(activitiesProvider, (_, _) => publish());
    if (ref.read(notificationsProvider) case final n?) _connect(n);
  }

  /// Links the app with everything that reaches it from outside.
  Future<void> _connect(Notifications notifications) async {
    answerCommands((command) async {
      await ref.read(commands)(command);
      await ref.read(syncProvider.notifier).run();
      await ref.read(publisher).run();
    });
    if (isAndroid) {
      HomeWidget.launches((uri) => uri).listen(
        (uri) => uri.host == 'localhost'
            ? finishStrava(ref, uri)
            : _open([uri.host, ...uri.pathSegments].join(':')),
      );
    }
    await notifications.init(_open);
    if (isAndroid) await const QuickActions().initialize(_open);
    await startBackgroundWork();
    await takeInbox(ref.read(storeProvider));
    await _finishTraining();
    await ref.read(importer).run();
  }

  /// What ended while the app was closed. A training mode that the system closed
  /// must not speak any longer.
  Future<void> _finishTraining() async {
    final routines = ref.read(routineActions);
    await routines.finishOver();
    final guided = await ref.read(storeProvider).local('guided');
    final sessions = await ref.read(sessionsProvider.future);
    if (guided != null &&
        guided != inTraining.value &&
        !sessions.any((s) => s.id == guided && s.routineId != null)) {
      await routines.leave(guided);
    }
  }

  /// Opens "task:id", "session:id", "track:activity", "activity:id",
  /// "routine:id" to start it, "view:id", "into:view" to add to it, "ask:slot",
  /// "scan", "devices" or "add".
  Future<void> _open(String target) async {
    final [kind, ...rest] = target.split(':');
    final id = rest.firstOrNull;
    // The app may just be starting because of this.
    if (navigatorKey.currentContext == null) {
      await WidgetsBinding.instance.endOfFrame;
    }
    await ref.read(rowsProvider.future);
    final sessions = await ref.read(sessionsProvider.future);
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    switch (kind) {
      case 'add':
        startTask(context, ref);
      case 'scan':
        openScanner(context);
      case 'devices':
        openDevices(context);
      case 'task' when id != null:
        final tree = ref.read(treeProvider);
        if (tree.byId[id] case final task?) {
          final store = ref.read(storeProvider);
          await store.setLocal('profile', tree.profileOf(task));
        }
        if (context.mounted) openTask(context, id);
      case 'track' when id != null:
        await ref.read(activitiesProvider.future);
        if (context.mounted) showTracking(context, activityId: id);
      case 'view' || 'into':
        final saved = await ref.read(viewsProvider.future);
        final tree = ref.read(treeProvider), viewId = rest.join(':');
        final view = TaskView.find(viewId, tree, saved);
        final profile = [
          for (final l in tree.lists)
            if (viewId == 'list:${l.id}') l.profile,
          for (final v in saved)
            if (viewId == 'saved:${v.id}') v.profile,
        ].firstOrNull;
        if (profile != null) {
          await ref.read(storeProvider).setLocal('profile', tree.home(profile));
        }
        if (view != null && context.mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => TaskViewPage(view, adding: kind == 'into'),
            ),
          );
        }
      case 'activity' when id != null:
        await Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => ActivityPage(id)),
        );
      // A goal over several activities belongs to none of them.
      case 'activity':
        showArea(context, ref, 2);
      case 'ask' when id != null:
        await ref.read(prompter).ready();
        await ref.read(activitiesProvider.future);
        final slot = ref.read(prompter).find(id);
        if (slot != null && context.mounted) {
          await editEntry(
            context,
            ref,
            activityId: slot.prompt.activityId,
            when: slot.at,
            id: slot.entryId,
          );
        }
      case 'session':
        for (final s in sessions.where((s) => s.id == id)) {
          openSession(context, s);
        }
      case 'routine' when id != null:
        final all = await ref.read(routinesProvider.future);
        await ref.read(routineStepsProvider.future);
        final routine = all.where((r) => r.id == id).firstOrNull;
        if (routine != null && context.mounted) {
          await startRoutine(context, ref, routine);
        }
    }
  }

  /// Work everywhere, also while typing.
  late final _shortcuts = {
    for (final (key, run) in [
      (LogicalKeyboardKey.keyK, showPalette),
      (LogicalKeyboardKey.keyN, startTask),
      (LogicalKeyboardKey.keyF, (BuildContext c, _) => openSearch(c)),
      for (final (i, key) in const [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit5,
      ].indexed)
        (key, (BuildContext c, WidgetRef ref) => showArea(c, ref, i)),
    ])
      SingleActivator(key, control: true): () {
        if (navigatorKey.currentContext case final c?) run(c, ref);
      },
    const SingleActivator(LogicalKeyboardKey.escape): () =>
        navigatorKey.currentState?.maybePop(),
  };

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FitTODO',
    navigatorKey: navigatorKey,
    debugShowCheckedModeBanner: false,
    theme: appTheme(widget.colors(Brightness.light)),
    darkTheme: appTheme(widget.colors(Brightness.dark)),
    locale: const Locale('de'),
    supportedLocales: const [Locale('de')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (_, child) => Listener(
      onPointerUp: kIsWeb && !_tapped
          ? (_) {
              setState(() => _tapped = true);
              ref.read(syncProvider.notifier).regain();
            }
          : null,
      child: CallbackShortcuts(
        bindings: _shortcuts,
        child: SessionBar(child: child!),
      ),
    ),
    home: const Shell(),
  );
}
