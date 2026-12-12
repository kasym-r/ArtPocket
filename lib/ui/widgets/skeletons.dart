import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:material_ui/material_ui.dart';

/// Size of the text bars under a skeleton card.
const _artistBarWidth = 96.0;
const _artistBarHeight = 12.0;
const _titleBarWidth = 128.0;
const _titleBarHeight = 20.0;

/// A placeholder shape in the surface colours. It does not pulse:
/// the design keeps everything calm.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    this.width,
    this.height,
    this.radius = AppRadius.md,
    this.strong = false,
    super.key,
  });

  final double? width;
  final double? height;
  final double radius;

  /// Uses the brighter container colour, e.g. for text bars.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: strong ? colors.surfaceContainerHigh : colors.surfaceContainer,
        borderRadius: BorderRadius.all(Radius.circular(radius)),
      ),
    );
  }
}

/// The shape of an [ArtworkCard] while the feed loads.
class ArtworkCardSkeleton extends StatelessWidget {
  const ArtworkCardSkeleton({required this.aspectRatio, super.key});

  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        AspectRatio(
          aspectRatio: aspectRatio,
          child: const SkeletonBox(radius: AppRadius.lg),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              SkeletonBox(
                width: _artistBarWidth,
                height: _artistBarHeight,
                radius: _artistBarHeight,
              ),
              SkeletonBox(
                width: _titleBarWidth,
                height: _titleBarHeight,
                radius: _titleBarHeight,
                strong: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
