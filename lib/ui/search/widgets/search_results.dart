import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/artwork_row.dart';
import 'package:material_ui/material_ui.dart';

/// A lazy list of found artworks: only the rows near the screen are built.
class SearchResults extends StatelessWidget {
  const SearchResults({
    required this.artworks,
    this.showRefreshFailed = false,
    super.key,
  });

  final List<Artwork> artworks;

  /// The newest search failed, so these results belong to an older one.
  final bool showRefreshFailed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showRefreshFailed)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.sm,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                "Couldn't update the results. Showing the last ones.",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            // Scrolling the results hides the keyboard.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(
              bottom: AppSizes.scrollBottomPadding,
            ),
            itemCount: artworks.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              indent: AppSpacing.pageMargin,
              endIndent: AppSpacing.pageMargin,
            ),
            itemBuilder: (context, index) {
              final artwork = artworks[index];
              return ArtworkRow(
                key: ValueKey(artwork.id),
                artwork: artwork,
                heroTag: artworkHeroTag(artwork, HeroSource.search),
                onTap: () => context.openArtwork(artwork, HeroSource.search),
              );
            },
          ),
        ),
      ],
    );
  }
}
