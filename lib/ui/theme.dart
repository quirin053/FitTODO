import 'package:material_ui/material_ui.dart';

const seedColor = Color(0xFF0F766E);

/// Green through yellow to red, faint without any urgency.
Color urgencyColor(double score, ColorScheme scheme) => score < 1
    ? scheme.outlineVariant.withValues(alpha: .4)
    : HSVColor.fromAHSV(1, 120 * (1 - score / 100), .75, .85).toColor();

ThemeData appTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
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
