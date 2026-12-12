import 'dart:math' show pi;

import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:material_ui/material_ui.dart';

/// "1 artwork" or "12 artworks".
String artworkCountLabel(int count) =>
    count == 1 ? '1 artwork' : '$count artworks';

/// Size of the whole deck and of one card in it.
const _deckSize = Size(200, 180);
const _cardSize = Size(124, 164);

/// How far the side cards are turned and moved.
const _tiltDegrees = 6.0;
const _sideShift = 40.0;

/// At most three covers are shown.
const _maxCovers = 3;

/// The first artworks of a collection, fanned out like a small deck of
/// postcards. Decorative: the card around it carries the label.
class CoverDeck extends StatelessWidget {
  const CoverDeck({required this.covers, super.key});

  final List<Artwork> covers;

  @override
  Widget build(BuildContext context) {
    final shown = covers.take(_maxCovers).toList();
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: _deckSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (shown.isEmpty) const _DeckCard(),
            for (final (index, artwork) in shown.indexed)
              _Tilted(
                // -1, 0 and 1 for three cards; -0.5 and 0.5 for two; 0 for one.
                position: index - (shown.length - 1) / 2,
                child: _DeckCard(artwork: artwork),
              ),
          ],
        ),
      ),
    );
  }
}

/// Turns a card left (negative [position]), keeps it straight (0) or turns it
/// right (positive), and moves it to the same side.
class _Tilted extends StatelessWidget {
  const _Tilted({required this.position, required this.child});

  final double position;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(position * _sideShift, 0),
      child: Transform.rotate(
        angle: position * _tiltDegrees * pi / 180,
        child: child,
      ),
    );
  }
}

class _DeckCard extends StatelessWidget {
  const _DeckCard({this.artwork});

  /// Null: an empty collection, shown as one blank card.
  final Artwork? artwork;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final image = artwork;
    return Container(
      width: _cardSize.width,
      height: _cardSize.height,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
        border: Border.all(color: colors.outline),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
        child: image == null
            ? const MissingImage()
            : ArtworkImage(artwork: image),
      ),
    );
  }
}
