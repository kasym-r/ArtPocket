import 'package:artpocket/data/api/artwork_dto.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:drift/drift.dart';

const _untitled = 'Untitled';
const _htmlEntities = {
  '&nbsp;': ' ',
  '&quot;': '"',
  '&#39;': "'",
  '&lt;': '<',
  '&gt;': '>',
  // Last, so that "&amp;lt;" is not decoded twice.
  '&amp;': '&',
};

/// API -> database.
extension ArtworkDtoMapper on ArtworkDto {
  /// [feedOrder] and [pickedAt] are written only when they are given, so
  /// updating a stored artwork never erases them.
  ArtworksCompanion toCompanion({int? feedOrder, DateTime? pickedAt}) {
    return ArtworksCompanion.insert(
      id: Value(id),
      title: title ?? _untitled,
      artist: Value(artistDisplay ?? ''),
      dateDisplay: Value(dateDisplay ?? ''),
      description: Value(htmlToPlainText(description ?? '')),
      medium: Value(mediumDisplay ?? ''),
      imageId: Value(imageId),
      altText: Value(thumbnail?.altText),
      lqip: Value(thumbnail?.lqip),
      aspectRatio: Value(_aspectRatio),
      colorHue: Value(color?.hue?.toDouble()),
      colorSaturation: Value(color?.saturation?.toDouble()),
      colorLightness: Value(color?.lightness?.toDouble()),
      fetchedAt: DateTime.now(),
      feedOrder: Value.absentIfNull(feedOrder),
      pickedAt: Value.absentIfNull(pickedAt),
    );
  }

  double? get _aspectRatio {
    final width = thumbnail?.width ?? 0;
    final height = thumbnail?.height ?? 0;
    return width > 0 && height > 0 ? width / height : null;
  }
}

/// Database -> app.
extension ArtworkRowMapper on ArtworkRow {
  Artwork toModel() {
    return Artwork(
      id: id,
      title: title,
      artist: artist,
      dateDisplay: dateDisplay,
      description: description,
      medium: medium,
      imageId: imageId,
      altText: altText,
      lqip: lqip,
      aspectRatio: aspectRatio,
      colorHue: colorHue,
      colorSaturation: colorSaturation,
      colorLightness: colorLightness,
      pickedAt: pickedAt,
    );
  }
}

/// Removes HTML tags and keeps an empty line between paragraphs.
String htmlToPlainText(String html) {
  var text = html
      .replaceAll(RegExp(r'</p>\s*'), '\n\n')
      .replaceAll(RegExp(r'<br\s*/?>'), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '');
  for (final MapEntry(:key, :value) in _htmlEntities.entries) {
    text = text.replaceAll(key, value);
  }
  return text.trim();
}
