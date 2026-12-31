import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/units.dart';
import '../data/providers.dart';
import '../data/queries.dart';
import '../data/task_actions.dart';
import 'common.dart';
import 'history.dart';

const _code = TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.35);

Future<void> openQuery(BuildContext context, [SavedQuery? q]) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => QueryPage(q)),
);

/// Saved queries, and where new ones begin.
class QueryList extends ConsumerWidget {
  const QueryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(queriesProvider).value ?? const <SavedQuery>[];
    final store = ref.read(storeProvider);
    Future<void> remove(SavedQuery q) async {
      final change = await store.write([q.gone]);
      if (context.mounted) showUndo(context, 'Abfrage gelöscht', change);
    }

    Widget tile(SavedQuery q, VoidCallback? menu) => ListTile(
      leading: Icon(switch (q.view) {
        QueryView.table => Icons.table_rows_outlined,
        QueryView.columns => Icons.bar_chart,
        QueryView.line => Icons.show_chart,
      }),
      title: Text(q.name),
      subtitle: Text(
        q.sql.replaceAll(RegExp(r'\s+'), ' '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _code.copyWith(fontSize: 11),
      ),
      onTap: () => openQuery(context, q),
      onLongPress: menu,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        FilledButton.tonalIcon(
          icon: const Icon(Icons.add),
          label: const Text('Neue Abfrage'),
          onPressed: () => openQuery(context),
        ),
        const SizedBox(height: 12),
        if (all.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Frag die Datenbank direkt ab. Deine Daten kann eine Abfrage '
              'nicht ändern. Gespeicherte Abfragen stehen hier auf allen '
              'Geräten.',
            ),
          ),
        for (final q in all)
          Dismissible(
            key: ValueKey(q.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline),
            ),
            confirmDismiss: (_) async {
              await remove(q);
              return false;
            },
            child: HoldAction(
              () => showSheet<void>(
                context,
                title: q.name,
                builder: (_) => Column(
                  children: [
                    SheetAction(Icons.edit_outlined, 'Umbenennen …', () async {
                      final name = await askText(
                        context,
                        'Name',
                        initial: q.name,
                      );
                      if (name == null || name.trim().isEmpty) return;
                      await store.write([
                        SavedQuery(q.id, name.trim(), q.sql, q.view).row,
                      ]);
                    }),
                    SheetAction(
                      Icons.copy_outlined,
                      'Duplizieren',
                      () => store.write([
                        SavedQuery(
                          newId(),
                          '${q.name} (Kopie)',
                          q.sql,
                          q.view,
                        ).row,
                      ]),
                    ),
                    SheetAction(
                      Icons.delete_outline,
                      'Löschen',
                      () => remove(q),
                    ),
                  ],
                ),
              ),
              (menu) => tile(q, menu),
            ),
          ),
        const SectionTitle('Beispiele'),
        for (final q in exampleQueries) tile(q, null),
      ],
    );
  }
}

/// Runs a query and shows what it returns.
class QueryPage extends ConsumerStatefulWidget {
  const QueryPage(this.query, {super.key});

  /// Null for a new one, an example has no id.
  final SavedQuery? query;

  @override
  ConsumerState<QueryPage> createState() => _QueryPageState();
}

class _QueryPageState extends ConsumerState<QueryPage> {
  late SavedQuery _saved =
      widget.query ?? const SavedQuery('', '', '', QueryView.table);
  late final _sql = TextEditingController(text: _saved.sql);
  late var _view = _saved.view;
  Reading? _reading;
  Rows? _rows;
  String? _error;
  int _at = 0;

  bool get _changed => _sql.text.trim() != _saved.sql.trim();

  @override
  void initState() {
    super.initState();
    if (_saved.sql.isNotEmpty) _run();
  }

  @override
  void dispose() {
    _reading?.stop();
    _sql.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _reading?.stop();
    final reading = query(ref.read(storeProvider).db, _sql.text);
    _reading = reading;
    if (mounted) setState(() => _error = null);
    Rows? rows;
    String? error;
    try {
      rows = await reading.result;
    } on Object catch (e) {
      error = '$e';
    }
    // Another one may have begun meanwhile.
    if (!mounted || _reading != reading) return;
    setState(() {
      _reading = null;
      _rows = rows;
      _error = error;
      _at = 0;
    });
  }

