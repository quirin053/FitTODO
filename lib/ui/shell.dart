import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'activities_page.dart';
import 'lists_page.dart';
import 'quick_add.dart';
import 'rewards_page.dart';
import 'selection.dart';
import 'settings_page.dart';
import 'task_view.dart';

/// The chosen area.
final areaProvider = NotifierProvider(Area.new);

class Area extends Notifier<int> {
  @override
  int build() => 0;

  void show(int i) {
    ref.read(selectionProvider.notifier).clear();
    state = i;
  }
}

/// Bottom navigation on phones, side navigation on wide windows.
class Shell extends ConsumerWidget {
  const Shell({super.key});

  static final areas = [
    ('Heute', Icons.today_outlined, Icons.today, TaskViewPage(TaskView.today)),
    ('Listen', Icons.folder_outlined, Icons.folder, const ListsPage()),
    ('Activities', Icons.bolt_outlined, Icons.bolt, const ActivitiesPage()),
    ('Belohnung', Icons.redeem_outlined, Icons.redeem, const RewardsPage()),
    ('Mehr', Icons.tune_outlined, Icons.tune, const SettingsPage()),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(areaProvider);
    final select = ref.read(areaProvider.notifier).show;
    ref.listen(quickAddRequests, (_, _) => select(0));
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final page = IndexedStack(
      index: index,
      children: [for (final t in areas) t.$4],
    );
    return Scaffold(
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: index,
                    onDestinationSelected: select,
                    labelType: NavigationRailLabelType.all,
                    scrollable: true,
                    destinations: [
                      for (final (label, icon, selected, _) in areas)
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
              selectedIndex: index,
              onDestinationSelected: select,
              destinations: [
                for (final (label, icon, selected, _) in areas)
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
