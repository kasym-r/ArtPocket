import 'package:artpocket/data/api/artwork_dto.dart';
import 'package:artpocket/data/models/artwork.dart';

/// Whole words that describe nudity, in any letter case.
final _nudityWords = RegExp(
  r'\b(nudes?|nudity|naked|topless|unclothed|erotic\w*)\b',
  caseSensitive: false,
);

extension ArtworkDtoFilter on ArtworkDto {
  /// Only artworks with an image and without nudity are stored in lists.
  bool get isSuitable => imageId != null && !_mentionsNudity;

  /// Checks the museum's tags and texts. It cannot find nudity that the
  /// museum did not describe.
  bool get _mentionsNudity => [
    title,
    description,
    thumbnail?.altText,
    ...?termTitles,
  ].nonNulls.any(_nudityWords.hasMatch);
}

extension ArtworkListFilter on List<Artwork> {
  /// The museum sometimes has the same picture under two ids. Keeps only the
  /// first artwork with each image.
  List<Artwork> withoutRepeatedImages() {
    final seenImages = <String?>{};
    return where((artwork) => seenImages.add(artwork.imageId)).toList();
  }
}
