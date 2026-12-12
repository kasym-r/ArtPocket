import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/skeletons.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder image takes this part of the screen height.
const _imageHeightFraction = 0.5;

/// Widths of the text bars: artist, title, medium.
const _artistBarWidth = 120.0;
const _titleBarWidth = 240.0;
const _mediumBarWidth = 96.0;
const _textBarHeight = 14.0;
const _titleBarHeight = 32.0;

/// The shape of the artwork page while it loads.
class ArtworkSkeleton extends StatelessWidget {
  const ArtworkSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * _imageHeightFraction;
    return Semantics(
      label: 'Loading artwork',
      excludeSemantics: true,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(height: height, radius: 0),
            const Padding(
              padding: EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  SkeletonBox(
                    width: _artistBarWidth,
                    height: _textBarHeight,
                    radius: _textBarHeight,
                  ),
                  SkeletonBox(
                    width: _titleBarWidth,
                    height: _titleBarHeight,
                    radius: _titleBarHeight,
                    strong: true,
                  ),
                  SkeletonBox(
                    width: _mediumBarWidth,
                    height: _textBarHeight,
                    radius: _textBarHeight,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
