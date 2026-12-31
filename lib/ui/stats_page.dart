import 'package:material_ui/material_ui.dart';

import 'day_axis.dart';
import 'history.dart';
import 'pairing_view.dart';
import 'queries_page.dart';
import 'task_stats_view.dart';
import 'year_view.dart';

/// Parts of [StatsPage].
enum StatsTab {
  history('Verlauf', 'Verlauf', Icons.bar_chart),
  day('Tag', 'Zeitachse des Tages', Icons.view_timeline_outlined),
  year('Jahr', 'Jahresübersicht', Icons.calendar_view_month),
  tasks('Tasks', 'Task-Statistik', Icons.task_alt),
  pairing('Vergleich', 'Zusammenhänge', Icons.scatter_plot_outlined),
  queries('SQL', 'SQL-Abfragen', Icons.terminal);

  const StatsTab(this.label, this.title, this.icon);

  /// [title] is what the command palette finds.
  final String label, title;
  final IconData icon;
}

/// Opens the evaluation, for one activity where the tab knows some.
Future<void> openStats(
  BuildContext context, {
  StatsTab tab = StatsTab.history,
  String? activityId,
}) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    builder: (_) => StatsPage(tab: tab, activityId: activityId),
  ),
);

/// Looks back at everything that was tracked and done.
class StatsPage extends StatefulWidget {
  const StatsPage({super.key, this.tab = StatsTab.history, this.activityId});

  final StatsTab tab;
  final String? activityId;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: StatsTab.values.length,
    vsync: this,
    initialIndex: widget.tab.index,
  );

  /// Chosen elsewhere, null for today.
  String? _day;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _showDay(String day) {
    setState(() => _day = day);
    _tabs.animateTo(StatsTab.day.index);
  }

  @override
  Widget build(BuildContext context) {
    Widget scrolling(Widget child) => ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [child],
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auswertung'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          labelPadding: const EdgeInsets.symmetric(horizontal: 12),
          tabs: [for (final t in StatsTab.values) Tab(text: t.label)],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: TabBarView(
            controller: _tabs,
            // Swipes go through time instead.
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final t in StatsTab.values)
                switch (t) {
                  StatsTab.history => scrolling(const HistorySection(null)),
                  StatsTab.day => DayAxis(key: ValueKey(_day), day: _day),
                  StatsTab.year => scrolling(
                    YearView(activityId: widget.activityId, onDay: _showDay),
                  ),
                  StatsTab.tasks => scrolling(const TaskStatsView()),
                  StatsTab.pairing => scrolling(
                    PairingView(activityId: widget.activityId, onDay: _showDay),
                  ),
                  StatsTab.queries => const QueryList(),
                },
            ],
          ),
        ),
      ),
    );
  }
}
