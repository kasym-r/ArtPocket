import 'package:artpocket/data/api/artwork_dto.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'art_api.g.dart';

/// The only artwork fields we ask the API for.
const artworkFields =
    'id,title,artist_display,date_display,image_id,description,'
    'medium_display,thumbnail,color,term_titles';

/// Art Institute of Chicago API. Retrofit generates the HTTP code.
@RestApi()
abstract class ArtApi {
  factory ArtApi(Dio dio) = _ArtApi;

  /// The museum's own highlights (`is_boosted`), not the whole raw catalogue.
  @GET('artworks/search?query[term][is_boosted]=true')
  Future<ArtworkListResponse> getHighlights({
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('fields') String fields = artworkFields,
  });

  @GET('artworks/{id}')
  Future<ArtworkResponse> getArtwork(
    @Path('id') int id, {
    @Query('fields') String fields = artworkFields,
  });

  @GET('artworks/search')
  Future<ArtworkListResponse> searchArtworks({
    @Query('q') required String query,
    @Query('page') required int page,
    @Query('limit') required int limit,
    @Query('fields') String fields = artworkFields,
  });
}
