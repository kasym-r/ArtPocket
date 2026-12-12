import 'package:artpocket/data/api/art_api.dart';
import 'package:artpocket/data/api/artwork_dto.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';

/// A new, empty database in memory for every test.
AppDatabase memoryDatabase() => AppDatabase(NativeDatabase.memory());

/// Builds an artwork as the API would send it.
ArtworkDto artworkDto(
  int id, {
  String? title,
  String? artist = 'Claude Monet\nFrench, 1840–1926',
  String? imageId = 'image',
}) {
  return ArtworkDto(
    id: id,
    title: title ?? 'Artwork $id',
    artistDisplay: artist,
    dateDisplay: '1906',
    imageId: imageId,
    description: '<p>A quiet pond.</p>',
    mediumDisplay: 'Oil on canvas',
    thumbnail: const ThumbnailDto(altText: 'A pond', width: 800, height: 1000),
    color: const ColorDto(hue: 197, saturation: 41, lightness: 37),
  );
}

/// Replaces the real API in tests. Set [fail] to simulate no internet.
class FakeArtApi implements ArtApi {
  FakeArtApi([this.artworks = const []]);

  List<ArtworkDto> artworks;
  bool fail = false;

  /// How many requests were made.
  int callCount = 0;

  @override
  Future<ArtworkListResponse> getArtworks({
    required int page,
    required int limit,
    String fields = artworkFields,
  }) async {
    _registerCall();
    return ArtworkListResponse(data: _page(artworks, page, limit));
  }

  @override
  Future<ArtworkResponse> getArtwork(
    int id, {
    String fields = artworkFields,
  }) async {
    _registerCall();
    for (final artwork in artworks) {
      if (artwork.id == id) return ArtworkResponse(data: artwork);
    }
    throw _notFound();
  }

  @override
  Future<ArtworkListResponse> searchArtworks({
    required String query,
    required int page,
    required int limit,
    String fields = artworkFields,
  }) async {
    _registerCall();
    final text = query.toLowerCase();
    final matches = artworks
        .where(
          (artwork) => '${artwork.title} ${artwork.artistDisplay}'
              .toLowerCase()
              .contains(text),
        )
        .toList();
    return ArtworkListResponse(data: _page(matches, page, limit));
  }

  void _registerCall() {
    callCount++;
    if (fail) {
      throw DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'No internet',
      );
    }
  }

  DioException _notFound() {
    final request = RequestOptions();
    return DioException.badResponse(
      statusCode: 404,
      requestOptions: request,
      response: Response(requestOptions: request, statusCode: 404),
    );
  }

  List<ArtworkDto> _page(List<ArtworkDto> items, int page, int limit) =>
      items.skip((page - 1) * limit).take(limit).toList();
}
