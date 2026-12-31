import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../data/trash.dart';
import 'common.dart';
import 'edits_page.dart';

extension KindIcon on Kind {
  IconData get icon => switch (this) {
    Kind.tasks => Icons.check_circle_outline,
    Kind.templates => Icons.copy_all_outlined,
    Kind.lists => Icons.list,
    Kind.views => Icons.filter_list,
    Kind.activities => Icons.directions_run,
    Kind.routines => Icons.loop,
    Kind.entries => Icons.timer_outlined,
    Kind.goals => Icons.flag_outlined,
    Kind.rewards => Icons.redeem,
    Kind.accounts => Icons.star_outline,
    Kind.levelGains => Icons.military_tech_outlined,
    Kind.tags => Icons.sell_outlined,
    Kind.folders => Icons.folder_outlined,
    Kind.places => Icons.place_outlined,
    Kind.breaks => Icons.beach_access_outlined,
    Kind.profiles => Icons.switch_account_outlined,
  };
}

/// Chips for the kinds in [all], one of them can be chosen.
class KindFilter extends StatelessWidget {
  const KindFilter(this.all, this.chosen, this.onChanged, {super.key});

  final Set<Kind> all;
  final Kind? chosen;
  final ValueChanged<Kind?> onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        for (final k in Kind.values)
          if (all.contains(k))
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(k.label),
                selected: k == chosen,
                onSelected: (on) => onChanged(on ? k : null),
              ),
            ),
      ],
    ),
  );
}

/// Everything deleted, however long ago.
class TrashPage extends ConsumerStatefulWidget {
  const TrashPage({super.key});

  @override
  ConsumerState<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends ConsumerState<TrashPage> {
  var _text = '';
  Kind? _kind;

  Future<void> _recover(Deleted d) async {
    final change = await recover(ref.read(storeProvider), d);
    if (mounted) showUndo(context, 'Wiederhergestellt', change);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(trashProvider).value;
    final shown = [
      for (final d in all ?? const <Deleted>[])
        if ((_kind == null || d.kind == _kind) &&
            d.name.toLowerCase().contains(_text))
          d,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Papierkorb')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Suchen',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) =>
                      setState(() => _text = v.trim().toLowerCase()),
                ),
              ),
              if (all != null && all.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: KindFilter(
                    {for (final d in all) d.kind},
                    _kind,
                    (k) => setState(() => _kind = k),
                  ),
                ),
              Expanded(
                child: all != null && shown.isEmpty
                    ? EmptyHint(
                        Icons.delete_outline,
                        all.isEmpty
                            ? 'Der Papierkorb ist leer'
                            : 'Nichts gefunden',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 32),
                        itemCount: shown.length,
                        itemBuilder: (_, i) {
                          final d = shown[i];
                          return ListTile(
                            leading: Icon(d.kind.icon),
                            title: Text(d.name.isEmpty ? 'Ohne Name' : d.name),
                            subtitle: Text(
                              [
                                if (d.kind == Kind.entries) '${d.row['day']}',
                                'gelöscht ${momentLabel(d.at)}',
                                ref.watch(deviceNameProvider(d.device)),
                              ].join(' · '),
                            ),
                            trailing: IconButton(
                              tooltip: 'Wiederherstellen',
                              icon: const Icon(Icons.restore_from_trash),
                              onPressed: () => _recover(d),
                            ),
                            onTap: () => _recover(d),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
