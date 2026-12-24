import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';

import 'common.dart';

/// Writes [uri] to a tag. From then on RelayActivity receives it, even while
/// the app is closed.
Future<void> writeTag(BuildContext context, String uri, String effect) async {
  final nfc = NfcManager.instance;
  final state = await nfc.checkAvailability();
  if (!context.mounted) return;
  if (state != NfcAvailability.enabled) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state == NfcAvailability.disabled
              ? 'NFC ist ausgeschaltet'
              : 'Dieses Gerät hat kein NFC',
        ),
      ),
    );
    return;
  }
  // The session stays open until the sheet closes. Otherwise Android would
  // read the tag that was just written.
  await showSheet<void>(
    context,
    title: 'NFC-Tag beschreiben',
    builder: (_) => _Writer(tagMessage(uri), effect),
  );
  await nfc.stopSession();
}

NdefMessage tagMessage(String uri) => NdefMessage(
  records: [
    NdefRecord(
      typeNameFormat: TypeNameFormat.wellKnown,
      type: Uint8List.fromList([0x55]), // "U" for an address
      identifier: Uint8List(0),
      // The first byte would stand for a common prefix such as "https://".
      payload: Uint8List.fromList([0, ...utf8.encode(uri)]),
    ),
  ],
);

class _Writer extends StatefulWidget {
  const _Writer(this.message, this.effect);

  final NdefMessage message;
  final String effect;

  @override
  State<_Writer> createState() => _WriterState();
}

class _WriterState extends State<_Writer> {
  bool _done = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    NfcManager.instance.startSession(
      pollingOptions: NfcPollingOption.values.toSet(),
      onDiscovered: _write,
    );
  }

  Future<void> _write(NfcTag tag) async {
    if (_done) return;
    String? error;
    try {
      final ndef = NdefAndroid.from(tag);
      if (ndef != null) {
        if (!ndef.isWritable) {
          error = 'Der Tag ist schreibgeschützt';
        } else {
          await ndef.writeNdefMessage(widget.message);
        }
      } else if (NdefFormatableAndroid.from(tag) case final blank?) {
        await blank.format(widget.message);
      } else {
        error = 'Der Tag kann keine Adressen speichern';
      }
    } catch (_) {
      error = 'Nicht gespeichert. Halte den Tag etwas länger ans Handy.';
    }
    if (!mounted) return;
    setState(() {
      _error = error;
      _done = error == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Icon(
          _done ? Icons.check_circle_outline : Icons.nfc,
          size: 64,
          color: colors.primary,
        ),
        Text(
          _done
              ? 'Gespeichert. Nimm den Tag weg, bevor du schließt.'
              : 'Halte den Tag an die Rückseite des Handys. Danach '
                    '${widget.effect}, auch bei geschlossener App.',
          textAlign: TextAlign.center,
        ),
        if (_error case final error?)
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.error),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_done ? 'Fertig' : 'Abbrechen'),
        ),
      ],
    );
  }
}
