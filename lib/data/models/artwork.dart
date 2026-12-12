const _iiifBaseUrl = 'https://www.artic.edu/iiif/2';
const _minDisplayRatio = 0.5;
const _maxDisplayRatio = 1.8;
const _defaultDisplayRatio = 0.8;

/// An artwork as the app uses it. It knows nothing about JSON or drift.
class Artwork {
  const Artwork({
    required this.id,
    required this.title,
    this.artist = '',
    this.dateDisplay = '',
    this.description = '',
    this.medium = '',
    this.imageId,
    this.altText,
    this.lqip,
    this.aspectRatio,
    this.colorHue,
    this.colorSaturation,
    this.colorLightness,
    this.pickedAt,
  });

  final int id;
  final String title;

  /// Name and origin together, as the API sends them.
  final String artist;
  final String dateDisplay;
  final String description;
  final String medium;
  final String? imageId;
  final String? altText;

  /// Tiny base64 preview, shown while the real image loads.
  final String? lqip;
  final double? aspectRatio;

  /// Dominant colour: hue 0-360, saturation and lightness 0-100.
  final double? colorHue;
  final double? colorSaturation;
  final double? colorLightness;
  final DateTime? pickedAt;

  /// "Claude Monet"
  String get artistName => _splitArtist().name;

  /// "French, 1840–1926", or an empty string.
  String get artistOrigin => _splitArtist().origin;

  /// Limits very tall and very wide images, so cards keep a usable size.
  double get displayRatio => (aspectRatio ?? _defaultDisplayRatio).clamp(
    _minDisplayRatio,
    _maxDisplayRatio,
  );

  /// Image address for the given [width] in pixels. Null: there is no image.
  String? imageUrl(int width) => imageId == null
      ? null
      : '$_iiifBaseUrl/$imageId/full/$width,/0/default.jpg';

  /// The API uses two formats:
  /// "Claude Monet\nFrench, 1840–1926" and "Claude Monet (French, 1840–1926)".
  ({String name, String origin}) _splitArtist() {
    final text = artist.trim();
    final lineEnd = text.indexOf('\n');
    if (lineEnd != -1) {
      return (
        name: text.substring(0, lineEnd).trim(),
        origin: text.substring(lineEnd + 1).trim(),
      );
    }
    final bracket = text.indexOf(' (');
    if (bracket != -1 && text.endsWith(')')) {
      return (
        name: text.substring(0, bracket).trim(),
        origin: text.substring(bracket + 2, text.length - 1).trim(),
      );
    }
    return (name: text, origin: '');
  }
}
