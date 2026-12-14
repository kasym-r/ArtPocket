import 'dart:math';

import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/artwork/widgets/artwork_header.dart';
import 'package:artpocket/ui/artwork/widgets/more_by_artist.dart';
import 'package:artpocket/ui/collections/widgets/add_to_collection_sheet.dart';
import 'package:artpocket/ui/artwork/widgets/wide_artwork_layout.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A very tall painting may take at most this part of the screen height.
const _maxImageHeightFraction = 0.7;

/// The loaded artwork page: image, attribution, the save button, the
/// description and other works by the same artist.
class ArtworkDetails extends StatelessWidget {
  const ArtworkDetails({required this.artwork, this.heroTag, super.key});

  final Artwork artwork;

  /// The tag of the list image that flies into the header.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    if (AppLayout.isWide(context)) {
      return WideArtworkLayout(
        image: ArtworkHeader(
          artwork: artwork,
          heroTag: heroTag,
          fadesIntoPage: false,
        ),
        details: CustomScrollView(slivers: [_Information(artwork: artwork)]),
      );
    }
    final screen = MediaQuery.sizeOf(context);
    final imageHeight = min(
      screen.width / artwork.displayRatio,
      screen.height * _maxImageHeightFraction,
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: imageHeight,
            child: ArtworkHeader(artwork: artwork, heroTag: heroTag),
          ),
        ),
        _Information(artwork: artwork),
      ],
    );
  }
}

/// Everything except the image, as a sliver.
class _Information extends StatelessWidget {
  const _Information({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.lg,
        AppSpacing.pageMargin,
        AppSpacing.section,
      ),
      sliver: SliverList.list(
        children: [
          _Attribution(artwork: artwork),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () => showAddToCollectionSheet(context, artwork),
            child: const Text('Add to collection'),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(height: 1),
          if (artwork.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Text(artwork.description, style: theme.textTheme.bodyLarge),
          ],
          const SizedBox(height: AppSpacing.section),
          MoreByArtist(artwork: artwork),
        ],
      ),
    );
  }
}

/// Artist, origin, "Title, 1906" (only the title in italic) and medium.
class _Attribution extends StatelessWidget {
  const _Attribution({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final titleStyle = theme.textTheme.headlineMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        if (artwork.artistName.isNotEmpty)
          Text(artwork.artistName, style: theme.textTheme.titleMedium),
        if (artwork.artistOrigin.isNotEmpty)
          Text(artwork.artistOrigin, style: secondary),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: artwork.title,
                  style: titleStyle?.copyWith(fontStyle: FontStyle.italic),
                ),
                if (artwork.dateDisplay.isNotEmpty)
                  TextSpan(text: ', ${artwork.dateDisplay}', style: titleStyle),
              ],
            ),
          ),
        ),
        if (artwork.medium.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(artwork.medium, style: secondary),
        ],
      ],
    );
  }
}
