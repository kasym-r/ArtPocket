import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/collections/widgets/artwork_save_button.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:material_ui/material_ui.dart';

/// How far the gradient under the text reaches up, in logical pixels.
const _captionTopPadding = 48.0;

/// Room on the right of the caption for the Save button.
const _saveButtonSpace = 112.0;

/// Opacity of the middle of the gradient under the text.
const _gradientMiddleOpacity = 0.95;

/// "Today", "Yesterday" or "3 days ago", counted in calendar days.
String pickedAgoLabel(DateTime pickedAt, DateTime now) {
  // UTC dates: a day is always 24 hours, even on a clock change.
  DateTime day(DateTime time) => DateTime.utc(time.year, time.month, time.day);
  final days = day(now).difference(day(pickedAt)).inDays;
  return switch (days) {
    <= 0 => 'Today',
    1 => 'Yesterday',
    _ => '$days days ago',
  };
}

/// A large artwork of the day: the full image with the date, the artist and
/// the title on a gradient at the bottom.
class DailyPickCard extends StatelessWidget {
  const DailyPickCard({required this.artwork, required this.now, super.key});

  final Artwork artwork;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final pickedAt = artwork.pickedAt;
    final when = pickedAt == null
        ? 'Artwork of the day'
        : pickedAgoLabel(pickedAt, now);
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xl)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            button: true,
            label: '$when: ${describeArtwork(artwork)}',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => context.openArtwork(artwork, HeroSource.daily),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ArtworkHero(
                    tag: artworkHeroTag(artwork, HeroSource.daily),
                    child: ArtworkImage(
                      artwork: artwork,
                      width: ArtworkImageWidth.large,
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: _Caption(artwork: artwork, when: when),
                  ),
                ],
              ),
            ),
          ),
          // Outside the card's label, so it stays a separate button.
          PositionedDirectional(
            end: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: ArtworkSaveButton(artwork: artwork, showLabel: true),
          ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.artwork, required this.when});

  final Artwork artwork;
  final String when;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondary = TextStyle(color: colors.onSurfaceVariant);
    return DecoratedBox(
      decoration: BoxDecoration(
        // The text stays readable on any painting.
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            colors.surface,
            colors.surface.withValues(alpha: _gradientMiddleOpacity),
            colors.surface.withValues(alpha: 0),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          _captionTopPadding,
          _saveButtonSpace,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Text(when, style: theme.textTheme.labelSmall?.merge(secondary)),
            if (artwork.artistName.isNotEmpty)
              Text(
                artwork.artistName,
                style: theme.textTheme.titleMedium?.merge(secondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              artwork.title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
