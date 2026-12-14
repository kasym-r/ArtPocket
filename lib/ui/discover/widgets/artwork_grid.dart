import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_layout.dart';
import 'package:artpocket/ui/widgets/artwork_card.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';

/// Columns of artworks in their true proportions, like a gallery wall.
/// A lazy masonry grid: only the cards near the screen are built.
class ArtworkGrid extends StatelessWidget {
  const ArtworkGrid({required this.artworks, super.key});

  final List<Artwork> artworks;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      sliver: SliverMasonryGrid.count(
        crossAxisCount: AppLayout.artworkColumns(context),
        mainAxisSpacing: AppSpacing.xl,
        crossAxisSpacing: AppSpacing.md,
        childCount: artworks.length,
        itemBuilder: (context, index) {
          final artwork = artworks[index];
          return ArtworkCard(
            // Keeps each card's state with its artwork when the list changes.
            key: ValueKey(artwork.id),
            artwork: artwork,
            heroTag: artworkHeroTag(artwork, HeroSource.grid),
            // A push, not go: Back returns to the same place in the feed.
            onTap: () => context.openArtwork(artwork, HeroSource.grid),
          );
        },
      ),
    );
  }
}
