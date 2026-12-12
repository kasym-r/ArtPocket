import 'dart:typed_data';

import 'package:artpocket/data/api/api_headers.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Image widths the museum's image server serves fast.
abstract final class ArtworkImageWidth {
  /// Cards in a two-column grid and small thumbnails.
  static const grid = 400;

  /// Large images: the carousel and the artwork page.
  static const large = 843;

  /// The full-screen viewer, where the user can zoom in.
  static const zoom = 1686;
}

/// The picture of an artwork. Downloaded once, then read from the disk
/// cache. While it loads, the tiny `lqip` preview from the API is shown.
class ArtworkImage extends ConsumerWidget {
  const ArtworkImage({
    required this.artwork,
    this.width = ArtworkImageWidth.grid,
    this.fit = BoxFit.cover,
    super.key,
  });

  final Artwork artwork;

  /// Width in pixels requested from the server.
  final int width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = artwork.imageUrl(width);
    final label = artwork.altText ?? describeArtwork(artwork);
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: url == null
          ? const MissingImage()
          : CachedNetworkImage(
              imageUrl: url,
              cacheManager: ref.watch(imageCacheManagerProvider),
              // Without this header the image server answers 403.
              httpHeaders: artApiHeaders,
              fit: fit,
              placeholder: (context, url) => LqipPreview(lqip: artwork.lqip),
              errorWidget: (context, url, error) => const MissingImage(),
            ),
    );
  }
}

/// "Water Lilies by Claude Monet", or only the title if the artist is unknown.
String describeArtwork(Artwork artwork) => artwork.artistName.isEmpty
    ? artwork.title
    : '${artwork.title} by ${artwork.artistName}';

/// The tiny blurry preview sent by the API as a `data:` address.
class LqipPreview extends StatelessWidget {
  const LqipPreview({required this.lqip, super.key});

  final String? lqip;

  @override
  Widget build(BuildContext context) {
    final bytes = _decode(lqip);
    if (bytes == null) return const MissingImage(showIcon: false);
    return Image.memory(
      bytes,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      filterQuality: FilterQuality.low,
    );
  }

  /// Null when there is no preview or it cannot be read.
  static Uint8List? _decode(String? lqip) {
    if (lqip == null) return null;
    try {
      return UriData.parse(lqip).contentAsBytes();
    } on FormatException {
      return null;
    }
  }
}

/// Shown when an artwork has no image or it failed to load.
class MissingImage extends StatelessWidget {
  const MissingImage({this.showIcon = true, super.key});

  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainer,
      child: showIcon
          ? Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                size: AppSizes.stateIcon,
                color: colors.onSurfaceVariant,
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
