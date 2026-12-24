import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'activities_page.dart';
import 'lists_page.dart';
import 'quick_add.dart';
import 'rewards_page.dart';
import 'selection.dart';
import 'settings_page.dart';
import 'task_view.dart';

/// Bottom navigation on phones, side navigation on wide windows.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  var _index = 0;

  static final _tabs = [
    ('Heute', Icons.today_outlined, Icons.today, TaskViewPage(TaskView.today)),
    ('Listen', Icons.folder_outlined, Icons.folder, const ListsPage()),
    ('Activities', Icons.bolt_outlined, Icons.bolt, const ActivitiesPage()),
    ('Belohnung', Icons.redeem_outlined, Icons.redeem, const RewardsPage()),
    ('Mehr', Icons.tune_outlined, Icons.tune, const SettingsPage()),
  ];

  void _select(int i) {
    ref.read(selectionProvider.notifier).clear();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(quickAddRequests, (_, _) => _select(0));
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final page = IndexedStack(
      index: _index,
      children: [for (final t in _tabs) t.$4],
    );
    return Scaffold(
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: _index,
                    onDestinationSelected: _select,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final (label, icon, selected, _) in _tabs)
                        NavigationRailDestination(
                          icon: Icon(icon),
                          selectedIcon: Icon(selected),
                          label: Text(label),
                        ),
                    ],
                  ),
                  Expanded(child: page),
                ],
              )
            : page,
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final (label, icon, selected, _) in _tabs)
                  NavigationDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: label,
                  ),
              ],
            ),
    );
  }
}
