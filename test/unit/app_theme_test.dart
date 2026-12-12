import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/theme/app_colors.dart';
import 'package:artpocket/ui/theme/app_text_styles.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG contrast ratio of two colours, from 1 to 21.
double contrast(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = identical(lighter, a) ? b : a;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

/// WCAG AA for normal text.
const minTextContrast = 4.5;

/// Checks every text colour against the background it is drawn on.
void expectReadable(ThemeData theme) {
  final scheme = theme.colorScheme;
  final pairs = {
    'onSurface on surface': (scheme.onSurface, scheme.surface),
    'onSurfaceVariant on surface': (scheme.onSurfaceVariant, scheme.surface),
    'onSurface on surfaceContainer': (
      scheme.onSurface,
      scheme.surfaceContainer,
    ),
    'onPrimary on primary': (scheme.onPrimary, scheme.primary),
    'onError on error': (scheme.onError, scheme.error),
    'reading text on surface': (
      theme.textTheme.bodyLarge!.color!,
      scheme.surface,
    ),
  };
  pairs.forEach((name, pair) {
    expect(
      contrast(pair.$1, pair.$2),
      greaterThanOrEqualTo(minTextContrast),
      reason: name,
    );
  });
}

Artwork tinted(double hue, double saturation, double lightness) => Artwork(
  id: 1,
  title: 'Water Lilies',
  colorHue: hue,
  colorSaturation: saturation,
  colorLightness: lightness,
);

void main() {
  test('light and dark themes use the exact design colours', () {
    final dark = AppTheme.dark.colorScheme;
    final light = AppTheme.light.colorScheme;

    expect(dark.surface, const Color(0xFF101418));
    expect(dark.onSurface, const Color(0xFFF2F0EB));
    expect(dark.surfaceContainer, const Color(0xFF1A2026));
    expect(dark.outline, const Color(0xFF2A323A));
    expect(light.surface, const Color(0xFFF6F4EF));
    expect(light.onSurface, const Color(0xFF1B1E22));
    expect(light.onSurfaceVariant, const Color(0xFF5E646B));
    expect(AppTheme.dark.useMaterial3, isTrue);
  });

  test('text in the light and dark themes has enough contrast', () {
    expectReadable(AppTheme.light);
    expectReadable(AppTheme.dark);
  });

  test('artwork themes keep enough contrast for any colour', () {
    final artworks = [
      tinted(197, 41, 37), // cool blue, like a Monet pond
      tinted(0, 80, 40), // deep red, like a Rothko
      tinted(50, 90, 85), // pale yellow
      tinted(120, 10, 5), // almost black
    ];
    for (final artwork in artworks) {
      expectReadable(AppTheme.forArtwork(artwork, Brightness.light));
      expectReadable(AppTheme.forArtwork(artwork, Brightness.dark));
    }
  });

  test('the artwork colour tints the theme', () {
    final theme = AppTheme.forArtwork(tinted(0, 80, 40), Brightness.dark);

    expect(theme.colorScheme.primary, isNot(AppColors.darkScheme.primary));
    expect(theme.colorScheme.brightness, Brightness.dark);
  });

  test('an artwork without a colour gets the normal theme', () {
    const artwork = Artwork(id: 1, title: 'Untitled');

    expect(AppTheme.seedColorOf(artwork), isNull);
    expect(
      AppTheme.forArtwork(artwork, Brightness.dark).colorScheme.surface,
      AppColors.darkScheme.surface,
    );
  });

  test('the HSL colour from the API becomes the seed colour', () {
    final seed = AppTheme.seedColorOf(tinted(0, 100, 50));

    expect(seed, const Color(0xFFFF0000));
  });

  test('text is never smaller than 12 and uses the bundled fonts', () {
    final textTheme = AppTheme.dark.textTheme;
    final styles = [
      textTheme.displayLarge!,
      textTheme.headlineLarge!,
      textTheme.headlineMedium!,
      textTheme.headlineSmall!,
      textTheme.titleLarge!,
      textTheme.titleMedium!,
      textTheme.bodyLarge!,
      textTheme.bodyMedium!,
      textTheme.bodySmall!,
      textTheme.labelLarge!,
      textTheme.labelSmall!,
    ];

    for (final style in styles) {
      expect(style.fontSize, greaterThanOrEqualTo(12));
    }
    expect(textTheme.headlineMedium!.fontFamily, AppFonts.serifDisplay);
    expect(textTheme.titleLarge!.fontFamily, AppFonts.serif);
    expect(textTheme.labelLarge!.fontFamily, AppFonts.sans);
  });

  test('buttons have 48 dp tap targets', () {
    final style = AppTheme.light.filledButtonTheme.style!;

    expect(style.minimumSize!.resolve({}), const Size(48, 48));
    expect(AppTheme.light.materialTapTargetSize, MaterialTapTargetSize.padded);
  });
}
