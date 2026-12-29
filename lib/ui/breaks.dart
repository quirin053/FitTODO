import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
import '../core/period.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/task_actions.dart';
import 'common.dart';
import 'icons.dart';

const _about =
    'In einer Auszeit wie Urlaub oder Krankheit entstehen keine wiederholten '
    'Tasks, und Serien von Vorlagen und Goals reißen nicht.';

String _name(Break b) => b.name.isEmpty ? 'Auszeit' : b.name;

/// "28. Dez. 2026 – 3. Jan. 2027".
String _range(String first, String last) {
  final format = DateFormat('d. MMM y', 'de');
  return {
    for (final day in [first, last]) format.format(DateTime.parse(day)),
  }.join(' – ');
}

/// All days off. Tap to change, swipe to delete.
class BreaksPage extends ConsumerWidget {
  const BreaksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breaks = ref.watch(treeProvider).breaks;
    return Scaffold(
      appBar: AppBar(title: const Text('Auszeiten')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Neue Auszeit',
        onPressed: () => editBreak(context),
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: breaks.isEmpty
              ? const EmptyHint(Icons.beach_access_outlined, _about)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                  children: [
                    for (final b in breaks)
                      Dismissible(
                        key: ValueKey(b.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete_outline),
                        ),
                        confirmDismiss: (_) async {
                          final change = await ref.read(storeProvider).write([
                            BreaksCompanion(
                              id: Value(b.id),
                              deleted: const Value(true),
                            ),
                          ]);
                          if (context.mounted) {
                            showUndo(context, 'Auszeit gelöscht', change);
                          }
                          return false;
                        },
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.beach_access_outlined),
                            title: Text(_name(b)),
                            subtitle: Text(_range(b.firstDay, b.lastDay)),
                            onTap: () => editBreak(context, b),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Says in "Heute" that a break lasts, and ends it early.
class BreakBanner extends ConsumerWidget {
  const BreakBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final here = ref.watch(hereProvider), today = here.today;
    final now = here.breaks
        .where(
          (b) =>
              here.shows(b.profiles) &&
              [(first: b.firstDay, last: b.lastDay)].cover(today),
        )
        .firstOrNull;
    if (now == null) return const SizedBox();
    return Card(
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.beach_access_outlined),
        title: Text('${_name(now)} bis ${whenLabel(now.lastDay, today)}'),
        trailing: TextButton(
          onPressed: () async {
            final yesterday = addDays(today, -1);
            final change = await ref.read(storeProvider).write([
              now.firstDay.compareTo(yesterday) > 0
                  ? BreaksCompanion(
                      id: Value(now.id),
                      deleted: const Value(true),
                    )
                  : BreaksCompanion(
                      id: Value(now.id),
                      lastDay: Value(yesterday),
                    ),
            ]);
            if (context.mounted) showUndo(context, 'Auszeit beendet', change);
          },
          child: const Text('Beenden'),
        ),
        onTap: () => editBreak(context, now),
      ),
    );
  }
}

Future<void> editBreak(BuildContext context, [Break? old]) => showSheet<void>(
  context,
  title: old == null ? 'Neue Auszeit' : 'Auszeit ändern',
  builder: (_) => _BreakForm(old),
);

class _BreakForm extends ConsumerStatefulWidget {
  const _BreakForm(this.old);

  final Break? old;

  @override
  ConsumerState<_BreakForm> createState() => _BreakFormState();
}

class _BreakFormState extends ConsumerState<_BreakForm> {
  late final Break? _old = widget.old;
  late final _tree = ref.read(treeProvider);
  late final _name = TextEditingController(text: _old?.name);
  late String _first = _old?.firstDay ?? _tree.today;
  late String _last = _old?.lastDay ?? addDays(_tree.today, 6);

  /// A new one is for all of them.
  late final _profiles = switch (_old) {
    final b? => _tree.sharing(b.profiles),
    null => {for (final p in _tree.profiles) p.id},
  };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool first}) async {
    final picked = await showDatePicker(
      context: context,
      helpText: first ? 'Erster Tag' : 'Letzter Tag',
      initialDate: DateTime.parse(first ? _first : _last),
      firstDate: first ? DateTime(2000) : DateTime.parse(_first),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (!first) {
        _last = dayOf(picked);
        return;
      }
      // Moves the whole break.
      final length = daysBetween(_first, _last);
      _first = dayOf(picked);
      _last = addDays(_first, length);
    });
  }

  Future<void> _save() async {
    Navigator.pop(context);
    await ref.read(storeProvider).write([
      BreaksCompanion(
        id: Value(_old?.id ?? newId()),
        name: Value(_name.text.trim()),
        firstDay: Value(_first),
        lastDay: Value(_last),
        profiles: Value(_profiles.isEmpty ? mainProfile : _profiles.join(' ')),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      TextField(
        controller: _name,
        autofocus: _old == null,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Name',
          hintText: 'Urlaub',
        ),
        onSubmitted: (_) => _save(),
      ),
      Wrap(
        spacing: 8,
        children: [
          ActionChip(
            avatar: const Icon(Icons.first_page, size: 18),
            label: Text('Ab ${whenLabel(_first, _tree.today)}'),
            onPressed: () => _pick(first: true),
          ),
          ActionChip(
            avatar: const Icon(Icons.last_page, size: 18),
            label: Text('Bis ${whenLabel(_last, _tree.today)}'),
            onPressed: () => _pick(first: false),
          ),
        ],
      ),
      if (_tree.profiles.length > 1)
        Wrap(
          spacing: 8,
          children: [
            for (final p in _tree.profiles)
              FilterChip(
                avatar: Icon(appIcons[p.icon], size: 18, color: Color(p.color)),
                showCheckmark: false,
                label: Text(p.name),
                selected: _profiles.contains(p.id),
                // One has to stay.
                onSelected: _profiles.length == 1 && _profiles.contains(p.id)
                    ? null
                    : (on) => setState(
                        () => on ? _profiles.add(p.id) : _profiles.remove(p.id),
                      ),
              ),
          ],
        ),
      const Text(_about),
      FilledButton(onPressed: _save, child: const Text('Speichern')),
    ],
  );
}
