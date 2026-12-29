import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr/qr.dart';

import '../data/codes.dart';
import '../data/db.dart';
import '../data/providers.dart';
import '../data/recurrence.dart';
import '../data/routines.dart';
import '../data/task_actions.dart';
import '../data/tracking.dart';
import '../platform/system.dart';
import 'common.dart';

import 'task_menu.dart';
import 'task_tile.dart';
import 'tracking_sheet.dart';
import 'training_page.dart';

/// The picture of the camera. Tests have none.
final cameraProvider = Provider<Widget Function(ValueChanged<String> onCode)>(
  (_) =>
      (onCode) => MobileScanner(
        onDetect: (found) {
          if (found.barcodes.firstOrNull?.rawValue case final code?) {
            onCode(code);
          }
        },
        errorBuilder: (_, error) => EmptyHint(
          Icons.no_photography_outlined,
          error.errorCode == MobileScannerErrorCode.permissionDenied
              ? 'Zum Scannen braucht FitTODO die Kamera. Erlaube sie in den '
                    'App-Einstellungen von Android.'
              : 'Die Kamera lässt sich gerade nicht öffnen.',
        ),
      ),
);

void openScanner(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const ScanPage()),
);

/// Whether this device has a scanner. Tests decide themselves.
final canScanProvider = Provider((_) => isAndroid);

/// Null where there is no scanner.
Widget? scanButton(BuildContext context, WidgetRef ref) =>
    !ref.watch(canScanProvider)
    ? null
    : IconButton(
        tooltip: 'Code scannen',
        icon: const Icon(Icons.qr_code_scanner),
        onPressed: () => openScanner(context),
      );

