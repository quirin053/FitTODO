import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/match.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/sharing.dart';
import '../data/queries.dart';
import '../data/quick_tasks.dart';
import '../data/routines.dart';
import '../data/sync_runner.dart';
import '../data/tracking.dart';
import 'activities_page.dart';
import 'activity_page.dart';
import '../platform/system.dart';
import 'codes.dart';
import 'common.dart';
import 'icons.dart';
import 'lists_page.dart';
import 'profiles.dart';
import 'queries_page.dart';
import 'quick_add.dart';
import 'rewards_page.dart';
import 'routine_page.dart';
import 'search_page.dart';
import 'settings_page.dart';
import 'shell.dart';
import 'space_stats_page.dart';
import 'stats_page.dart';
import 'task_menu.dart';
import 'task_tile.dart';
import 'task_view.dart';
import 'templates_page.dart';
import 'tracking_sheet.dart';
import 'training_page.dart';

/// Back to one of the main areas.
void showArea(BuildContext context, WidgetRef ref, int i) {
  Navigator.popUntil(context, (r) => r.isFirst);
  ref.read(areaProvider.notifier).show(i);
}

/// Back to "Heute" with the cursor in the input line.
void startTask(BuildContext context, WidgetRef ref) {
  Navigator.popUntil(context, (r) => r.isFirst);
  ref.read(quickAddRequests.notifier).send();
}

void openSearch(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const SearchPage()),
);

