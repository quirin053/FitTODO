import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:fittodo/ui/routine_page.dart';
import 'package:fittodo/ui/training_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<void> activity(
    String name,
    List<String> metrics, {
    int? rest,
    double? raise,
  }) => store.write([
    ActivitiesCompanion(id: Value(name), name: Value(name), rest: Value(rest)),
    for (final (i, m) in metrics.indexed)
      ActivityMetricsCompanion(
        id: Value('$name:$m'),
        activityId: Value(name),
        metricId: Value(m),
        sort: Value(i.toDouble()),
        raise: Value(m == 'weight' ? raise : null),
        raiseAt: const Value(12),
      ),
  ]);

  Future<void> entry(String activity, List<Values> sets) => store.write([
    EntriesCompanion(
      id: const Value('e'),
      activityId: Value(activity),
      startedAt: Value(DateTime.now().millisecondsSinceEpoch),
      day: Value('${DateTime.now()}'.substring(0, 10)),
    ),
    for (final (i, set) in sets.indexed)
      for (final MapEntry(:key, :value) in set.entries)
        EntryValuesCompanion(
          id: Value('e:$key:$i'),
          entryId: const Value('e'),
          metricId: Value(key),
          setIndex: Value(i),
          value: Value(value),
        ),
  ]);

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> track(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tap(tester, find.text('Activities'));
    await tap(tester, find.byTooltip('Tracken'));
  }

  Future<Session> session() => (store.db.select(
    store.db.sessions,
  )..where((s) => s.deleted.not())).getSingle();

  /// A few frames, as a running clock never settles.
  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<bool> press(WidgetTester tester, LogicalKeyboardKey key) async {
    final handled = await tester.sendKeyDownEvent(key);
    await tester.sendKeyUpEvent(key);
    await wait(tester);
    return handled;
  }

  const louder = LogicalKeyboardKey.audioVolumeUp,
      quieter = LogicalKeyboardKey.audioVolumeDown;

  appTest('the suggestion is only taken over with a tap', (tester) async {
    await activity('Bank', ['reps', 'weight'], raise: 2500);
    await entry('Bank', [
      for (var i = 0; i < 3; i++) {'reps': 12, 'weight': 20000},
    ]);
    await track(tester);
    expect(find.text('0 kg'), findsOneWidget);
    await tap(tester, find.text('Vorschlag 22,5 kg'));
    expect((await session()).values, {'weight': 22500});
    expect(find.text('Vorschlag 22,5 kg'), findsNothing);
    await store.db.delete(store.db.sessions).go();
  });

  appTest('the break counts down after a set and can be changed', (
    tester,
  ) async {
    await activity('Rudern', ['reps'], rest: 90);
    await track(tester);
    await tap(tester, find.text('+10'));
    await tester.tap(find.text('Satz fertig'));
    await wait(tester);
    expect(find.textContaining(RegExp(r'Pause 1:(30|29)')), findsOneWidget);
    await tester.tap(find.text('+30 s'));
    await wait(tester);
    expect(find.textContaining(RegExp(r'Pause (2:00|1:5\d)')), findsOneWidget);
    await tester.tap(find.text('Beenden'));
    await wait(tester);
    expect(find.textContaining('Pause 1:'), findsNothing);

    await tap(tester, find.text('1:30 min'));
    await tester.enterText(find.byType(TextField).last, '2:00');
    await tap(tester, find.text('OK'));
    expect(find.text('2 min'), findsOneWidget);
    await store.db.delete(store.db.sessions).go();
  });

  appTest('sets are switched on where the metric is changed', (tester) async {
    await activity('Rudern', ['reps'], rest: 90);
    await tap(tester, find.text('Activities'));
    await tap(tester, find.text('Rudern').last);
    expect(find.text('In Sätzen tracken'), findsNothing);
    await tap(tester, find.text('Wiederholungen in Wdh.'));
    expect(find.text('Satzpause'), findsOneWidget);
    await tap(tester, find.text('In Sätzen tracken'));
    expect(find.text('Satzpause'), findsNothing);
    final saved = await store.db.select(store.db.activities).getSingle();
    expect(saved.useSets, false);
  });

  appTest('volume keys count in the training mode and nowhere else', (
    tester,
  ) async {
    await activity('Liegestütze', ['reps'], rest: 60);
    await track(tester);
    expect(await press(tester, louder), false, reason: 'sets the volume');
    await tester.tap(find.byTooltip('Trainingsmodus'));
    await wait(tester);
    expect(find.byType(TrainingPage), findsOneWidget);
    expect(await store.local('guided'), (await session()).id);

    expect(await press(tester, louder), true);
    expect(await press(tester, louder), true);
    expect((await session()).values, {'reps': 2});
    expect(await press(tester, quieter), true);
    expect((await session()).doneSets, [
      {'reps': 2},
    ]);
    expect(find.text('Satzpause'), findsOneWidget);
    await press(tester, quieter);
    expect(find.text('Satzpause'), findsNothing, reason: 'break is over');

    // With the other setting it takes one away.
    await store.write([
      const SettingsCompanion(id: Value('volumeDown'), value: Value('minus')),
    ]);
    await press(tester, louder);
    await press(tester, louder);
    await press(tester, quieter);
    expect((await session()).values, {'reps': 1});

    // A dialog above needs no counting.
    await tester.tap(find.byTooltip('Wiederholungen eingeben'));
    await wait(tester);
    expect(await press(tester, louder), false);
    await tester.tap(find.text('Abbrechen'));
    await wait(tester);

    Navigator.of(tester.element(find.byType(TrainingPage))).pop();
    await wait(tester);
    expect(find.byType(TrainingPage), findsNothing);
    expect(await press(tester, louder), false);
    expect(await store.local('guided'), null);
    await store.db.delete(store.db.sessions).go();
    await wait(tester);
  });

  appTest('a circuit is put together and runs to its end', (tester) async {
    await activity('Kniebeugen', ['reps']);
    await activity('Plank', ['time']);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Activities'));
    await tap(tester, find.widgetWithText(TextButton, 'Routine'));
    await tap(tester, find.widgetWithText(FilterChip, 'Plank'));
    await tap(tester, find.widgetWithText(FilterChip, 'Kniebeugen'));
    await tap(tester, find.text('Anlegen'));
    expect(find.byType(RoutinePage), findsOneWidget);
    expect(find.text('40 s · 20 s Pause'), findsNWidgets(2));
    // 10 s to get ready, 6 × 40 s and 5 × 20 s.
    expect(find.text('5:50 min'), findsOneWidget);
    await tap(tester, find.byTooltip('Runden weniger'));
    await tap(tester, find.byTooltip('Runden weniger'));
    expect(find.text('1:50 min'), findsOneWidget);

    await tester.tap(find.text('Starten'));
    await wait(tester);
    expect(find.text('Bereit machen'), findsOneWidget);
    expect(find.text('Danach Plank · 40 s'), findsOneWidget);
    await tester.tap(find.byTooltip('Weiter'));
    await wait(tester);
    expect(find.text('Plank'), findsOneWidget);
    // The clock of the test stands still, so the time is moved.
    Future<void> pass(int seconds) async {
      final s = await session();
      await store.write([
        SessionsCompanion(
          id: Value(s.id),
          runningSince: Value(s.runningSince! - seconds * 1000),
        ),
      ]);
      await wait(tester);
    }

    await pass(20);
    await tester.tap(find.byTooltip('Weiter'));
    await wait(tester);
    expect(find.text('Danach Kniebeugen · 40 s'), findsOneWidget);

    // The rest passes while nobody looks.
    await pass(60);
    await wait(tester);
    expect(find.text('Geschafft'), findsOneWidget);
    expect(find.textContaining('Kniebeugen'), findsOneWidget);
    await tester.pumpAndSettle();
    final entries = await store.db.select(store.db.entries).get();
    expect({for (final e in entries) e.activityId}, {'Kniebeugen', 'Plank'});
    await tap(tester, find.text('Schließen'));
    expect(find.byType(RoutinePage), findsOneWidget);
  });

  appTest('the history shows pace and volume', (tester) async {
    await activity('Laufen', ['time', 'distance']);
    await entry('Laufen', [
      {'time': 1500, 'distance': 5000},
    ]);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Activities'));
    await tap(tester, find.text('Laufen'));
    final pace = find.widgetWithText(ChoiceChip, 'Pace');
    await tester.scrollUntilVisible(
      pace,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, pace);
    expect(find.text('Pace in min/km pro Woche'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Pace 5:00 min/km'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('5:00 min/km'), findsOneWidget);
  });

  for (final (name, size, scale) in [
    ('a small phone', const Size(320, 560), 1.3),
    ('a phone on its side', const Size(800, 360), 1.0),
    ('its side with large text', const Size(914, 411), 1.3),
    ('small text', const Size(400, 850), .85),
  ]) {
    appTest('the training mode fits on $name', (tester) async {
      tester.view.physicalSize = size;
      if (size.width > size.height) {
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      }
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await activity('Bank', ['reps', 'weight', 'time'], rest: 90, raise: 2500);
      await entry('Bank', [
        for (var i = 0; i < 3; i++) {'reps': 12, 'weight': 20000},
      ]);
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold).first);
      await store.write([
        const SessionsCompanion(
          id: Value('s'),
          activityId: Value('Bank'),
          draft: Value('{"reps":12.0}'),
        ),
      ]);
      await tester.pumpAndSettle();
      openTraining(context, 's').ignore();
      await wait(tester);
      expect(find.byType(TrainingPage), findsOneWidget);
      final buttons = tester.getTopLeft(find.byTooltip('Satz fertig')).dy;
      if (size.width > 320) {
        for (final value in ['12 Wdh.', '0 kg']) {
          expect(
            tester.getBottomLeft(find.text(value)).dy,
            lessThan(buttons),
            reason: '$value is seen without scrolling',
          );
        }
      }
      await tester.tap(find.byTooltip('Satz fertig'));
      await wait(tester);
      expect(find.text('Satzpause'), findsOneWidget);
      if (size.width > size.height) {
        final hint = find.text('Tippen beendet sie');
        final area = find.ancestor(
          of: hint,
          matching: find.byType(SingleChildScrollView),
        );
        expect(
          tester.getBottomLeft(hint).dy,
          lessThan(tester.getBottomLeft(area).dy),
        );
      }
      await store.db.delete(store.db.sessions).go();
      await wait(tester);
    });
  }
}
