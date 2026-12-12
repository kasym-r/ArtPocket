import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/di/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The list an artwork was opened from. One artwork can be on the screen
/// twice (in the daily carousel and in the grid). Two Heroes with the same
/// tag on one page break the animation, so the tag includes the source.
enum HeroSource { daily, grid, search, collection, moreBy }

/// What a list hands to the artwork page through the router: the artwork it
/// already shows, so the page can draw it in the first frame and the Hero
/// has somewhere to land, and the source for the tag.
class ArtworkLink {
  const ArtworkLink(this.artwork, this.source);

  final Artwork artwork;
  final HeroSource source;

  String get heroTag => artworkHeroTag(artwork, source);
}

/// The Hero tag of [artwork] in the list [source].
String artworkHeroTag(Artwork artwork, HeroSource source) =>
    'artwork-${source.name}-${artwork.id}';

/// Opens the artwork page with a Hero animation from [source].
extension OpenArtwork on BuildContext {
  void openArtwork(Artwork artwork, HeroSource source) =>
      push(AppRoutes.artwork(artwork.id), extra: ArtworkLink(artwork, source));
}

/// Flies an artwork image between a list and the artwork page. Without a
/// [tag], or when the user turned animations off, it is just [child].
class ArtworkHero extends StatelessWidget {
  const ArtworkHero({required this.tag, required this.child, super.key});

  final String? tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final heroTag = tag;
    if (heroTag == null || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return Hero(
      tag: heroTag,
      flightShuttleBuilder: _smallImageInFlight,
      child: child,
    );
  }
}

/// In flight, both ways, shows the list's image: it is already loaded,
/// while the large image of the page may still be downloading.
Widget _smallImageInFlight(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final listHero = direction == HeroFlightDirection.push
      ? fromHeroContext.widget
      : toHeroContext.widget;
  return (listHero as Hero).child;
}
