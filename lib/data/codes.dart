import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/system.dart';
import 'db.dart';
import 'providers.dart';
import 'store.dart';

/// Barcodes and foreign QR codes by their content.
final codesProvider = StreamProvider((ref) {
  final db = ref.watch(storeProvider).db;
  return (db.select(db.codes)..where((c) => c.deleted.not())).watch().map(
    (all) => {for (final c in all) c.id: c.target},
  );
});

final codeActions = Provider(CodeActions.new);

class CodeActions {
  CodeActions(this.ref);
  final Ref ref;

  /// What [code] does, such as "start/template". Codes of the app itself say it
  /// themselves.
  String? targetOf(String code) => switch (Uri.tryParse(code)) {
    final uri? when uri.isScheme(appScheme) => '${uri.host}${uri.path}',
    _ => ref.read(codesProvider).value?[code],
  };

  /// Without a [target] the code is unknown again.
  Future<Change> assign(String code, String? target) =>
      ref.read(storeProvider).write([
        CodesCompanion(
          id: Value(code),
          target: Value.absentIfNull(target),
          deleted: Value(target == null),
        ),
      ]);
}
