import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:fittodo/data/db.dart';
import 'package:fittodo/ui/diagnosis_page.dart';
import 'package:fittodo/ui/task_tile.dart';
import 'package:fittodo/ui/tracking_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ui_helpers.dart';

void main() {
  Future<List<Task>> tasks() => store.db.select(store.db.tasks).get();

  Future<void> addRun() => store.write([
    const ActivitiesCompanion(id: Value('run'), name: Value('Laufen')),
    for (final m in ['time', 'distance'])
      ActivityMetricsCompanion(
        id: Value('run:$m'),
        activityId: const Value('run'),
        metricId: Value(m),
      ),
  ]);

  appTest('an activity with amounts becomes a task with targets', (
    tester,
  ) async {
    await addRun();
    await tester.pumpAndSettle();
    final field = find.byType(TextField).last;
    await tester.tap(field);
    await tester.enterText(field, 'Lau');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'Laufen'));
    await tester.pumpAndSettle();
    await quickAdd(tester, 'Laufen 30min 5km');
    final task = (await tasks()).single;
    expect(task.title, 'Laufen');
    final targets = await store.db.select(store.db.targets).get();
    expect(
      {for (final t in targets) t.metricId: t.value},
      {'time': 1800, 'distance': 5000},
    );
    expect(find.text('Laufen 30 min'), findsOneWidget);
    expect(find.text('Laufen 5 km'), findsOneWidget);
  });

  appTest('pasted lines become tasks, one undo takes all back', (tester) async {
    await tester.enterText(
      find.byType(TextField).last,
      '- Milch\n- [ ] Brot p1\n\n3. Eier',
    );
    await tester.pumpAndSettle();
    expect({for (final t in await tasks()) t.title}, {'Milch', 'Brot', 'Eier'});
    expect(find.text('3 Tasks angelegt'), findsOneWidget);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect((await tasks()).every((t) => t.deleted), isTrue);
  });

  appTest('a search becomes a view', (tester) async {
    await store.write([
      const TasksCompanion(
        id: Value('a'),
        title: Value('Einkaufen'),
        notes: Value('Milch und Brot'),
        priority: Value(3),
      ),
      const TasksCompanion(id: Value('b'), title: Value('Milchglas putzen')),
      const TasksCompanion(id: Value('c'), title: Value('Lesen')),
    ]);
    await tester.tap(find.byTooltip('Suchen'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'milch');
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsOneWidget);
    expect(find.text('Milchglas putzen'), findsOneWidget);
    expect(find.text('Lesen'), findsNothing);

    await tester.tap(find.text('Priorität'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoch').last);
    await tester.pumpAndSettle();
    expect(find.text('Milchglas putzen'), findsNothing);
    await tester.tap(find.byTooltip('Als Ansicht speichern'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Wichtige Milch');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Einkaufen'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wichtige Milch'));
    await tester.pumpAndSettle();
    expect(find.text('Einkaufen'), findsOneWidget);
    expect(find.text('Lesen'), findsNothing);
  });

  appTest('Markdown is formatted while typing', (tester) async {
    await quickAdd(tester, 'Einkaufen');
    await tester.tap(find.text('Einkaufen'));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextField, 'Beschreibung (Markdown)');
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'Viel **Milch**');
    await tester.pumpAndSettle();
    final text = tester
        .widget<EditableText>(
          find.descendant(
            of: find.widgetWithText(TextField, 'Viel **Milch**'),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .buildTextSpan(
          context: tester.element(find.byType(EditableText).first),
          withComposing: false,
        );
    expect(text.toPlainText(), 'Viel **Milch**');
    Iterable<String> bold(InlineSpan s) sync* {
      if (s.style?.fontWeight == FontWeight.bold) yield s.toPlainText();
      for (final c in (s as TextSpan).children ?? const <InlineSpan>[]) {
        yield* bold(c);
      }
    }

    expect(bold(text), ['Milch']);

    await tester.tap(find.byTooltip('Checkliste'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect((await tasks()).single.notes, '- [ ] Viel **Milch**');

    // Closing the keyboard is enough to leave the source.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(find.byTooltip('Checkliste'), findsOneWidget);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(find.byTooltip('Checkliste'), findsNothing);
    await tester.tap(find.byIcon(Icons.check_box_outline_blank));
    await tester.pumpAndSettle();
    expect((await tasks()).single.notes, '- [x] Viel **Milch**');
    expect(find.byIcon(Icons.check_box), findsOneWidget);
  });

  appTest('several tasks are completed at once', (tester) async {
    for (final t in ['Eins', 'Zwei', 'Drei']) {
      await quickAdd(tester, t);
    }
    await tester.longPress(find.text('Eins'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mehrere auswählen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zwei'));
    await tester.pumpAndSettle();
    expect(find.text('2 ausgewählt'), findsOneWidget);
    await tester.tap(find.byTooltip('Erledigen'));
    await tester.pumpAndSettle();
    expect(find.text('Eins'), findsNothing);
    expect(find.text('Drei'), findsOneWidget);
    expect(find.textContaining('Erledigt: 2'), findsOneWidget);
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();
    expect(find.text('Zwei'), findsOneWidget);
  });

  appTest('swipes and fields can be chosen', (tester) async {
    await quickAdd(tester, 'Putzen !morgen');
    await store.write([
      const SettingsCompanion(id: Value('swipeRight'), value: Value('delete')),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Morgen'), findsOneWidget);
    await tester.tap(find.byTooltip('Ansicht anpassen'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Fällig'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Kompakt'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Morgen'), findsNothing);
    await tester.drag(find.text('Putzen').first, const Offset(300, 0));
    await tester.pumpAndSettle();
    expect((await tasks()).single.deleted, isTrue);
  });

  final sensor = StreamController<bool>.broadcast();
  tearDownAll(sensor.close);

  appTest('the proximity sensor counts push-ups', (tester) async {
    await store.write([
      const ActivitiesCompanion(id: Value('push'), name: Value('Liegestütze')),
      const ActivityMetricsCompanion(
        id: Value('push:reps'),
        activityId: Value('push'),
        metricId: Value('reps'),
      ),
    ]);
    await tester.pumpAndSettle();
    showTracking(
      tester.element(find.byType(NavigationBar)),
      activityId: 'push',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Per Sensor zählen'));
    await tester.pumpAndSettle();
    sensor.add(false);
    await tester.pumpAndSettle();
    sensor.add(true);
    await tester.pumpAndSettle();
    expect(find.text('1 Wdh.'), findsOneWidget);
    await tester.tap(find.byTooltip('Zählen per Sensor beenden'));
    await tester.pumpAndSettle();
    expect(sensor.hasListener, isFalse);
  }, overrides: [proximityProvider.overrideWith((_) => sensor.stream)]);

  appTest('a place becomes a trigger of a template', (tester) async {
    await store.write([
      const TasksCompanion(
        id: Value('t'),
        title: Value('Müll'),
        isTemplate: Value(true),
      ),
      const PlacesCompanion(id: Value('home'), name: Value('Zuhause')),
    ]);
    await tester.pumpAndSettle();
    openTask(tester.element(find.byType(NavigationBar)), 't');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ort als Auslöser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ort als Auslöser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verlassen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expect(find.text('Zuhause verlassen'), findsOneWidget);

    Navigator.of(tester.element(find.text('Zuhause verlassen')))
        .push<void>(MaterialPageRoute(builder: (_) => const DiagnosisPage()))
        .ignore();
    await tester.pumpAndSettle();
    expect(find.text('Auf diesem Gerät nicht angemeldet'), findsOneWidget);
  });

  appTest('a task reminds at a place', (tester) async {
    await store.write([
      const TasksCompanion(id: Value('t'), title: Value('Batterien')),
      const PlacesCompanion(id: Value('shop'), name: Value('Markt')),
    ]);
    await tester.pumpAndSettle();
    openTask(tester.element(find.byType(NavigationBar)), 't');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ort'));
    await tester.pumpAndSettle();
    expect(find.text('Am Ort erinnern'), findsOneWidget);
    await tester.tap(find.text('Verweilen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 min'));
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    final chip = find.widgetWithText(InputChip, '5 min bei Markt');
    expect(chip, findsOneWidget);
    await tester.tap(
      find.descendant(of: chip, matching: find.byIcon(Icons.clear)),
    );
    await tester.pumpAndSettle();
    expect(chip, findsNothing);
    expect(find.text('Ort entfernt'), findsOneWidget);
  });

  appTest('the tracking window can be rearranged', (tester) async {
    await addRun();
    await store.write([
      const SettingsCompanion(
        id: Value('tracking'),
        value: Value('1.4,others,clock,-mode,-steps'),
      ),
    ]);
    await tester.pumpAndSettle();
    showTracking(tester.element(find.byType(NavigationBar)), activityId: 'run');
    await tester.pumpAndSettle();
    expect(find.text('Stoppuhr'), findsNothing);
    expect(find.text('+5'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Distanz')).dy,
      lessThan(tester.getTopLeft(find.text('0:00')).dy),
    );
    await tester.tap(find.byTooltip('Fenster anpassen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stoppuhr oder Timer'));
    await tester.pumpAndSettle();
    expect(find.text('Stoppuhr'), findsOneWidget);
  });
}
