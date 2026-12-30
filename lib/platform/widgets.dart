import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme;
import 'package:quick_actions/quick_actions.dart';

import '../core/period.dart';
import '../core/units.dart';
import '../data/db.dart';
import '../data/goals.dart';
import '../data/providers.dart';
import '../data/tracking.dart';
import '../data/tree.dart';
import '../ui/task_view.dart';
import '../ui/theme.dart';

final homeWidgets = Provider(HomeWidgets.new);

/// Fills the widgets of the home screen and the shortcuts of the app icon. The
/// widgets read what is stored here, see ChosenWidget.kt: under "choices" what
/// each kind can show, and under "data.…" what somebody has chosen.
class HomeWidgets {
  HomeWidgets(this.ref);
  final Ref ref;

  Db get _db => ref.read(storeProvider).db;
  int get _now => DateTime.now().millisecondsSinceEpoch;

  static const _kinds = {
    'TodayWidget': 'view',
    'ListWidget': 'view',
    'GoalWidget': 'goal',
    'ActivityWidget': 'activity',
  };

  /// What this run of the app has stored.
  final _stored = <String, String>{};
  String? _shortcuts;

  Future<void> run() async {
    await _save('choices', jsonEncode(await choices()));
    final chosen = <String, Set<String>>{
      for (final kind in _kinds.keys)
        kind: {if (kind == 'TodayWidget') 'today'},
    };
    for (final w in await HomeWidget.getInstalledWidgets()) {
      final kind = w.androidClassName?.split('.').last;
      final choice = await HomeWidget.getWidgetData<String>(
        'widget.${w.androidWidgetId}',
      );
      if (choice != null) chosen[kind]?.add(choice);
    }
    for (final MapEntry(key: kind, value: choices) in chosen.entries) {
      var changed = false;
      for (final choice in choices) {
        final content = await this.content(_kinds[kind]!, choice);
        final data = jsonEncode(content ?? {'gone': true});
        changed = await _save('data.${_kinds[kind]}.$choice', data) || changed;
      }
      if (changed) {
        await HomeWidget.updateWidget(
          qualifiedAndroidName: 'app.fittodo.$kind',
        );
      }
    }
    // Android limits how often an app does this in the background.
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == AppLifecycleState.resumed) await _updateShortcuts();
  }

  Future<bool> _save(String key, String data) async {
    if (_stored[key] == data) return false;
    _stored[key] = data;
    await HomeWidget.saveWidgetData(key, data);
    return true;
  }

  Future<List<Goal>> _goals() =>
      (_db.select(_db.goals)..where((g) => g.deleted.not())).get();

  List<Activity> get _activities => [
    for (final a in ref.read(activitiesProvider).value ?? <Activity>[])
      if (!a.archived) a,
  ];

  /// Null if its activity is gone or archived.
  String? _nameOf(Goal g) =>
      g.isWide || _activities.any((a) => a.id == g.activityId)
      ? ref.read(goalNamesProvider).of(g)
      : null;

  /// Per kind the ids with their names.
  Future<Map<String, List<List<String>>>> choices() async {
    final tree = ref.read(treeProvider);
    final several = tree.profiles.length > 1;
    String named(String name, String profile) => !several
        ? name
        : '$name (${tree.profiles.firstWhere((p) => p.id == tree.home(profile), orElse: () => tree.profiles.first).name})';
    final activities = {for (final a in _activities) a.id: a.name};
    return {
      'view': [
        for (final v in TaskView.fixed)
          if (v.open != false) [v.id, v.title],
        for (final v in await _saved())
          ['saved:${v.id}', named(v.name, v.profile)],
        for (final l in tree.lists) ['list:${l.id}', named(l.name, l.profile)],
      ],
      'goal': [
        for (final g in await _goals())
          if ((_nameOf(g), ref.read(goalMeasureProvider(g))) case (
            final name?,
            final m?,
          ))
            [
              g.id,
              '${named(name, g.profile)}: '
                  '${g.counts == GoalCount.value ? '${m.name} ' : ''}'
                  '${g.wanted(m)}',
            ],
      ],
      'activity': [
        for (final MapEntry(:key, :value) in activities.entries) [key, value],
      ],
    };
  }

  Future<List<SavedView>> _saved() =>
      (_db.select(_db.views)..where((v) => v.deleted.not())).get();

  /// What the widget needs to draw [choice], null if it is gone.
  Future<Map<String, Object?>?> content(String kind, String choice) =>
      switch (kind) {
        'view' => _view(choice),
        'goal' => _goal(choice),
        _ => _activity(choice),
      };

  Future<Map<String, Object?>?> _view(String id) async {
    final all = ref.read(treeProvider), saved = await _saved();
    final view = TaskView.find(id, all, saved);
    if (view == null) return null;
    // Lists and saved views show their own profile.
    final profile = [
      for (final l in all.lists)
        if (id == 'list:${l.id}') l.profile,
      for (final v in saved)
        if (id == 'saved:${v.id}') v.profile,
    ].firstOrNull;
    final tree = profile == null
        ? ref.read(hereProvider)
        : all.within(all.home(profile));
    final options = ViewOptions.decode(
      ref.read(viewOptionsProvider(id)),
      view.sort,
    );
    final tasks = view.select(tree, options)
      ..sort(tree.comparator(options.sort, view.listId));
    const scheme = ColorScheme.light();
    return {
      'title': view.title,
      'count': tasks.length,
      'tasks': [
        for (final t in tasks.take(50))
          {
            'id': t.id,
            'title': t.title,
            'color': urgencyColor(tree.urgencyOf(t), scheme).toARGB32(),
          },
      ],
    };
  }

  Future<Map<String, Object?>?> _goal(String id) async {
    final g = (await _goals()).where((g) => g.id == id).firstOrNull;
    if (g == null) return null;
    final m = ref.read(goalMeasureProvider(g)), name = _nameOf(g);
    if (m == null || name == null) return null;
    final p = g.progress(
      m.metric.aggregation,
      await daysOf(_db, g.counted).get(),
      ref.read(todayProvider),
      ref.read(treeProvider).restsOf(ref.read(goalNamesProvider).profilesOf(g)),
    );
    return {
      // Empty for several, a tap then opens the area.
      'activity': g.activityId,
      'title': name,
      'text': g.describe(m, p.value),
      'percent': (g.shareOf(p.value) * 100).round(),
      'state': g.bounds.exceeded(p.value)
          ? 'exceeded'
          : g.isMet(m, p.value)
          ? 'met'
          : '',
      'streak': g.streakLabel(p.streak),
    };
  }

  Future<Map<String, Object?>?> _activity(String id) async {
    final activity = _activities.where((a) => a.id == id).firstOrNull;
    if (activity == null) return null;
    final tracking = ref.read(trackingActions);
    final measures = ref.read(measuresProvider)[id] ?? const <Measure>[];
    final session = tracking.latestOf(id);
    final result = <String, Object?>{'id': id, 'title': activity.name};

    if (measures.any((m) => m.isTime)) {
      result['button'] = session?.running ?? false ? 'pause' : 'start';
    } else if (tracking.counterIn(id) case final m?) {
      result['button'] = 'count';
      result['step'] = '+${formatNumber(m.steps.first)}';
    }
    if (session != null) {
      final counted = describeSets([
        ...session.doneSets,
        if (session.doneSets.isEmpty || tracking.hasOpenSet(session))
          session.values,
      ], measures);
      final timer = session.mode == TimeMode.timer && session.target != null;
      if (session.running) {
        final zero = session.runningSince! - session.collected;
        result['clock'] = timer
            ? zero + (session.target! * 1000).round()
            : zero;
        result['down'] = timer;
      }
      return {
        ...result,
        'session': session.id,
        'text': [
          if (!session.running && session.collected > 0)
            'Pausiert bei ${formatDuration(session.counted(_now))}',
          if (counted.isNotEmpty) counted,
        ].join(' · '),
      };
    }
    final today = ref.read(todayProvider);
    final values = <String>[];
    for (final m in measures) {
      final days = await daysOf(_db, valuesOf(id, m.id)).get();
      final own = [
        for (final (day, v) in days)
          if (day == today) v,
      ];
      if (own.isNotEmpty) values.add(m.show(m.metric.aggregation.of(own)));
    }
    return {
      ...result,
      'text': values.isEmpty
          ? 'Heute noch nichts'
          : 'Heute ${values.join(' · ')}',
    };
  }

  /// A new task, the scanner, and what was tracked by hand last.
  Future<void> _updateShortcuts() async {
    final names = {for (final a in _activities) a.id: a.name};
    final last = await _db
        .customSelect(
          'SELECT activity_id id FROM entries '
          "WHERE deleted = 0 AND source = '' AND activity_id IS NOT NULL "
          'GROUP BY activity_id ORDER BY MAX(started_at) DESC LIMIT 20',
        )
        .map((r) => r.read<String>('id'))
        .get();
    final shown = {...last, ...names.keys}.where(names.containsKey).take(3);
    final items = {
      'add': 'Neuer Task',
      'scan': 'Code scannen',
      for (final id in shown) 'track:$id': names[id]!,
    };
    if (_shortcuts == '$items') return;
    _shortcuts = '$items';
    await const QuickActions().setShortcutItems([
      for (final MapEntry(:key, :value) in items.entries)
        ShortcutItem(
          type: key,
          localizedTitle: value,
          icon: switch (key) {
            'add' || 'scan' => 'shortcut_$key',
            _ => 'shortcut_track',
          },
        ),
    ]);
  }
}
