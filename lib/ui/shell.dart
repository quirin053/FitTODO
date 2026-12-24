import 'package:material_ui/material_ui.dart';

/// Bottom navigation on phones, side navigation on wide windows.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  var _index = 0;

  static const _tabs = [
    ('Heute', Icons.today_outlined, Icons.today, Placeholder()),
    ('Listen', Icons.folder_outlined, Icons.folder, Placeholder()),
    ('Activities', Icons.bolt_outlined, Icons.bolt, Placeholder()),
    ('Mehr', Icons.tune_outlined, Icons.tune, Placeholder()),
  ];

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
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
