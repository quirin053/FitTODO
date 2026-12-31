import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:workmanager/workmanager.dart';

import '../data/backup.dart';
import '../data/db.dart';
import '../data/devices.dart';
import '../data/export.dart';
import '../data/importer.dart';
import '../data/ledger.dart';
import '../data/levels.dart';
import '../data/news.dart';
import '../data/places.dart';
import '../data/prompts.dart';
import '../data/providers.dart';
import '../data/quick_tasks.dart';
import '../data/recurrence.dart';
import '../data/routines.dart';
import '../data/sharing.dart';
import '../data/store.dart';
import '../data/sync.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import 'connectors.dart';
import 'notifications.dart';
import 'publisher.dart';
import 'system.dart';

// Buttons in notifications, the widget and regular work end up here, each in
// an isolate of its own. If the app is alive it does the work, so that only one
// of them holds the data. Otherwise the isolate opens the database itself.

@pragma('vm:entry-point')
void onNotificationAction(NotificationResponse r) =>
    runCommand([r.actionId!, ?r.input].join(':'));

@pragma('vm:entry-point')
void onWork() => Workmanager().executeTask((command, _) async {
  await runCommand(command);
  return true;
});

const _port = 'fittodo';

/// Also reads the folder of the other devices regularly.
Future<void> startBackgroundWork() async {
  if (!isAndroid) return;
  await Workmanager().initialize(onWork);
  await Workmanager().registerPeriodicTask(
    'sync',
    'sync',
    frequency: const Duration(minutes: 15),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );
}

/// Set while the app itself lives in this isolate.
Future<void> Function(String command)? _app;

/// Lets the app do what other isolates ask for.
void answerCommands(Future<void> Function(String command) run) {
  _app = run;
  if (kIsWeb) return;
  final port = ReceivePort();
  IsolateNameServer.removePortNameMapping(_port);
  IsolateNameServer.registerPortWithName(port.sendPort, _port);
  port.listen((message) async {
    final [command as String, reply as SendPort] = message as List;
    reply.send('started');
    try {
      await run(command);
    } finally {
      reply.send('done');
    }
  });
}

Future<bool> _askApp(String command) async {
  final app = IsolateNameServer.lookupPortByName(_port);
  if (app == null) return false;
  final port = ReceivePort();
  final replies = StreamIterator(port);
  app.send([command, port.sendPort]);
  try {
    if (!await replies.moveNext().timeout(const Duration(seconds: 1))) {
      return false;
    }
  } on TimeoutException {
    // Left behind by an app that has ended.
    IsolateNameServer.removePortNameMapping(_port);
    port.close();
    return false;
  }
  await replies.moveNext().timeout(
    const Duration(seconds: 30),
    onTimeout: () => false,
  );
  port.close();
  return true;
}

Future<void> runCommand(String command) async {
  if (_app case final app?) return app(command);
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  if (await _askApp(command)) return;
  await initializeDateFormatting('de');
  final store = await Store.open(Db());
  final notifications = Notifications(store);
  final c = ProviderContainer(
    overrides: [
      storeProvider.overrideWithValue(store),
      notificationsProvider.overrideWithValue(notifications),
      connectorsProvider.overrideWithValue(allConnectors(store)),
      announcer.overrideWith(announce),
    ],
  );
  try {
    await notifications.init();
    await runAlone(c, command);
  } catch (e) {
    await store.log('Fehler bei „$command“: $e');
  } finally {
    c.dispose();
    await store.db.close();
  }
}

/// Shows what others did in shared folders and profiles.
Future<void> Function() announce(Ref ref) => () async {
  final desk = ref.read(newsroom);
  for (final n in await desk.read()) {
    await ref
        .read(notificationsProvider)
        ?.post(
          Note(
            'news:${n.task?.id ?? n.space}',
            Channel.people,
            n.title,
            body: desk.describe(n),
            payload: n.task == null ? '' : 'task:${n.task!.id}',
            actions: {
              if (n.task case final t? when t.status == Status.open)
                'done:${t.id}': 'Erledigt',
            },
          ),
        );
  }
};

/// Everything the open app does on its own as soon as data changes.
Future<void> runAlone(ProviderContainer c, String command) async {
  final store = c.read(storeProvider);
  Future<void> follow() async {
    await reload(c);
    await c.read(taskActions).settle();
    await reload(c);
    await c.read(recurrence).run();
    await reload(c);
    await c.read(ledgerProvider).settleShared();
    await c.read(ledgerProvider).settleGoals();
    await c.read(levelLedger).settle();
    await c.read(ledgerProvider).publish();
    await c.read(publisher).run();
  }

  await reload(c);
  // The task of an early reminder may not exist yet.
  await c.read(recurrence).run();
  await reload(c);
  await c.read(commands)(command);
  await follow();
  await autoBackup(store);
  await autoExport(store);

  // What comes from other people goes on to the own devices below.
  final (shared, errors) = await syncSpaces(store);
  for (final e in errors.values) {
    await store.log(e);
  }
  if (shared > 0) {
    await reload(c);
    await c.read(announcer)();
    await follow();
  }

  final folder = await store.local('syncDir');
  if (folder == null) return;
  try {
    final sync = FolderSync(store, folder), files = await sync.run();
    if (files > 0) await reload(c);
    final added = await c.read(inbox).take(folder);
    if (files + added > 0) await follow();
    if (added > 0) await sync.push();
    if (files + added > 0) await syncSpaces(store);
    await store.log('Abgeglichen ($command)');
  } on FileSystemException {
    await store.log('Kein Zugriff auf den Sync-Ordner');
  } on NewerVersionException catch (e) {
    await store.log('$e');
  }
  // Only now it is known how the other devices are.
  c.invalidate(devicesProvider);
  await c.read(publisher).run();
}

