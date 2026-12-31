import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fittodo/core/dates.dart';
import 'package:fittodo/core/quick_add.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/filter.dart';
import 'package:fittodo/data/ledger.dart';
import 'package:fittodo/data/news.dart';
import 'package:fittodo/data/providers.dart';
import 'package:fittodo/data/quick_tasks.dart';
import 'package:fittodo/data/reminders.dart';
import 'package:fittodo/data/sharing.dart';
import 'package:fittodo/data/spaces.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('fittodo_wg'));
  tearDown(() => dir.delete(recursive: true));

  Future<Harness> person() async {
    final h = await Harness.create(today: '2030-05-06');
    h.container
      ..listen(spacesProvider, (_, _) {})
      ..listen(foldersProvider, (_, _) {})
      ..listen(namesProvider, (_, _) {})
      ..listen(balancesProvider, (_, _) {});
    return h;
  }

  final news = <String>[];

  /// What the app does after every exchange.
  Future<void> exchange(List<Harness> all) async {
    news.clear();
    for (var i = 0; i < 2; i++) {
      for (final h in all) {
        expect((await syncSpaces(h.store)).$2, isEmpty);
        await h.settled();
        final desk = h.container.read(newsroom);
        for (final n in await desk.read()) {
          news.add('${n.task.title}: ${desk.describe(n)}');
        }
        await h.container.read(ledgerProvider).settleShared();
        await h.settled();
      }
    }
  }

  String me(Harness h) => h.container.read(spacesProvider)['f']!.me!.id;
  double balance(Harness h, String account) =>
      h.container.read(balancesProvider).value?[account] ?? 0;
  Future<void> set(Harness h, String key, String value) async {
    await h.store.write([
      SettingsCompanion(id: Value(key), value: Value(value)),
    ]);
    await h.settled();
  }

  Future<(Harness, Harness)> pair() async {
    final a = await person(), b = await person();
    await a.store.write([
      const FoldersCompanion(id: Value('f'), name: Value('Haushalt')),
      const TaskListsCompanion(
        id: Value('l'),
        name: Value('Putzen'),
        folderId: Value('f'),
      ),
      const AccountsCompanion(id: Value('gold'), name: Value('Gold')),
    ]);
    await b.store.write([
      const AccountsCompanion(id: Value('gulden'), name: Value('gold')),
      const AccountsCompanion(id: Value('taler'), name: Value('Taler')),
      const AccountsCompanion(
        id: Value('home'),
        name: Value('Haushalten'),
        kind: Value(AccountKind.skill),
      ),
    ]);
    await a.settled();
    await a.container
        .read(sharing)
        .share('f', isProfile: false, path: dir.path, name: 'Anna');
    await exchange([a]);
    final share = b.container.read(sharing);
    final (space, _) = await share.look(dir.path);
    await share.join(space, dir.path, 'Ben');
    await exchange([b, a]);
    return (a, b);
  }

  Future<String> bath(Harness a, [TasksCompanion? more]) => a.add(
    'Bad',
    lists: {'l'},
    more: (more ?? const TasksCompanion()).copyWith(xp: const Value(10)),
  );

  test('only who did it gets the reward, until that changes', () async {
    final (a, b) = await pair();
    final id = await bath(a);
    await exchange([a, b]);
    await b.tasks.close(b.task(id));
    await b.settled();
    expect(balance(b, 'xp'), 10);
    await exchange([b, a]);
    expect(a.tree.doersOf(a.task(id)), {me(b)});
    expect(balance(a, 'xp'), 0);

    // It was both of them.
    await a.tasks.setDoers(a.task(id), {me(a), me(b)});
    await exchange([a, b]);
    expect((balance(a, 'xp'), balance(b, 'xp')), (10, 10));
    await a.tasks.setDoers(a.task(id), {me(a)});
    await exchange([a, b]);
    expect((balance(a, 'xp'), balance(b, 'xp')), (10, 0));

    await b.tasks.reopen(b.task(id));
    await exchange([b, a]);
    expect((balance(a, 'xp'), balance(b, 'xp')), (0, 0));
    expect(a.tree.doersOf(a.task(id)), isEmpty);
  });

  test('all or those it is up to can get it instead', () async {
    final (a, b) = await pair();
    await a.store.write([
      const FoldersCompanion(id: Value('f'), pays: Value(Pays.everyone)),
    ]);
    await a.settled();
    final all = await bath(a), some = await bath(a);
    await a.tasks.update(
      a.task(some),
      const TasksCompanion(pays: Value(Pays.assigned)),
    );
    await a.tasks.assign([a.task(some)], {me(b)});
    await exchange([a, b]);
    await a.tasks.close(a.task(all));
    await a.settled();
    await a.tasks.close(a.task(some));
    await exchange([a, b]);
    expect((balance(a, 'xp'), balance(b, 'xp')), (10, 20));
    // Nobody gets anything for what was done before.
    final c = await person(), share = c.container.read(sharing);
    final (space, names) = await share.look(dir.path);
    expect(names.keys, ['Anna', 'Ben']);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await share.join(space, dir.path, 'Cleo');
    await exchange([c, a, b]);
    expect(c.tree.byId[all]?.status, Status.done);
    expect(balance(c, 'xp'), 0);
  });

  test('currencies stand for own ones, skills can be chosen', () async {
    final (a, b) = await pair();
    final id = await bath(a);
    await a.store.write([Ledger.gives(id, 'gold', amount: 5)]);
    await a.store.write([
      const FoldersCompanion(id: Value('f'), pays: Value(Pays.everyone)),
    ]);
    await a.settled();
    final standIn = standInId('gold');
    expect(a.tree.yieldsOf(id).single.account, standIn);
    expect(a.tree.ownAccounts.map((x) => x.id), ['gold']);
    await set(b, 'skill:f', 'home');
    await exchange([a, b]);
    expect(b.tree.ownAccounts, hasLength(3));
    await a.tasks.close(a.task(id));
    await exchange([a, b]);
    expect((balance(a, 'gold'), balance(b, 'gulden')), (5, 5));
    expect((balance(b, 'xp'), balance(b, 'home')), (0, 10));

    await set(b, 'purse:$standIn', 'taler');
    final next = await bath(a);
    await a.store.write([Ledger.gives(next, 'gold', amount: 3)]);
    await a.settled();
    await a.tasks.close(a.task(next));
    await exchange([a, b]);
    expect((balance(b, 'gulden'), balance(b, 'taler')), (5, 3));
  });

  test('"Heute" and reminders leave out what is up to others', () async {
    final (a, b) = await pair();
    const today = TasksCompanion(due: Value('2030-05-06T18:00'));
    final own = await bath(a, today), any = await bath(a, today);
    final part = await a.add('Wanne', parent: own);
    await a.tasks.assign([a.task(own)], {me(a)});
    await exchange([a, b]);
    for (final id in [own, any]) {
      await b.store.write([
        RemindersCompanion(
          id: Value('r$id'),
          taskId: Value(id),
          anchor: const Value(Anchor.due),
        ),
      ]);
    }
    await b.settled();
    expect(b.tree.isToday(b.task(own)), isFalse);
    expect(b.tree.isToday(b.task(any)), isTrue);
    expect(b.tree.concerns(b.task(part)), isFalse);
    expect(a.tree.isToday(a.task(own)), isTrue);
    Future<List<String>> rings() async => [
      for (final r in await b.container.read(alarms)()) r.taskId,
    ];
    expect(await rings(), [any]);

    final forA = Filter(people: {me(a)});
    expect(forA.matches(b.tree, b.task(part)), isTrue);
    expect(forA.matches(b.tree, b.task(any)), isFalse);
    const free = Filter(people: {Filter.noOne}), mine = Filter(people: {'me'});
    expect(free.matches(b.tree, b.task(any)), isTrue);
    expect(mine.matches(b.tree, b.task(own)), isFalse);
    expect(mine.matches(a.tree, a.task(own)), isTrue);
    expect(Filter.decode(mine.encode()).people, {'me'});

    await set(b, 'today:f', '1');
    expect(b.tree.isToday(b.task(own)), isTrue);
    expect(await rings(), hasLength(2));
  });

  test('a parent that closes by itself is the work of all', () async {
    final (a, b) = await pair();
    final id = await bath(a, const TasksCompanion(autoComplete: Value(true)));
    final x = await a.add('Wanne', parent: id);
    final y = await a.add('Boden', parent: id);
    await exchange([a, b]);
    await a.tasks.close(a.task(x));
    await exchange([a, b]);
    await b.tasks.close(b.task(y));
    await exchange([b, a]);
    expect(a.task(id).status, Status.done);
    expect(a.tree.doersOf(a.task(id)), {me(a), me(b)});
    // The whole for both, and each their own part.
    expect((balance(a, 'xp'), balance(b, 'xp')), (15, 15));
  });

  test('templates repeat for all, also with what is private', () async {
    // Stamps carry the day, and nobody believes one from the far future.
    final day = dayOf(DateTime.now()), next = addDays(day, 1);
    final (a, b) = await pair();
    final (t, _) = await a.tasks.add(
      TasksCompanion(
        title: const Value('Müll'),
        isTemplate: const Value(true),
        rrule: const Value('FREQ=DAILY'),
        repeatFrom: Value(day),
        due: const Value('+0T18:00'),
      ),
      lists: {'l'},
    );
    await a.settled();
    await a.tasks.assign([a.task(t)], {me(b)});
    await exchange([a, b]);
    await b.store.write([
      RemindersCompanion(
        id: const Value('r'),
        taskId: Value(t),
        anchor: const Value(Anchor.due),
      ),
      // The others go on.
      BreaksCompanion(
        id: const Value('x'),
        firstDay: Value(day),
        lastDay: Value(next),
      ),
    ]);
    await b.settled();
    await a.goTo(day);
    await exchange([a, b]);
    await b.goTo(day);
    final task = b.tree.tasks.single;
    expect(b.tree.assigneesOf(task), {me(b)});
    expect(b.tree.remindersOf(task), hasLength(1));
    expect(a.tree.remindersOf(a.tree.tasks.single), isEmpty);
    await b.goTo(next);
    expect(b.tree.tasks, hasLength(1 + 1));
  });

  test('others are told what they want to know', () async {
    final (a, b) = await pair();
    await exchange([a, b]);
    expect(news, isEmpty);
    final id = await bath(a);
    await exchange([a, b]);
    expect(news, isEmpty);
    await a.tasks.assign([a.task(id)], {me(b)});
    await exchange([a, b]);
    expect(news, ['Bad: Dir zugewiesen von Anna in „Haushalt“']);
    await set(a, 'news:f', 'done');
    await set(b, 'news:f', 'added,assigned');
    await b.tasks.close(b.task(id));
    await exchange([b, a]);
    expect(news, ['Bad: Erledigt von Ben in „Haushalt“']);
    await a.add('Küche', lists: {'l'});
    await exchange([a, b]);
    expect(news, ['Küche: Neuer Task von Anna in „Haushalt“']);
  });

  test('time is only told if somebody wants that', () async {
    final (a, b) = await pair();
    final id = await bath(a);
    await a.store.write([
      EntriesCompanion(
        id: const Value('e'),
        taskId: Value(id),
        startedAt: const Value(1),
      ),
      const EntryValuesCompanion(
        id: Value('v'),
        entryId: Value('e'),
        metricId: Value('time'),
        value: Value(600),
      ),
    ]);
    await exchange([a, b]);
    expect(b.tree.involvedIn(b.task(id)), isEmpty);
    await set(a, 'times:f', '1');
    await exchange([a, b]);
    expect(b.tree.involvedIn(b.task(id)).single.seconds, 600);
    await set(a, 'times:f', '0');
    await exchange([a, b]);
    expect(b.tree.involvedIn(b.task(id)).single.seconds, isNull);
  });

  test('the short syntax knows the people', () async {
    final (_, b) = await pair();
    final q = QuickAdd.parse(
      'Fenster &an &ich #Putzen',
      today: '2030-05-06',
      names: b.container.read(namesProvider),
    );
    expect(q.title, 'Fenster');
    final (id, _) = await b.tasks.addQuick(q);
    await b.settled();
    expect(b.tree.assignedTo(b.task(id)), hasLength(2));
  });
}

String standInId(String name) => Spaces.standInId('f', 'currency', name);
