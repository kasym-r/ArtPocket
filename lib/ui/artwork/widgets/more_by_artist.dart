import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/artwork/artwork_notifier.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Size of one small card in the row.
const _cardWidth = 150.0;
const _imageRatio = 4 / 3;
const _rowHeight = 200.0;

/// "More by Claude Monet": other stored works by the same artist, in a lazy
/// horizontal row. Hidden when there are none.
class MoreByArtist extends ConsumerWidget {
  const MoreByArtist({required this.artwork, super.key});

  final Artwork artwork;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = artwork.artistName;
    if (name.isEmpty) return const SizedBox.shrink();
    final others =
        ref
            .watch(
              moreByArtistProvider((artistName: name, excludingId: artwork.id)),
            )
            .valueOrNull ??
        const <Artwork>[];
    if (others.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Semantics(
          header: true,
          child: Text(
            'More by $name',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(
          height: _rowHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: others.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) => _SmallCard(artwork: others[index]),
          ),
        ),
      ],
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: artwork.title,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.openArtwork(artwork, HeroSource.moreBy),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
        child: SizedBox(
          width: _cardWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              ArtworkHero(
                tag: artworkHeroTag(artwork, HeroSource.moreBy),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.md),
                  ),
                  child: AspectRatio(
                    aspectRatio: _imageRatio,
                    child: ArtworkImage(artwork: artwork),
                  ),
                ),
              ),
              Text(
                artwork.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (artwork.dateDisplay.isNotEmpty)
                Text(
                  artwork.dateDisplay,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
