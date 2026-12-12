import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:material_ui/material_ui.dart';

/// An artwork in a masonry grid: the image in its true proportions, then
/// the artist and the title in italic serif.
class ArtworkCard extends StatelessWidget {
  const ArtworkCard({
    required this.artwork,
    required this.onTap,
    this.heroTag,
    super.key,
  });

  final Artwork artwork;
  final VoidCallback onTap;

  /// The image flies to the artwork page under this tag.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: describeArtwork(artwork),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArtworkHero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.lg),
                ),
                child: AspectRatio(
                  aspectRatio: artwork.displayRatio,
                  child: ArtworkImage(artwork: artwork),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: ArtworkCaption(artwork: artwork),
            ),
          ],
        ),
      ),
    );
  }
}

/// Artist in sans serif, title in italic serif, as in the design.
class ArtworkCaption extends StatelessWidget {
  const ArtworkCaption({
    required this.artwork,
    this.showDate = false,
    super.key,
  });

  final Artwork artwork;

  /// Adds ", 1906" after the title, not in italic.
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        if (artwork.artistName.isNotEmpty)
          Text(
            artwork.artistName,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: artwork.title,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              if (showDate && artwork.dateDisplay.isNotEmpty)
                TextSpan(
                  text: ', ${artwork.dateDisplay}',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
          style: theme.textTheme.titleLarge,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