/// Carries out what codes are made for, one after the other. With [single] it
/// only returns the first one.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key, this.single = false});

  final bool single;

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  /// What the codes did, latest first.
  final _done = <({String text, String? taskId})>[];

  /// The camera reports what it sees again and again.
  String? _last;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    ref
      ..listenManual(codesProvider, (_, _) {})
      ..listenManual(routinesProvider, (_, _) {})
      ..listenManual(routineStepsProvider, (_, _) {});
  }

  Future<void> _found(String code) async {
    if (_busy || code == _last) return;
    _last = code;
    if (widget.single) return Navigator.pop(context, code);
    _busy = true;
    try {
      await ref.read(codesProvider.future);
      final actions = ref.read(codeActions);
      var target = actions.targetOf(code);
      if ((target == null || _nameOf(ref, target) == null) && mounted) {
        target = await _assign(context, ref, code);
      }
      if (target != null) await _run(target);
    } finally {
      _busy = false;
    }
  }

  Future<void> _run(String target) async {
    final [kind, id] = target.split('/');
    switch (kind) {
      case 'start':
        final template = ref.read(treeProvider).byId[id];
        if (template == null) return;
        final task = await ref
            .read(recurrence)
            .fire(template, Source.code, DateTime.now());
        if (task == null || !mounted) return;
        setState(
          () => _done.insert(0, (
            text: task.created
                ? '„${template.name}“ angelegt'
                : '„${template.name}“ ist schon offen',
            taskId: task.id,
          )),
        );
      case 'track' when mounted:
        final navigator = Navigator.of(context)..pop();
        await showTracking(navigator.context, activityId: id);
      case 'routine' when mounted:
        await ref.read(routineStepsProvider.future);
        final routine = (await ref.read(routinesProvider.future))
            .where((r) => r.id == id)
            .firstOrNull;
        if (routine == null || !mounted) return;
        await startRoutine(context, ref, routine);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Code scannen')),
    body: Column(
      children: [
        Expanded(
          // Behind another page it would only drain the battery.
          child: ModalRoute.isCurrentOf(context) ?? true
              ? ref.watch(cameraProvider)(_found)
              : const SizedBox.expand(),
        ),
        SafeArea(
          child: Column(
            children: [
              if (_done.isEmpty)
                const ListTile(
                  leading: Icon(Icons.qr_code_scanner),
                  title: Text(
                    'Halte einen QR-Code oder Barcode vor die Kamera',
                  ),
                  subtitle: Text('Unbekannte Codes kannst du gleich zuordnen'),
                ),
              for (final d in _done.take(3))
                ListTile(
                  leading: const Icon(Icons.check),
                  title: Text(d.text),
                  onTap: d.taskId == null
                      ? null
                      : () => openTask(context, d.taskId!),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Null if it is gone.
String? _nameOf(WidgetRef ref, String target) {
  final (kind, id) = switch (target.split('/')) {
    [final kind, final id] => (kind, id),
    _ => ('', ''),
  };
  return switch (kind) {
    'start' => switch (ref.read(treeProvider).byId[id]) {
      final t? when t.isTemplate => t.name,
      _ => null,
    },
    'track' =>
      (ref.read(activitiesProvider).value ?? <Activity>[])
          .where((a) => a.id == id)
          .firstOrNull
          ?.name,
    'routine' =>
      (ref.read(routinesProvider).value ?? <Routine>[])
          .where((r) => r.id == id)
          .firstOrNull
          ?.name,
    _ => null,
  };
}

/// Asks what an unknown [code] is for, and remembers it.
Future<String?> _assign(
  BuildContext context,
  WidgetRef ref,
  String code,
) async {
  final here = ref.read(hereProvider);
  final targets = [
    for (final t in here.templates)
      (Icons.copy_all_outlined, t.name, 'Vorlage', 'start/${t.id}'),
    for (final a in ref.read(ownActivitiesProvider))
      if (!a.archived) (Icons.bolt, a.name, 'Activity', 'track/${a.id}'),
    for (final r in ref.read(ownRoutinesProvider))
      (Icons.loop, r.name, 'Routine', 'routine/${r.id}'),
  ];
  var text = '';
  final picked = await showSheet<String>(
    context,
    title: 'Neuer Code',
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(code, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          TextField(
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Was soll er tun? Etwa „Milch kaufen“',
            ),
            onChanged: (v) => setState(() => text = v.trim()),
          ),
          if (text.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.add),
              title: Text('Task „$text“ anlegen'),
              subtitle: const Text('Bei jedem Scan, als neue Vorlage'),
              onTap: () => Navigator.pop(context, 'new'),
            ),
          for (final (icon, name, kind, target)
              in targets
                  .where((t) => t.$2.toLowerCase().contains(text.toLowerCase()))
                  .take(20))
            ListTile(
              leading: Icon(icon),
              title: Text(name),
              subtitle: Text(kind),
              onTap: () => Navigator.pop(context, target),
            ),
        ],
      ),
    ),
  );
  if (picked == null || !context.mounted) return null;
  var target = picked;
  if (picked == 'new') {
    final lists = here.lists.isEmpty
        ? const <String>{}
        : await chooseLists(context, ref, const {});
    if (lists == null) return null;
    final (id, _) = await ref
        .read(taskActions)
        .add(
          TasksCompanion(title: Value(text), isTemplate: const Value(true)),
          lists: lists,
        );
    target = 'start/$id';
    // It is used right away.
    ref.invalidate(rowsProvider);
    await ref.read(rowsProvider.future);
  }
  await ref.read(codeActions).assign(code, target);
  return target;
}

/// The QR code of [target] for printing, and other codes that do the same.
/// [effect] completes "Danach …".
Future<void> showCodes(BuildContext context, String target, String effect) =>
    showSheet<void>(
      context,
      title: 'QR- und Barcodes',
      builder: (_) => _Codes(target, effect),
    );

class _Codes extends ConsumerWidget {
  const _Codes(this.target, this.effect);

  final String target, effect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final painter = QrPainter('$appScheme://$target');
    final own = [
      for (final MapEntry(:key, :value)
          in (ref.watch(codesProvider).value ?? const {}).entries)
        if (value == target) key,
    ];
    Future<void> assign(String code, String? target, String text) async {
      final change = await ref.read(codeActions).assign(code, target);
      if (context.mounted) showUndo(context, text, change);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Center(
          child: Semantics(
            label: 'QR-Code',
            child: CustomPaint(size: const Size.square(220), painter: painter),
          ),
        ),
        Text(
          'Mit „Code scannen“ in FitTODO $effect.',
          textAlign: TextAlign.center,
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: const Icon(Icons.download),
          title: const Text('QR-Code als Bild speichern …'),
          onTap: () async => FilePicker.saveFile(
            dialogTitle: 'QR-Code speichern',
            fileName: 'fittodo-code.png',
            bytes: await painter.png(),
          ),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: const Icon(Icons.qr_code_scanner),
          title: const Text('Vorhandenen Code zuordnen …'),
          subtitle: const Text('Etwa der Barcode auf der Packung'),
          onTap: () async {
            final code = await Navigator.push(
              context,
              MaterialPageRoute<String>(
                builder: (_) => const ScanPage(single: true),
              ),
            );
            if (code != null) await assign(code, target, 'Code zugeordnet');
          },
        ),
        for (final code in own)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(code, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              tooltip: 'Zuordnung entfernen',
              icon: const Icon(Icons.close),
              onPressed: () => assign(code, null, 'Zuordnung entfernt'),
            ),
          ),
      ],
    );
  }
}

/// Always dark on white, with the margin that scanners need.
class QrPainter extends CustomPainter {
  QrPainter(this.content)
    : _image = QrImage(QrCode(payload: QrPayload.fromString(content)));

  final String content;
  final QrImage _image;

  Future<Uint8List> png() async {
    const size = Size.square(1000);
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder), size);
    final image = await recorder.endRecording().toImage(1000, 1000);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  @override
  void paint(Canvas canvas, Size size) {
    const margin = 4;
    final n = _image.moduleCount, dot = size.width / (n + 2 * margin);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final path = Path();
    for (var row = 0; row < n; row++) {
      for (var column = 0; column < n; column++) {
        if (!_image.isDark(row, column)) continue;
        path.addRect(
          Rect.fromLTWH(
            (column + margin) * dot,
            (row + margin) * dot,
            dot,
            dot,
          ),
        );
      }
    }
    canvas.drawPath(path, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(QrPainter old) => content != old.content;
}
