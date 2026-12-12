import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/theme/app_colors.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The API sends saturation and lightness from 0 to 100, Flutter wants 0-1.
const _percent = 100.0;

/// Builds the Material 3 themes of the app.
abstract final class AppTheme {
  /// "Daytime museum".
  static ThemeData get light => _build(AppColors.lightScheme);

  /// "After hours museum".
  static ThemeData get dark => _build(AppColors.darkScheme);

  /// The light or the dark theme.
  static ThemeData forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// A theme tinted with the dominant colour of [artwork]. Without a colour
  /// it is the normal light or dark theme.
  static ThemeData forArtwork(Artwork artwork, Brightness brightness) {
    final seed = seedColorOf(artwork);
    if (seed == null) return forBrightness(brightness);
    return _build(
      ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
    );
  }

  /// The artwork's colour from the API (HSL), or null if it has none.
  static Color? seedColorOf(Artwork artwork) {
    final hue = artwork.colorHue;
    final saturation = artwork.colorSaturation;
    final lightness = artwork.colorLightness;
    if (hue == null || saturation == null || lightness == null) return null;
    return HSLColor.fromAHSL(
      1,
      hue.clamp(0, 360),
      (saturation / _percent).clamp(0, 1),
      (lightness / _percent).clamp(0, 1),
    ).toColor();
  }

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final textTheme = AppTextStyles.textTheme(
      readingColor: isDark ? AppColors.darkReading : AppColors.lightReading,
    );
    const pill = StadiumBorder();
    const minTapSize = Size(AppSizes.minTapTarget, AppSizes.minTapTarget);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(minimumSize: WidgetStatePropertyAll(minTapSize)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minTapSize,
          shape: pill,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minTapSize,
          shape: pill,
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minTapSize,
          shape: pill,
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        side: BorderSide(color: scheme.outline),
        // The selected chip is a filled pill, as in design/screens/Search.png.
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        // Explicit colours: without them the light theme drew white text on
        // a white chip (found by the contrast test).
        labelStyle: textTheme.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline),
    );
  }
}
