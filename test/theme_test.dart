import 'dart:typed_data';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:fittodo/ui/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  /// The primary color of the app on a system that answers with [answers].
  Future<Color> primary(Map<String, Object?> answers) async {
    messenger.setMockMethodCallHandler(DynamicColorPlugin.channel, (
      call,
    ) async {
      final answer = answers[call.method];
      return answer is Exception ? throw answer : answer;
    });
    addTearDown(
      () =>
          messenger.setMockMethodCallHandler(DynamicColorPlugin.channel, null),
    );
    return (await systemColors())(Brightness.light).primary;
  }

  Color seeded(Color seed) => ColorScheme.fromSeed(seedColor: seed).primary;
  final own = ownColors(Brightness.light).primary;

  test('takes the palette of the wallpaper', () async {
    // Five palettes with 13 tones each. The primary color is tone 40.
    final palette = Int32List(65)..[8] = 0xFF123456;
    expect(await primary({'getCorePalette': palette}), isNot(own));
  });

  test('takes the accent color without a palette', () async {
    expect(
      await primary({'getAccentColor': 0xFFB00020}),
      seeded(const Color(0xFFB00020)),
    );
  });

  test('stays teal without colors or after an error', () async {
    expect(await primary({}), own);
    expect(
      await primary({'getCorePalette': PlatformException(code: 'x')}),
      own,
    );
  });
}