/// Everything that can be started or opened by its name. [context] and [ref]
/// have to outlive the palette.
List<Command> _commands(BuildContext context, WidgetRef ref) {
  final tree = ref.read(hereProvider), today = ref.read(todayProvider);
  final profile = ref.read(profileProvider);
  final sessions = ref.read(sessionsProvider).value ?? <Session>[];
  void push(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  Command view(TaskView v, String hint) =>
      Command(v.icon, v.title, () => push(TaskViewPage(v)), hint: hint);
  return [
    for (final s in sessions)
      Command(
        Icons.timer_outlined,
        ref.read(trackingActions).titleOf(s),
        () => openSession(context, s),
        hint: s.running ? 'Läuft gerade' : 'Pausiert',
      ),
    Command(
      Icons.add,
      'Neuer Task',
      () => startTask(context, ref),
      keys: 'Strg+N',
    ),
    Command(
      Icons.search,
      'Suchen und filtern',
      () => openSearch(context),
      keys: 'Strg+F',
    ),
    for (final (i, (title, _, icon, _)) in Shell.areas.indexed)
      Command(
        icon,
        title,
        () => showArea(context, ref, i),
        hint: 'Bereich',
        keys: 'Strg+${i + 1}',
      ),
    for (final v in [
      TaskView.upcoming,
      TaskView.all,
      TaskView.unassigned,
      TaskView.closed,
    ])
      view(v, 'Ansicht'),
    Command(
      Icons.copy_all_outlined,
      'Vorlagen',
      () => push(const TemplatesPage()),
    ),
    if (isAndroid)
      Command(
        Icons.qr_code_scanner,
        'Code scannen',
        () => openScanner(context),
      ),
    for (final t in StatsTab.values)
      Command(
        t.icon,
        t.title,
        () => openStats(context, tab: t),
        hint: 'Auswertung',
      ),
    for (final s in ref.read(spacesProvider).values)
      Command(
        Icons.group_outlined,
        s.name,
        () => openSpaceStats(context, s.id),
        hint: 'Statistik je Person',
      ),
    for (final q in ref.read(queriesProvider).value ?? <SavedQuery>[])
      Command(
        Icons.terminal,
        q.name,
        () => openQuery(context, q),
        hint: 'SQL-Abfrage',
      ),
    Command(Icons.playlist_add, 'Neue Liste …', () => newList(context, ref)),
    Command(Icons.bolt, 'Neue Activity …', () => newActivity(context)),
    Command(Icons.loop, 'Neue Routine …', () => newRoutine(context)),
    Command(Icons.redeem, 'Neuer Reward …', () => editReward(context, ref)),
    for (final (kind, title) in [
      (AccountKind.skill, 'Neuer Skill …'),
      (AccountKind.currency, 'Neue Währung …'),
    ])
      Command(Icons.star_outline, title, () => addAccount(context, ref, kind)),
    if (ref.read(syncProvider).folder != null)
      Command(
        Icons.sync,
        'Jetzt abgleichen',
        ref.read(syncProvider.notifier).run,
      ),
    ...settingsCommands(context, ref),
    for (final p in tree.profiles)
      if (p.id != profile)
        Command(
          appIcons[p.icon] ?? Icons.person_outline,
          'Zu „${p.name}“ wechseln',
          () => showProfile(ref, p.id),
          hint: 'Profil',
        ),
    for (final v in ref.read(viewsProvider).value ?? <SavedView>[])
      if (tree.home(v.profile) == profile) view(TaskView.saved(v), 'Ansicht'),
    for (final l in tree.lists) view(TaskView.list(l), 'Liste'),
    for (final a in ref.read(ownActivitiesProvider))
      if (!a.archived) ...[
        Command(
          Icons.play_arrow,
          '${a.name} tracken',
          () => showTracking(context, activityId: a.id),
          hint: 'Activity',
        ),
        Command(
          appIcons[a.icon] ?? Icons.bolt,
          a.name,
          () => push(ActivityPage(a.id)),
          hint: 'Activity',
        ),
        Command(
          Icons.edit_calendar_outlined,
          '${a.name} nachtragen …',
          () => editEntry(context, ref, activityId: a.id),
          hint: 'Activity',
        ),
      ],
    for (final r in ref.read(ownRoutinesProvider)) ...[
      Command(
        Icons.play_arrow,
        '${r.name} starten',
        () => startRoutine(context, ref, r),
        hint: 'Routine',
      ),
      Command(
        appIcons[r.icon] ?? Icons.loop,
        r.name,
        () => openRoutine(context, r.id),
        hint: 'Routine',
      ),
    ],
    for (final t in tree.templates) ...[
      Command(
        Icons.play_arrow,
        '${t.name} auslösen',
        () => trigger(context, ref, t),
        hint: 'Vorlage',
        menu: () => showTaskMenu(context, ref, t),
      ),
      Command(
        Icons.copy_all_outlined,
        t.name,
        () => openTask(context, t.id),
        hint: 'Vorlage',
        menu: () => showTaskMenu(context, ref, t),
      ),
    ],
    for (final t in tree.tasks)
      if (t.status == Status.open)
        Command(
          Icons.circle_outlined,
          t.title,
          () => openTask(context, t.id),
          hint: [
            'Task',
            ?tree.parentOf(t)?.title,
            if (t.due case final due?) 'fällig ${whenLabel(due, today)}',
          ].join(' · '),
          menu: () => showTaskMenu(context, ref, t),
        ),
  ];
}

/// Whether the palette is open.
bool _open = false;

/// Finds everything by its name, or closes again.
Future<void> showPalette(BuildContext context, WidgetRef ref) async {
  if (_open) return Navigator.pop(context);
  _open = true;
  final all = _commands(context, ref);
  final chosen = await showDialog<VoidCallback>(
    context: context,
    builder: (_) => _Palette(
      all,
      (text) => _create(context, ref, text),
      (text) => ref.read(quickLines).entryIn(text) != null,
    ),
  ).whenComplete(() => _open = false);
  chosen?.call();
}

Future<void> _create(BuildContext context, WidgetRef ref, String text) async {
  final added = await ref.read(quickLines).add(text);
  if (added != null && context.mounted) {
    showUndo(context, added.label, added.change);
  }
}

/// Closes with what should be done.
class _Palette extends StatefulWidget {
  const _Palette(this.all, this.create, this.isEntry);

  final List<Command> all;
  final void Function(String text) create;
  final bool Function(String text) isEntry;

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  static const _height = 56.0;

  final _text = TextEditingController(), _scroll = ScrollController();
  late final _focus = FocusNode(onKeyEvent: _key);
  late var _found = widget.all;
  var _at = 0;

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search(String text) {
    final ranks = <Command, int>{
      for (final c in widget.all)
        c:
            ?matchRank(text, c.title) ??
            // "liste büro" finds less precisely.
            (matchRank(text, '${c.title} ${c.hint}') == null ? null : 3),
    };
    setState(() {
      _at = 0;
      _found = [
        for (var rank = 0; rank <= 3; rank++)
          for (final MapEntry(:key, :value) in ranks.entries)
            if (value == rank) key,
        if (text.trim().isNotEmpty)
          Command(
            Icons.add_task,
            '${widget.isEntry(text) ? 'Eintragen' : 'Task anlegen'}: '
            '${text.trim()}',
            () => widget.create(text),
            hint: 'Mit Kurzsyntax',
          ),
      ];
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _move(int by) {
    setState(() => _at = (_at + by) % _found.length);
    // Just far enough to see it.
    final p = _scroll.position, top = _at * _height;
    final bottom = top + _height - p.viewportDimension;
    _scroll.jumpTo(min(top, max(bottom, p.pixels)));
  }

  void _choose(Command c, {bool menu = false}) =>
      Navigator.pop(context, menu ? c.menu ?? c.run : c.run);

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent || _found.isEmpty) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1);
      case LogicalKeyboardKey.arrowUp:
        _move(-1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when e is KeyDownEvent:
        _choose(_found[_at], menu: HardwareKeyboard.instance.isShiftPressed);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Dialog(
    alignment: Alignment.topCenter,
    clipBehavior: Clip.antiAlias,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640, maxHeight: 480),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _text,
            focusNode: _focus,
            autofocus: true,
            onChanged: _search,
            onSubmitted: (_) => _found.isEmpty ? null : _choose(_found[_at]),
            decoration: const InputDecoration(
              hintText: 'Aktion, Liste, Activity oder Task',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          Flexible(
            child: ListView.builder(
              controller: _scroll,
              shrinkWrap: true,
              itemExtent: _height,
              itemCount: _found.length,
              itemBuilder: (_, i) {
                final c = _found[i];
                return HoldAction(
                  c.menu == null ? null : () => _choose(c, menu: true),
                  (menu) => ListTile(
                    dense: true,
                    selected: i == _at,
                    selectedTileColor: Theme.of(context)
                        .colorScheme
                        .secondaryContainer,
                    leading: Icon(c.icon),
                    title: Text(
                      c.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: c.hint.isEmpty
                        ? null
                        : Text(
                            c.hint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: c.keys.isEmpty ? null : Text(c.keys),
                    onTap: () => _choose(c),
                    onLongPress: menu,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