/// Waits until all providers know the latest data.
Future<void> reload(ProviderContainer c) async {
  c
    ..listen(hereProvider, (_, _) {})
    ..listen(measuresProvider, (_, _) {})
    ..listen(sessionsProvider, (_, _) {})
    ..listen(activitiesProvider, (_, _) {})
    ..listen(dayStartProvider, (_, _) {})
    ..listen(watchedPlacesProvider, (_, _) {})
    ..listen(routinesProvider, (_, _) {})
    ..listen(shopRowsProvider, (_, _) {})
    ..listen(foldersProvider, (_, _) {})
    ..listen(guidedProvider, (_, _) {})
    ..listen(voiceProvider, (_, _) {})
    ..listen(answeredProvider, (_, _) {})
    ..listen(devicesProvider, (_, _) {})
    ..listen(troublesProvider, (_, _) {})
    ..invalidate(rowsProvider)
    ..invalidate(sessionsProvider)
    ..invalidate(answeredProvider);
  await c.read(loaded)();
}

/// Carries out a command such as "done:id" from outside the app.
final commands = Provider(
  (ref) => (String command) async {
    await takeInbox(ref.read(storeProvider));
    final [verb, ...args] = command.split(':');
    final id = args.firstOrNull;
    String after(int n) => args.skip(n).join(':');
    final tasks = ref.read(taskActions), tracking = ref.read(trackingActions);
    final session = (ref.read(sessionsProvider).value ?? <Session>[])
        .where((s) => s.id == id)
        .firstOrNull;
    switch (verb) {
      case 'sync':
        await ref.read(routineActions).finishOver();
        await ref.read(importer).run();
      case 'over':
        await ref.read(routineActions).finishOver();
      case 'done':
        final task = ref.read(treeProvider).byId[id];
        if (task?.status == Status.open) await tasks.close(task!);
      case 'snooze':
        await ref.read(storeProvider).write([
          RemindersCompanion(
            id: Value(id!),
            snoozed: Value(tasks.now + int.parse(args[1]) * 60000),
          ),
        ]);
      case 'pause' when session?.running ?? false:
        await tracking.pause(session!);
      case 'resume' when session?.routineId != null:
        await ref.read(routineActions).resume(session!.id);
      case 'resume' when session != null:
        await tracking.start(session.id);
      case 'next' when session?.routineId != null:
        await ref.read(routineActions).next(session!.id);
        await ref.read(routineActions).finishOver();
      case 'set' when session != null:
        await tracking.addSet(session);
      case 'save' when session != null:
        await tracking.finish(session);
      case 'plus' when session != null:
        if (tracking.counterOf(session) case final m?) {
          await tracking.count(session.id, m.id, m.toBase(m.steps.first));
        }
      case 'toggle' when id != null:
        await tracking.toggle(id);
      case 'count' when id != null:
        await tracking.countOnce(id);
      case 'add':
        await _addLine(ref, after(0));
      case 'answer' when id != null:
        await _answer(ref, id, after(1));
      case 'tag':
        await _fire(ref, id, Source.tag, 'NFC-Tag');
      case 'place':
        final tree = ref.read(treeProvider);
        final tasks = <Task>[];
        String? why;
        for (final (t, place) in ref.read(watchedPlacesProvider)) {
          if (fenceOf(tree, t) != id) continue;
          final task = tree.byId[t.templateId]!;
          if (task.isTemplate) {
            await _fire(ref, task.id, Source.place, t.describe(place));
          } else if (!tasks.contains(task)) {
            tasks.add(task);
            why = t.describe(place);
          }
        }
        if (why != null) await _remind(ref, id!, tasks, why);
    }
  },
);

/// The field in the notifications says what became of the text.
Future<void> _addLine(Ref ref, String text) async {
  final added = await ref.read(quickLines).add(text);
  final now = DateTime.now().millisecondsSinceEpoch;
  await ref
      .read(storeProvider)
      .setLocal('quickInput.last', '$now ${added?.label ?? ''}');
  ref.read(notificationsProvider)?.forget('quick');
}

