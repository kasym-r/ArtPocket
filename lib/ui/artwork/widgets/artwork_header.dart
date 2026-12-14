import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/collections/widgets/artwork_save_button.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:artpocket/ui/widgets/glass_button.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Height of the fade from the image into the page.
const _fadeHeight = 80.0;

/// The image edge to edge with glass Back and Save buttons on top. Fills the
/// space it gets. A tap on the image opens the zoom viewer.
class ArtworkHeader extends StatelessWidget {
  const ArtworkHeader({
    required this.artwork,
    this.heroTag,
    this.fadesIntoPage = true,
    super.key,
  });

  final Artwork artwork;
  final String? heroTag;

  /// Fades the bottom edge when the text continues below the image.
  final bool fadesIntoPage;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          button: true,
          label: 'View ${artwork.title} full screen',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.artworkViewer(artwork.id)),
            child: ArtworkHero(
              tag: heroTag,
              child: ArtworkImage(
                artwork: artwork,
                width: ArtworkImageWidth.large,
              ),
            ),
          ),
        ),
        if (fadesIntoPage)
          Align(
            alignment: Alignment.bottomCenter,
            child: IgnorePointer(
              child: Container(
                height: _fadeHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [surface, surface.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GlassIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back',
                  onPressed: () => _goBack(context),
                ),
                ArtworkSaveButton(artwork: artwork),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Opened from a link, the page has nothing below it: go to Discover.
void _goBack(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.discover);
