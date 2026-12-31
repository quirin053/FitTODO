import 'package:fittodo/core/dates.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/ui/pairing_view.dart';
import 'package:fittodo/ui/history.dart';
import 'package:fittodo/ui/queries_page.dart';
import 'package:fittodo/ui/stats_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart' show Value;
import 'ui_helpers.dart';

void main() {
  final today = dayOf(DateTime.now()), yesterday = addDays(today, -1);
  int at(String day, int hour, [int minute = 0]) {
    final d = DateTime.parse(day);
    return DateTime(
      d.year,
      d.month,
      d.day,
      hour,
      minute,
    ).millisecondsSinceEpoch;
  }

  Future<void> activities() => store.write([
    for (final (id, name, metric) in [
      ('bed', 'Schlaf', 'time'),
      ('run', 'Laufen', 'distance'),
      ('read', 'Lesen', 'time'),
    ]) ...[
      ActivitiesCompanion(id: Value(id), name: Value(name)),
      ActivityMetricsCompanion(
        id: Value('$id:$metric'),
        activityId: Value(id),
        metricId: Value(metric),
      ),
    ],
  ]);

  Future<void> entry(
    String activity,
    String day,
    int from,
    int to,
    String metric,
    double value,
  ) => store.write([
    EntriesCompanion(
      id: Value('$activity$from'),
      activityId: Value(activity),
      day: Value(day),
      startedAt: Value(from),
      endedAt: Value(to),
    ),
    EntryValuesCompanion(
      id: Value('$activity$from:$metric:0'),
      entryId: Value('$activity$from'),
      metricId: Value(metric),
      value: Value(value),
    ),
  ]);

  Future<void> open(WidgetTester tester, StatsTab tab) async {
    openStats(tester.element(find.byType(Scaffold).first), tab: tab);
    await tester.pumpAndSettle();
  }

  appTest('a gap of the day is filled with beginning and end', (tester) async {
    await activities();
    await entry(
      'bed',
      yesterday,
      at(addDays(yesterday, -1), 23),
      at(yesterday, 7),
      'time',
      8 * 3600,
    );
    await entry(
      'read',
      yesterday,
      at(yesterday, 9),
      at(yesterday, 24),
      'time',
      1,
    );
    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Auswertung'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Tag'));
    await tester.pumpAndSettle();
    // Swiping to the right goes back.
    await tester.fling(find.byType(TabBarView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.textContaining('Gestern'), findsOneWidget);
    expect(find.text('22 h belegt · 2 h frei'), findsOneWidget);
    final gap = find.text('+ 2 h frei');
    await tester.ensureVisible(gap);
    await tester.pumpAndSettle();
    await tester.tap(gap);
    await tester.pumpAndSettle();
    expect(find.text('Was war von 07:00 bis 09:00?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'Lesen'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, '07:00'), findsOneWidget);
    expect(find.text('bis 09:00'), findsOneWidget);
    expect(find.widgetWithText(TextField, '120'), findsOneWidget);
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('24 h belegt · 0 min frei'), findsOneWidget);
    final saved = await (store.db.select(
      store.db.entries,
    )..where((e) => e.startedAt.equals(at(yesterday, 7)))).getSingle();
    expect(saved.endedAt, at(yesterday, 9));

    // A long press offers more.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.longPress(
      find.textContaining('Lesen', findRichText: true).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(find.text('Eintrag gelöscht'), findsOneWidget);
  });

  appTest('a slow swipe goes the way of the finger', (tester) async {
    await open(tester, StatsTab.day);
    Future<void> swipe(double dx) async {
      await tester.timedDrag(
        find.byType(SpanSwipe),
        Offset(dx, 0),
        const Duration(seconds: 4),
      );
      await tester.pumpAndSettle();
    }

    await swipe(150);
    expect(find.textContaining('Gestern'), findsOneWidget);
    await swipe(-150);
    expect(find.textContaining('Heute · '), findsOneWidget);
  });

  appTest('the year adds up to the same as the history', (tester) async {
    await activities();
    final year = today.substring(0, 4);
    for (final (day, km) in [('$year-01-01', 5.5), (today, 3.25)]) {
      await entry('run', day, at(day, 0), at(day, 0), 'distance', km * 1000);
    }
    await tester.pumpAndSettle();
    openStats(
      tester.element(find.byType(Scaffold).first),
      tab: StatsTab.year,
      activityId: 'run',
    );
    await tester.pumpAndSettle();
    expect(find.text('Laufen · Distanz'), findsOneWidget);
    expect(find.text('8,75 km an 2 Tagen'), findsOneWidget);
    expect(find.text('5,5 km'), findsWidgets);
    final january = find.bySemanticsLabel('1. Januar: 5,5 km');
    await tester.tap(january);
    await tester.pumpAndSettle();
    // It has scrolled there.
    await tester.tap(find.text('Zeitachse'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1.1.'), findsWidgets);
  });

  appTest('two metrics share one chart, few days bring a warning', (
    tester,
  ) async {
    await activities();
    Future<void> days(int from, int to) async {
      for (var i = from; i <= to; i++) {
        final day = addDays(today, -i);
        await entry(
          'bed',
          day,
          at(day, 1),
          at(day, 6),
          'time',
          3600.0 * (5 + i % 4),
        );
        await entry(
          'run',
          day,
          at(day, 17),
          at(day, 18),
          'distance',
          1000.0 * (3 + i % 4),
        );
      }
    }

    await days(1, 4);
    await open(tester, StatsTab.pairing);
    for (final (hint, id) in [
      ('Wenn das steigt …', 0),
      ('… was macht dann das?', 1),
    ]) {
      await tester.tap(find.text(hint));
      await tester.pumpAndSettle();
      final chip = id == 0
          ? find.widgetWithText(ActionChip, 'Zeit').at(1)
          : find.widgetWithText(ActionChip, 'Distanz');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    expect(find.text('Schlaf · Zeit'), findsOneWidget);
    expect(find.text('Laufen · Distanz'), findsOneWidget);
    expect(
      find.textContaining('Nur 4 Tage mit beiden Werten.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.warning_amber), findsOneWidget);
    expect(tester.widget<ScatterChart>(find.byType(ScatterChart)).line, isNull);

    await days(5, 16);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.warning_amber), findsNothing);
    expect(
      find.text(
        'Starker Zusammenhang: Je mehr Schlaf · Zeit, desto mehr Laufen · '
        'Distanz.',
      ),
      findsOneWidget,
    );
    final chart = tester.widget<ScatterChart>(find.byType(ScatterChart));
    expect(chart.points, hasLength(16));
    expect(find.textContaining('16 Tage · r = 1,00'), findsOneWidget);
  });

  appTest('tasks are counted and narrowed down', (tester) async {
    await store.write([
      const TaskListsCompanion(id: Value('l'), name: Value('Haus')),
      for (final (id, due) in [
        ('Fegen', today),
        ('Wischen', addDays(today, -3)),
        ('Lüften', null),
      ])
        TasksCompanion(
          id: Value(id),
          title: Value(id),
          status: const Value(Status.done),
          due: Value(due),
          closedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      const ListEntriesCompanion(
        id: Value('Fegen:l'),
        taskId: Value('Fegen'),
        listId: Value('l'),
      ),
    ]);
    await open(tester, StatsTab.tasks);
    expect(find.widgetWithText(InkWell, 'Erledigt'), findsOneWidget);
    expect(find.text('50 %'), findsOneWidget);
    final chart = tester.widget<HistoryChart>(find.byType(HistoryChart));
    expect(chart.values.last, 3);
    await tester.tap(find.text('Pünktlich'));
    await tester.pumpAndSettle();
    final list = find.text('Haus');
    await tester.scrollUntilVisible(
      list,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(list);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Fegen'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Wischen'), findsNothing);
  });

  appTest('the keyboard stays open while a query is written', (tester) async {
    await open(tester, StatsTab.queries);
    for (final start in ['Neue Abfrage', 'Offene Tasks mit altem Plan']) {
      await tester.tap(find.text(start));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pump();
      final state = tester.state(find.byType(EditableText));
      bool focused() => tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode
          .hasFocus;
      tester.view.viewInsets = const FakeViewPadding(bottom: 350);
      await tester.pumpAndSettle();
      expect(focused(), isTrue);
      await tester.enterText(find.byType(TextField), 'SELECT 1 AS one');
      await tester.tap(find.text('Ausführen'));
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(focused(), isFalse, reason: 'it would hide the result');
      expect(find.text('1 Zeile'), findsOneWidget);
      expect(tester.state(find.byType(EditableText)), same(state));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verwerfen'));
      await tester.pumpAndSettle();
    }
  });

  appTest('a query is written, drawn and saved', (tester) async {
    await store.write([
      const TasksCompanion(id: Value('t'), title: Value('Müll')),
    ]);
    await open(tester, StatsTab.queries);
    await tester.tap(find.text('Neue Abfrage'));
    await tester.pumpAndSettle();
    final editor = find.byType(TextField);
    await tester.enterText(editor, 'DELETE FROM tasks');
    await tester.tap(find.text('Ausführen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nur lesende Abfragen'), findsOneWidget);

    await tester.enterText(editor, 'SELECT title, 7 AS n FROM tasks');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('1 Zeile'), findsOneWidget);
    expect(find.text('Müll'), findsOneWidget);
    await tester.tap(find.text('Säulen'));
    await tester.pumpAndSettle();
    expect(find.text('Müll: 7'), findsOneWidget);

    // Leaving asks what to do with it.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Abfrage speichern?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Speichern'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Meine');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(QueryPage), findsNothing);
    await tester.tap(find.text('Meine'));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryChart), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Meine'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Meine'), findsNothing);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(find.text('Meine'), findsOneWidget);
  });
}