Future<void> _answer(Ref ref, String key, String text) async {
  final ask = ref.read(prompter), slot = ask.find(key);
  if (slot == null) return;
  final notifications = ref.read(notificationsProvider);
  // An answered question is not wanted any more, but says what was saved.
  notifications?.leaving.add('ask:$key');
  final answer = await ask.answer(slot, text);
  if (answer == null) notifications?.leaving.remove('ask:$key');
  final note = questionNote(ref, slot);
  if (note == null) return;
  // Android keeps what was answered in writing until it is shown anew.
  await notifications?.post(
    answer == null
        ? note.withBody('„$text“ passt nicht. ${note.body ?? ''}'.trim())
        : Note(
            note.key,
            note.channel,
            note.title,
            body: '$answer, gespeichert',
            payload: note.payload,
            expires: 4000,
            silent: true,
          ),
  );
}

/// Every device reminds on its own, like at a time. All [tasks] of the [fence]
/// share one note.
Future<void> _remind(
  Ref ref,
  String fence,
  List<Task> tasks,
  String why,
) async {
  final store = ref.read(storeProvider);
  final now = DateTime.now().millisecondsSinceEpoch;
  // At the border of a place the position jumps back and forth.
  final recent = {
    for (final MapEntry(:key, :value)
        in (jsonDecode(await store.local('reminded') ?? '{}') as Map).entries)
      if (now - (value as int) < 15 * 60000) key: value,
  };
  if (recent.containsKey(fence)) return;
  await store.setLocal('reminded', jsonEncode({...recent, fence: now}));
  final tree = ref.read(treeProvider), task = tasks.first;
  final list = tasks
      .map(tree.listsOf)
      .reduce((a, b) => a.intersection(b))
      .firstOrNull;
  tasks.sort(tree.comparator(SortMode.manual, list));
  await ref
      .read(notificationsProvider)
      ?.post(
        tasks.length == 1
            ? Note(
                'place:$fence',
                Channel.reminder,
                task.title,
                body: why,
                payload: 'task:${task.id}',
                actions: {'done:${task.id}': 'Erledigt'},
              )
            : Note(
                'place:$fence',
                Channel.reminder,
                '$why · ${tasks.length} Tasks',
                body: tasks.map((t) => t.title).join(', '),
                payload: list == null ? 'view:all' : 'view:list:$list',
              ),
      );
}

Future<void> _fire(Ref ref, String? id, Source source, String why) async {
  final template = ref.read(treeProvider).byId[id];
  if (template == null || !template.isTemplate) return;
  final task = await ref
      .read(recurrence)
      .fire(template, source, DateTime.now());
  // Nobody has to hear of a second arrival.
  if (task == null || !task.created && source == Source.place) return;
  await ref
      .read(notificationsProvider)
      ?.post(
        Note(
          'fired:${task.id}',
          Channel.reminder,
          template.name,
          body: task.created ? why : '$why · ist schon offen',
          payload: 'task:${task.id}',
          actions: {'done:${task.id}': 'Erledigt'},
        ),
      );
}

/// Turns shared texts into tasks. Android stored them without starting Dart,
/// see RelayActivity.
Future<void> takeInbox(Store store, [Directory? folder]) async {
  folder ??= isAndroid
      ? Directory(
          p.join((await getApplicationSupportDirectory()).path, 'inbox'),
        )
      : null;
  if (folder == null || !await folder.exists()) return;
  await for (final file in folder.list()) {
    if (file is! File) continue;
    final shared = jsonDecode(await file.readAsString()) as Map;
    final (title, notes) = splitShared(
      shared['text'] as String? ?? '',
      shared['subject'] as String?,
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    final profile = await store.local('profile');
    await store.write([
      TasksCompanion(
        // Reading the same file twice gives one task.
        id: Value(TaskActions.copyId(Namespace.url.value, file.path)),
        title: Value(title),
        notes: Value(notes),
        profile: Value.absentIfNull(profile),
        sort: Value(now.toDouble()),
        since: Value(now),
      ),
    ]);
    await file.delete();
  }
}

/// The first line that is more than a link becomes the title.
(String title, String notes) splitShared(String text, String? subject) {
  final lines = text.trim().split('\n').map((l) => l.trim()).toList();
  final link = RegExp(r'^https?://\S+$');
  if (subject?.trim() case final s? when s.isNotEmpty) {
    return (s, text.trim() == s ? '' : text.trim());
  }
  final i = lines.indexWhere((l) => l.isNotEmpty && !link.hasMatch(l));
  if (i < 0) {
    final host = Uri.tryParse(lines.first)?.host ?? '';
    return (host.isEmpty ? lines.first : 'Link: $host', text.trim());
  }
  final title = lines[i].replaceAll(RegExp(r'\s*https?://\S+'), '').trim();
  final rest = lines.length == 1 && title == lines[i]
      ? ''
      : title == lines[i]
      ? (lines..removeAt(i)).join('\n').trim()
      : text.trim();
  return (title.isEmpty ? lines[i] : title, rest);
}
