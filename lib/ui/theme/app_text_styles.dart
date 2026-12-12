import 'package:material_ui/material_ui.dart';

/// Font families bundled in assets/fonts (registered in pubspec.yaml).
abstract final class AppFonts {
  /// Headings and artwork titles below 28 px.
  static const serif = 'Newsreader';

  /// Newsreader cut for large sizes, 28 px and up.
  static const serifDisplay = 'Newsreader Display';

  /// UI chrome, artist names, buttons.
  static const sans = 'Schibsted Grotesk';
}

/// Letter spacing of large serif text: -0.5% of the font size.
const _tightTracking = -0.005;

/// The typography of design/DESIGN.md as a Material [TextTheme].
/// Colours come from the colour scheme, except the reading colour of
/// long descriptions ([TextTheme.bodyLarge]).
abstract final class AppTextStyles {
  static TextTheme textTheme({required Color readingColor}) {
    return TextTheme(
      // display-lg
      displayLarge: _serif(AppFonts.serifDisplay, 44, 48, tight: true),
      // display-lg-mobile
      displayMedium: _serif(AppFonts.serifDisplay, 32, 35, tight: true),
      displaySmall: _serif(AppFonts.serifDisplay, 32, 35, tight: true),
      // headline-lg
      headlineLarge: _serif(AppFonts.serifDisplay, 36, 39, tight: true),
      // headline-lg-mobile
      headlineMedium: _serif(AppFonts.serifDisplay, 28, 31, tight: true),
      // headline-md
      headlineSmall: _serif(AppFonts.serif, 22, 25, tight: true),
      // title-lg
      titleLarge: _serif(AppFonts.serif, 19, 22),
      // title-sm
      titleMedium: _sans(14, 18, FontWeight.w500),
      titleSmall: _sans(14, 18, FontWeight.w500),
      // editorial-prose: artwork descriptions.
      bodyLarge: _serif(
        AppFonts.serif,
        17,
        17 * 1.6,
      ).copyWith(color: readingColor),
      // body-md
      bodyMedium: _sans(14, 20, FontWeight.w400),
      bodySmall: _sans(12, 16, FontWeight.w400),
      // label-lg: buttons.
      labelLarge: _sans(13, 16, FontWeight.w600),
      // label-sm
      labelMedium: _sans(12, 15, FontWeight.w500),
      labelSmall: _sans(12, 15, FontWeight.w500),
    );
  }

  static TextStyle _serif(
    String family,
    double size,
    double lineHeight, {
    bool tight = false,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: FontWeight.w400,
      letterSpacing: tight ? size * _tightTracking : 0,
    );
  }

  static TextStyle _sans(double size, double lineHeight, FontWeight weight) {
    return TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: 0,
    );
  }
}
