import 'package:material_ui/material_ui.dart';

/// Every colour of the app, taken from design/DESIGN.md. Screens never use
/// these directly: they read `Theme.of(context).colorScheme`.
abstract final class AppColors {
  // Dark "after hours museum" palette.
  static const ink = Color(0xFF101418);
  static const inkContainerLow = Color(0xFF14191E);
  static const slate = Color(0xFF1A2026);
  static const slateHigh = Color(0xFF222930);
  static const paper = Color(0xFFF2F0EB);
  static const pewter = Color(0xFFA7AEB5);
  static const darkReading = Color(0xFFD9D6CF);
  static const darkOutline = Color(0xFF2A323A);
  static const darkError = Color(0xFFFFB4AB);
  static const darkOnError = Color(0xFF690005);

  // Light "daytime museum" palette.
  static const lightSurface = Color(0xFFF6F4EF);
  static const lightContainerLow = Color(0xFFEFECE6);
  static const lightContainer = Color(0xFFFFFFFF);
  static const lightContainerHigh = Color(0xFFE8E4DC);
  static const lightOnSurface = Color(0xFF1B1E22);
  static const lightOnSurfaceVariant = Color(0xFF5E646B);
  static const lightReading = Color(0xFF343940);
  static const lightOutline = Color(0xFFDEDAD2);

  // DESIGN.md has no light error colours: these are the Material baseline.
  static const lightError = Color(0xFFBA1A1A);
  static const lightOnError = Color(0xFFFFFFFF);

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: paper,
    onPrimary: ink,
    secondary: slate,
    onSecondary: paper,
    error: darkError,
    onError: darkOnError,
    surface: ink,
    onSurface: paper,
    surfaceContainerLow: inkContainerLow,
    surfaceContainer: slate,
    surfaceContainerHigh: slateHigh,
    onSurfaceVariant: pewter,
    outline: darkOutline,
    outlineVariant: darkOutline,
  );

  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: lightOnSurface,
    onPrimary: lightSurface,
    secondary: lightContainer,
    onSecondary: lightOnSurface,
    error: lightError,
    onError: lightOnError,
    surface: lightSurface,
    onSurface: lightOnSurface,
    surfaceContainerLow: lightContainerLow,
    surfaceContainer: lightContainer,
    surfaceContainerHigh: lightContainerHigh,
    onSurfaceVariant: lightOnSurfaceVariant,
    outline: lightOutline,
    outlineVariant: lightOutline,
  );
}
