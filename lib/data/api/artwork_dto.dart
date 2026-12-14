import 'package:json_annotation/json_annotation.dart';

part 'artwork_dto.g.dart';

/// One artwork exactly as the API sends it. Any field except [id] can be null.
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ArtworkDto {
  const ArtworkDto({
    required this.id,
    this.title,
    this.artistDisplay,
    this.dateDisplay,
    this.imageId,
    this.description,
    this.mediumDisplay,
    this.thumbnail,
    this.color,
    this.termTitles,
  });

  factory ArtworkDto.fromJson(Map<String, dynamic> json) =>
      _$ArtworkDtoFromJson(json);

  final int id;
  final String? title;
  final String? artistDisplay;
  final String? dateDisplay;
  final String? imageId;
  final String? description;
  final String? mediumDisplay;
  final ThumbnailDto? thumbnail;
  final ColorDto? color;

  /// The museum's tags, e.g. "landscapes".
  final List<String>? termTitles;
}

/// Image size, alternative text and a tiny base64 preview ([lqip]).
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ThumbnailDto {
  const ThumbnailDto({this.altText, this.width, this.height, this.lqip});

  factory ThumbnailDto.fromJson(Map<String, dynamic> json) =>
      _$ThumbnailDtoFromJson(json);

  final String? altText;
  final int? width;
  final int? height;
  final String? lqip;
}

/// Dominant colour: hue 0-360, saturation and lightness 0-100.
@JsonSerializable(createToJson: false)
class ColorDto {
  const ColorDto({this.hue, this.saturation, this.lightness});

  factory ColorDto.fromJson(Map<String, dynamic> json) =>
      _$ColorDtoFromJson(json);

  @JsonKey(name: 'h')
  final num? hue;
  @JsonKey(name: 's')
  final num? saturation;
  @JsonKey(name: 'l')
  final num? lightness;
}

/// Response of the list and search endpoints: `{"data": [...]}`.
@JsonSerializable(createToJson: false)
class ArtworkListResponse {
  const ArtworkListResponse({required this.data});

  factory ArtworkListResponse.fromJson(Map<String, dynamic> json) =>
      _$ArtworkListResponseFromJson(json);

  final List<ArtworkDto> data;
}

/// Response of the single artwork endpoint: `{"data": {...}}`.
@JsonSerializable(createToJson: false)
class ArtworkResponse {
  const ArtworkResponse({required this.data});

  factory ArtworkResponse.fromJson(Map<String, dynamic> json) =>
      _$ArtworkResponseFromJson(json);

  final ArtworkDto data;
}
