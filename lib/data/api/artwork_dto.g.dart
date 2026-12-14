// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artwork_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArtworkDto _$ArtworkDtoFromJson(Map<String, dynamic> json) => ArtworkDto(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String?,
  artistDisplay: json['artist_display'] as String?,
  dateDisplay: json['date_display'] as String?,
  imageId: json['image_id'] as String?,
  description: json['description'] as String?,
  mediumDisplay: json['medium_display'] as String?,
  thumbnail: json['thumbnail'] == null
      ? null
      : ThumbnailDto.fromJson(json['thumbnail'] as Map<String, dynamic>),
  color: json['color'] == null
      ? null
      : ColorDto.fromJson(json['color'] as Map<String, dynamic>),
  termTitles: (json['term_titles'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

ThumbnailDto _$ThumbnailDtoFromJson(Map<String, dynamic> json) => ThumbnailDto(
  altText: json['alt_text'] as String?,
  width: (json['width'] as num?)?.toInt(),
  height: (json['height'] as num?)?.toInt(),
  lqip: json['lqip'] as String?,
);

ColorDto _$ColorDtoFromJson(Map<String, dynamic> json) => ColorDto(
  hue: json['h'] as num?,
  saturation: json['s'] as num?,
  lightness: json['l'] as num?,
);

ArtworkListResponse _$ArtworkListResponseFromJson(Map<String, dynamic> json) =>
    ArtworkListResponse(
      data: (json['data'] as List<dynamic>)
          .map((e) => ArtworkDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

ArtworkResponse _$ArtworkResponseFromJson(Map<String, dynamic> json) =>
    ArtworkResponse(
      data: ArtworkDto.fromJson(json['data'] as Map<String, dynamic>),
    );