  /// Whether it is saved now.
  Future<bool> _save() async {
    // The message below would cover the buttons above the keyboard.
    FocusManager.instance.primaryFocus?.unfocus();
    var (id, name) = (_saved.id, _saved.name);
    if (id.isEmpty) {
      final given = await askText(context, 'Abfrage speichern', initial: name);
      if (given == null || given.trim().isEmpty) return false;
      (id, name) = (newId(), given.trim());
    }
    final next = SavedQuery(id, name, _sql.text.trim(), _view);
    final change = await ref.read(storeProvider).write([next.row]);
    if (!mounted) return true;
    setState(() => _saved = next);
    showUndo(context, 'Abfrage gespeichert', change);
    return true;
  }

  Future<void> _leave() async {
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abfrage speichern?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Verwerfen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (save == null || save && !await _save() || !mounted) return;
    Navigator.pop(context);
  }

  /// Kept with a saved query at once, it changes nothing about the text.
  void _show(QueryView view) {
    setState(() => _view = view);
    if (_saved.id.isEmpty) return;
    _saved = SavedQuery(_saved.id, _saved.name, _saved.sql, view);
    ref.read(storeProvider).write([_saved.row]);
  }

  /// A tap puts the name where the cursor is.
  void _showTables() => showSheet<void>(
    context,
    title: 'Tabellen',
    builder: (context) {
      Widget name(String text) => ActionChip(
        label: Text(text, style: _code),
        onPressed: () {
          Navigator.pop(context);
          final at = _sql.selection.isValid
              ? _sql.selection
              : TextSelection.collapsed(offset: _sql.text.length);
          _sql.value = TextEditingValue(
            text: _sql.text.replaceRange(at.start, at.end, text),
            selection: TextSelection.collapsed(offset: at.start + text.length),
          );
        },
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Gelöschtes trägt deleted = 1. Zeiten sind Millisekunden seit '
            '1970, Werte stehen in s, m, g, ml und kJ.',
          ),
          for (final MapEntry(key: table, value: columns) in tablesOf(
            ref.read(storeProvider).db,
          ).entries)
            ExpansionTile(
              title: Text(table, style: _code),
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              children: [
                Wrap(
                  spacing: 6,
                  children: [name(table), for (final c in columns) name(c)],
                ),
              ],
            ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final running = _reading != null, rows = _rows;
    // Nothing else fits beside the keyboard.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final editor = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): _run,
      },
      child: TextField(
        controller: _sql,
        autofocus: _saved.sql.isEmpty,
        style: _code,
        minLines: typing ? null : 3,
        maxLines: typing ? null : 8,
        expands: typing,
        textAlignVertical: TextAlignVertical.top,
        keyboardType: TextInputType.multiline,
        autocorrect: false,
        enableSuggestions: false,
        smartQuotesType: SmartQuotesType.disabled,
        smartDashesType: SmartDashesType.disabled,
        decoration: const InputDecoration(hintText: 'SELECT …'),
      ),
    );
    return ListenableBuilder(
      listenable: _sql,
      builder: (context, page) => PopScope(
        canPop: !_changed || _sql.text.trim().isEmpty,
        onPopInvokedWithResult: (left, _) {
          if (!left) _leave();
        },
        child: page!,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_saved.name.isEmpty ? 'Neue Abfrage' : _saved.name),
          actions: [
            IconButton(
              tooltip: 'Tabellen',
              icon: const Icon(Icons.account_tree_outlined),
              onPressed: _showTables,
            ),
            IconButton(
              tooltip: 'Ergebnis kopieren',
              icon: const Icon(Icons.copy_all_outlined),
              onPressed: rows == null
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: rows.text));
                      if (context.mounted) showMessage(context, 'Kopiert');
                    },
            ),
            IconButton(
              tooltip: 'Speichern',
              icon: const Icon(Icons.save_outlined),
              onPressed: _save,
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  // The same widget in both cases, a new one would lose the
                  // focus and close the keyboard again.
                  Flexible(
                    flex: typing ? 1 : 0,
                    fit: FlexFit.tight,
                    child: editor,
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      FilledButton.icon(
                        icon: Icon(running ? Icons.stop : Icons.play_arrow),
                        label: Text(running ? 'Abbrechen' : 'Ausführen'),
                        onPressed: running ? () => _reading?.stop() : _run,
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            child: SegmentedButton<QueryView>(
                              showSelectedIcon: false,
                              segments: [
                                for (final v in QueryView.values)
                                  ButtonSegment(value: v, label: Text(v.label)),
                              ],
                              selected: {_view},
                              onSelectionChanged: (s) => _show(s.single),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!typing)
                    Expanded(
                      child: running
                          ? const Center(child: CircularProgressIndicator())
                          : _error != null
                          ? SingleChildScrollView(
                              child: SelectableText(
                                _error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            )
                          : rows == null
                          ? const SizedBox()
                          : _result(context, rows),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _result(BuildContext context, Rows rows) {
    final theme = Theme.of(context);
    final count = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        rows.more
            ? 'Die ersten ${rows.rows.length} Zeilen'
            : '${rows.rows.length} '
                  '${rows.rows.length == 1 ? 'Zeile' : 'Zeilen'}',
        style: theme.textTheme.bodySmall,
      ),
    );
    if (_view == QueryView.table || rows.rows.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          count,
          if (rows.rows.isNotEmpty) Expanded(child: _Table(rows)),
        ],
      );
    }
    final column = rows.charted;
    if (column == null) {
      return const Text(
        'Ein Diagramm braucht zuerst eine Spalte mit Namen oder Tagen, danach '
        'eine mit Zahlen.',
      );
    }
    String name(int i) => _cell(rows.rows[i].first);
    double? value(int i) => (rows.rows[i][column] as num?)?.toDouble();
    return ListView(
      children: [
        count,
        Text(
          '${rows.columns[column]} je ${rows.columns.first}',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        HistoryChart(
          values: [for (var i = 0; i < rows.rows.length; i++) value(i)],
          labels: [
            for (var i = 0; i < rows.rows.length; i++)
              switch (name(i)) {
                final n when n.length > 10 => '${n.substring(0, 9)}…',
                final n => n,
              },
          ],
          hints: [
            for (var i = 0; i < rows.rows.length; i++)
              '${name(i)}: ${_cell(rows.rows[i][column])}',
          ],
          chosen: _at,
          line: _view == QueryView.line,
          goals: const [],
          onChosen: (i) => setState(() => _at = i),
        ),
        const SizedBox(height: 12),
        Text(
          '${name(_at)}: ${_cell(rows.rows[_at][column])}',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
      ],
    );
  }
}

String _cell(Object? v) => switch (v) {
  null => '',
  double() => formatNumber(v),
  _ => '$v',
};

/// Rows and columns that both scroll. A tap shows a long cell in full.
class _Table extends StatelessWidget {
  _Table(this.rows)
    : _widths = [
        for (final (c, name) in rows.columns.indexed)
          [name, ...rows.rows.take(100).map((r) => _cell(r[c]))]
                      .map((s) => s.length)
                      .fold(3, (a, b) => a > b ? a : b)
                      .clamp(3, 28) *
                  8.2 +
              16,
      ];

  final Rows rows;
  final List<double> _widths;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), scheme = theme.colorScheme;
    Widget line(List<Object?> cells, {bool header = false}) => Row(
      children: [
        for (final (c, v) in cells.indexed)
          SizedBox(
            width: _widths[c],
            child: InkWell(
              onTap: header || _cell(v).length <= 28
                  ? null
                  : () => showSheet<void>(
                      context,
                      title: rows.columns[c],
                      builder: (_) => SelectableText(_cell(v)),
                    ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  _cell(v).replaceAll('\n', ' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: v is num ? TextAlign.end : null,
                  style: _code.copyWith(
                    fontWeight: header ? FontWeight.w700 : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: _widths.fold(0, (a, b) => a! + b),
        child: Column(
          children: [
            Container(
              height: 34,
              color: scheme.surfaceContainerHigh,
              child: line(rows.columns, header: true),
            ),
            Expanded(
              child: ListView.builder(
                itemExtent: 30,
                itemCount: rows.rows.length,
                itemBuilder: (_, i) => ColoredBox(
                  color: i.isOdd
                      ? scheme.surfaceContainerLow
                      : Colors.transparent,
                  child: line(rows.rows[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
