import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:fittodo/core/dates.dart';
import 'package:fittodo/data/db.dart';
import 'package:fittodo/data/tracking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<void> learn() => store.write([
    const ActivitiesCompanion(id: Value('a'), name: Value('Lernen')),
    const ActivityMetricsCompanion(
      id: Value('a:time'),
      activityId: Value('a'),
      metricId: Value('time'),
    ),
    for (final (id, name) in [('m', 'Mathe'), ('d', 'Deutsch')])
      TagsCompanion(id: Value(id), name: Value(name)),
    const TaggingsCompanion(
      id: Value('a:m'),
      owner: Value('a'),
      tagId: Value('m'),
    ),
  ]);

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  appTest('a tag is created on a task and shown in the list', (tester) async {
    await quickAdd(tester, 'Blatt 3');
    await tap(tester, find.text('Blatt 3').first);
    await tap(tester, find.widgetWithText(ActionChip, 'Tags'));
    await tester.enterText(find.byType(TextField).last, 'Mathe');
    await tap(tester, find.text('Übernehmen'));
    expect(find.widgetWithText(InputChip, 'Mathe'), findsOneWidget);

    // A long press changes the tag itself.
    await tester.longPress(find.widgetWithText(InputChip, 'Mathe'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Analysis');
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Tag ändern'))).pop();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Analysis'), findsOneWidget);
    Navigator.of(tester.element(find.text('Subtasks'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Analysis'), findsOneWidget);
  });

  appTest('quick taps all count for one session', (tester) async {
    await learn();
    await store.write([
      const ActivityMetricsCompanion(
        id: Value('a:reps'),
        activityId: Value('a'),
        metricId: Value('reps'),
        steps: Value('7'),
      ),
    ]);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Activities'));
    await tap(tester, find.byTooltip('Tracken'));
    // Without waiting for the database in between.
    final start = tester.getCenter(find.text('Start'));
    await tester.tap(find.text('+7'));
    await tester.tap(find.text('+7'));
    await tester.tap(find.text('Start'));
    await tester.tap(find.text('+7'));
    await tester.pump(const Duration(milliseconds: 500));
    final session = await store.db.select(store.db.sessions).getSingle();
    expect(session.running, true);
    expect(session.values, {'reps': 21});
    // The bar on top waits, so that nothing moves under the finger.
    expect(tester.getCenter(find.text('Pause')), start);
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.pause), findsOneWidget);
    await store.db.delete(store.db.sessions).go();
  });

  appTest('tracking offers the tags of the activity', (tester) async {
    await learn();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Activities'));
    await tap(tester, find.byTooltip('Tracken'));
    expect(find.widgetWithText(InputChip, 'Deutsch'), findsNothing);
    await tap(tester, find.widgetWithText(InputChip, 'Mathe'));
    await tap(tester, find.text('+10'));

    // Another one is remembered for next time.
    await tap(tester, find.widgetWithText(ActionChip, 'Tags'));
    await tap(tester, find.widgetWithText(InputChip, 'Deutsch').last);
    await tap(tester, find.text('Übernehmen'));
    await tap(tester, find.widgetWithText(InputChip, 'Mathe'));
    await tap(tester, find.text('Speichern'));

    final db = store.db;
    final entry = await db.select(db.entries).getSingle();
    final all = await (db.select(
      db.taggings,
    )..where((t) => t.deleted.not())).get();
    expect({for (final t in all) t.id}, {'a:m', 'a:d', '${entry.id}:d'});
  });

  appTest('the history is broken down by tags', (tester) async {
    await learn();
    final today = dayOf(DateTime.now());
    await store.write([
      for (final (id, minutes, tag) in [
        ('e1', 60, 'm'),
        ('e2', 30, 'd'),
        ('e3', 30, null),
      ]) ...[
        EntriesCompanion(
          id: Value(id),
          activityId: const Value('a'),
          day: Value(today),
          startedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
        EntryValuesCompanion(
          id: Value('$id:time:0'),
          entryId: Value(id),
          metricId: const Value('time'),
          value: Value(minutes * 60),
        ),
        if (tag != null)
          TaggingsCompanion(
            id: Value('$id:$tag'),
            owner: Value(id),
            tagId: Value(tag),
          ),
      ],
    ]);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Activities'));
    await tap(tester, find.text('Lernen'));
    await tester.scrollUntilVisible(
      find.text('Ohne Tags'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('1:00:00 h · 50 %'), findsOneWidget);
    expect(find.text('30:00 min · 25 %'), findsNWidgets(2));
    expect(find.text('2:00:00 h'), findsOneWidget);

    // A tap shows one of them alone.
    await tap(tester, find.text('30:00 min · 25 %').first);
    expect(find.text('2:00:00 h'), findsNothing);
    expect(find.text('30:00 min'), findsWidgets);
    expect(find.text('1:00:00 h · 50 %'), findsOneWidget);
  });
}
