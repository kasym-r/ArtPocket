import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_card.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:material_ui/material_ui.dart';

/// An artwork in a list: a square thumbnail with the artist and the title.
/// Used by search results and collections.
class ArtworkRow extends StatelessWidget {
  const ArtworkRow({
    required this.artwork,
    required this.onTap,
    this.trailing,
    this.heroTag,
    super.key,
  });

  final Artwork artwork;
  final VoidCallback onTap;

  /// The thumbnail flies to the artwork page under this tag.
  final String? heroTag;

  /// An optional action at the end, e.g. a remove button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              // The row reads as one button; the action keeps its own label.
              Expanded(
                child: Semantics(
                  button: true,
                  label: describeArtwork(artwork),
                  excludeSemantics: true,
                  child: Row(
                    spacing: AppSpacing.md,
                    children: [
                      ArtworkHero(
                        tag: heroTag,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(AppRadius.base),
                          ),
                          child: SizedBox.square(
                            dimension: AppSizes.rowThumbnail,
                            child: ArtworkImage(artwork: artwork),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ArtworkCaption(artwork: artwork, showDate: true),
                      ),
                    ],
                  ),
                ),
              ),
              // The `?` adds the widget only when it is not null.
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
