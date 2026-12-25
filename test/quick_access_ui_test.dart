import 'package:fittodo/core/units.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/importer.dart';
import 'package:fittodo/platform/connectors.dart';
import 'package:fittodo/ui/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart' show Value;
import 'ui_helpers.dart';

void main() {
  Future<void> activity(String name, List<String> metrics) => store.write([
    ActivitiesCompanion(id: const Value('a'), name: Value(name)),
    for (final (i, m) in metrics.indexed)
      ActivityMetricsCompanion(
        id: Value('a:$m'),
        activityId: const Value('a'),
        metricId: Value(m),
        sort: Value(i.toDouble()),
      ),
  ]);

  appTest('a line from yesterday is an entry, unless it should be a task', (
    tester,
  ) async {
    await activity('Laufen', ['distance']);
    await tester.pumpAndSettle();
    final field = find.byType(TextField).last;
    await tester.enterText(field, 'Laufen 5km gestern');
    await tester.pumpAndSettle();
    expect(find.text('Eintrag: Laufen'), findsOneWidget);
    await quickAdd(tester, 'Laufen 5km gestern');
    expect(await store.db.select(store.db.tasks).get(), isEmpty);
    final entry = await store.db.select(store.db.entries).getSingle();
    expect(entry.activityId, 'a');

    // The message about it covers the parts for a while.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Turned back into text it is a task again.
    await tester.enterText(field, 'Laufen 5km gestern');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Als Text behalten').at(2));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final task = await store.db.select(store.db.tasks).getSingle();
    expect(task.title, 'Laufen gestern');

    // Today it takes a tap.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.enterText(field, 'Laufen 3km');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Als Eintrag speichern'));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(await store.db.select(store.db.entries).get(), hasLength(2));
  });

  appTest('a scale is created, answered and asked for', (tester) async {
    await activity('Tag', []);
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Metrik'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eigene Metrik …'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Name').last,
      'Energie',
    );
    await tester.tap(find.text('Skala'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'müde, okay, wach');
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final metric = await (store.db.select(
      store.db.metrics,
    )..where((m) => m.name.equals('Energie'))).getSingle();
    expect(metric.kind, MetricKind.scale);
    expect(metric.answers, 'müde\nokay\nwach');
    expect(find.text('müde · okay · wach'), findsOneWidget);

    await tester.tap(find.text('Tracken'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('wach'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final value = await store.db.select(store.db.entryValues).getSingle();
    expect(value.value, 3);
    // The message about the saved entry covers it for a while.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Abfrage'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Abfrage'));
    await tester.pumpAndSettle();
    for (final day in ['Sa', 'So']) {
      await tester.ensureVisible(find.text(day));
      await tester.pumpAndSettle();
      await tester.tap(find.text(day));
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Speichern'));
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('Mo, Di, Mi, Do, Fr 21:00'), findsOneWidget);
  });

  testWidgets('a time can be typed with small text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 0.85;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await pickTime(context, '21:30'),
            child: const Text('Uhrzeit'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Uhrzeit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, '21:30');
  });

  appTest('a reminder becomes stubborn', (tester) async {
    await store.write([
      const TasksCompanion(id: Value('t'), title: Value('Tablette')),
      const RemindersCompanion(
        id: Value('r'),
        taskId: Value('t'),
        at: Value('2100-01-01T08:00'),
      ),
      const TasksCompanion(id: Value('t'), inToday: Value(true)),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tablette'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1.1.2100 08:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alle 10 min'));
    await tester.pumpAndSettle();
    expect(find.text('1.1.2100 08:00, alle 10 min'), findsOneWidget);
    expect((await store.db.select(store.db.reminders).getSingle()).every, 10);
  });

  appTest(
    'apps have names, the linked one comes first',
    (tester) async {
      await activity('Social', ['time']);
      await store.setLocal('screen.key', '1');
      await store.setLocal('screen.names', '{"com-a":"Karten","com-b":"Chat"}');
      await store.setLocal(
        'screen.found',
        '{"com-a.time":[7200.0,"2026-12-24"],"com-b.time":[60.0,"2026-12-24"]}',
      );
      await store.write([
        const LinksCompanion(
          id: Value('screen:com-b.time'),
          activityId: Value('a'),
          metricId: Value('time'),
        ),
      ]);
      await tester.tap(find.text('Mehr'));
      await tester.pumpAndSettle();
      final tile = find.text('Bildschirmzeit');
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text('Social\nZeit'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Chat')).dy,
        lessThan(tester.getTopLeft(find.text('Karten')).dy),
      );
    },
    overrides: [
      connectorsProvider.overrideWith((ref) => [ScreenTime(store)]),
    ],
  );
}
