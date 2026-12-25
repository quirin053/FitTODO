import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:material_ui/material_ui.dart';

typedef AppColors = ColorScheme Function(Brightness brightness);

/// Teal, where the system has no colors.
ColorScheme ownColors(Brightness brightness) => ColorScheme.fromSeed(
  seedColor: const Color(0xFF0F766E),
  brightness: brightness,
);

/// The palette of the wallpaper from Android 12 on, the accent color on
/// Windows and [ownColors] everywhere else.
Future<AppColors> systemColors() async {
  try {
    if (await DynamicColorPlugin.getCorePalette() case final palette?) {
      return (brightness) => palette.toColorScheme(brightness: brightness);
    }
    if (await DynamicColorPlugin.getAccentColor() case final accent?) {
      return (brightness) =>
          ColorScheme.fromSeed(seedColor: accent, brightness: brightness);
    }
  } on PlatformException {
    // Colors are no reason not to start.
  }
  return ownColors;
}

/// Green through yellow to red, faint without any urgency.
Color urgencyColor(double score, ColorScheme scheme) => score < 1
    ? scheme.outlineVariant.withValues(alpha: .4)
    : HSVColor.fromAHSV(1, 120 * (1 - score / 100), .75, .85).toColor();

ThemeData appTheme(ColorScheme scheme) {
  final outline = BorderSide(
    color: scheme.outlineVariant.withValues(alpha: .6),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surfaceContainerLowest,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: outline,
      ),
    ),
    chipTheme: ChipThemeData(
      side: outline,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      scrolledUnderElevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
