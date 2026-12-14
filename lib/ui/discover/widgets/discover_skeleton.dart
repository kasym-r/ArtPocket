import 'package:artpocket/ui/discover/widgets/carousel_layout.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/skeletons.dart';
import 'package:material_ui/material_ui.dart';

/// Chip placeholders of different widths, like real topic names.
const _chipWidths = [112.0, 80.0, 96.0];
const _chipHeight = 36.0;

/// Image proportions of the grid placeholders, from discover_loading.html.
const _leftColumnRatios = [3 / 2, 3 / 2];
const _rightColumnRatios = [16 / 9, 3 / 4];

/// The shape of the Discover feed while the first page loads.
class DiscoverSkeleton extends StatelessWidget {
  const DiscoverSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading artworks',
      excludeSemantics: true,
      // Not scrollable: it only fills the screen until the data arrives.
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.section,
          children: [
            const _CarouselSkeleton(),
            Row(
              spacing: AppSpacing.sm,
              children: [
                for (final chipWidth in _chipWidths)
                  SkeletonBox(
                    width: chipWidth,
                    height: _chipHeight,
                    radius: _chipHeight,
                  ),
              ],
            ),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Expanded(child: _SkeletonColumn(ratios: _leftColumnRatios)),
                Expanded(child: _SkeletonColumn(ratios: _rightColumnRatios)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CarouselSkeleton extends StatelessWidget {
  const _CarouselSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // The carousel itself has no margins on the sides.
        final pageWidth = constraints.maxWidth + 2 * AppSpacing.pageMargin;
        final size = CarouselLayout.of(context, pageWidth).cardSize;
        return SkeletonBox(
          width: size.width,
          height: size.height,
          radius: AppRadius.xl,
        );
      },
    );
  }
}

class _SkeletonColumn extends StatelessWidget {
  const _SkeletonColumn({required this.ratios});

  final List<double> ratios;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.xl,
      children: [
        for (final ratio in ratios) ArtworkCardSkeleton(aspectRatio: ratio),
      ],
    );
  }
}
