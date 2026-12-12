import 'package:artpocket/data/api/artwork_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses all fields', () {
    final dto = ArtworkDto.fromJson({
      'id': 16568,
      'title': 'Water Lilies',
      'artist_display': 'Claude Monet (French, 1840–1926)',
      'date_display': '1906',
      'image_id': '3c27b499',
      'description': '<p>A pond.</p>',
      'medium_display': 'Oil on canvas',
      'thumbnail': {
        'alt_text': 'Painting of a pond',
        'width': 8808,
        'height': 8460,
        'lqip': 'data:image/gif;base64,R0lGOD',
      },
      'color': {'h': 197, 's': 41, 'l': 37.5, 'percentage': 0.08},
    });

    expect(dto.id, 16568);
    expect(dto.title, 'Water Lilies');
    expect(dto.artistDisplay, 'Claude Monet (French, 1840–1926)');
    expect(dto.dateDisplay, '1906');
    expect(dto.imageId, '3c27b499');
    expect(dto.description, '<p>A pond.</p>');
    expect(dto.mediumDisplay, 'Oil on canvas');
    expect(dto.thumbnail?.altText, 'Painting of a pond');
    expect(dto.thumbnail?.width, 8808);
    expect(dto.thumbnail?.height, 8460);
    expect(dto.thumbnail?.lqip, startsWith('data:image'));
    expect(dto.color?.hue, 197);
    expect(dto.color?.saturation, 41);
    expect(dto.color?.lightness, 37.5);
  });

  test('accepts null and missing fields', () {
    final dto = ArtworkDto.fromJson({
      'id': 1,
      'title': null,
      'thumbnail': null,
    });

    expect(dto.id, 1);
    expect(dto.title, isNull);
    expect(dto.thumbnail, isNull);
    expect(dto.color, isNull);
    expect(dto.imageId, isNull);
  });

  test('parses the list and the single response', () {
    final list = ArtworkListResponse.fromJson({
      'data': [
        {'id': 1},
        {'id': 2},
      ],
    });
    final single = ArtworkResponse.fromJson({
      'data': {'id': 3},
    });

    expect(list.data.map((artwork) => artwork.id), [1, 2]);
    expect(single.data.id, 3);
  });
}
