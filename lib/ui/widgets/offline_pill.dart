import 'dart:ui' show ImageFilter;

import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:material_ui/material_ui.dart';

/// A small glass pill that says the shown data may be old because the last
/// refresh failed, e.g. "Offline. Showing saved artworks."
class OfflinePill extends StatelessWidget {
  const OfflinePill({required this.failure, super.key});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final message = staleDataMessage(failure);
    return Semantics(
      // A screen reader announces the text as soon as it appears.
      liveRegion: true,
      label: message,
      excludeSemantics: true,
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: StadiumBorder()),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppGlass.blurSigma,
            sigmaY: AppGlass.blurSigma,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.surfaceContainer.withValues(
                alpha: AppGlass.opacity,
              ),
              shape: StadiumBorder(
                side: BorderSide(
                  color: colors.outline,
                  width: AppGlass.borderWidth,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  Icon(
                    failure is OfflineFailure
                        ? Icons.cloud_off_outlined
                        : Icons.sync_problem_outlined,
                    size: AppSizes.pillIcon,
                    color: colors.onSurfaceVariant,
                  ),
                  Flexible(
                    child: Text(
                      message,
                      style: theme.textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
