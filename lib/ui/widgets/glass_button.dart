import 'dart:ui' show ImageFilter;

import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:material_ui/material_ui.dart';

/// Translucent blurred chrome that floats over artworks: 60% surface,
/// backdrop blur and a hairline border, in a pill shape.
class GlassSurface extends StatelessWidget {
  const GlassSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipPath(
      clipper: const ShapeBorderClipper(shape: StadiumBorder()),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppGlass.blurSigma,
          sigmaY: AppGlass.blurSigma,
        ),
        child: Material(
          color: colors.surface.withValues(alpha: AppGlass.opacity),
          shape: StadiumBorder(
            side: BorderSide(
              color: colors.outline,
              width: AppGlass.borderWidth,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A round glass button with an icon, e.g. Back or Close over an image.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;

  /// Shown on long press and read by screen readers.
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: IconButton(
        icon: Icon(icon, size: AppSizes.navIcon),
        tooltip: tooltip,
        color: Theme.of(context).colorScheme.onSurface,
        onPressed: onPressed,
      ),
    );
  }
}
