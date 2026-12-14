import 'dart:async';
import 'dart:math';

import 'package:artpocket/background/notification_service.dart';
import 'package:artpocket/data/api/art_api.dart';
import 'package:artpocket/data/api/artwork_dto.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/discover/discover_state.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;

/// A new, empty database in memory for every test.
AppDatabase memoryDatabase() => AppDatabase(NativeDatabase.memory());

/// Ends a widget test that used [db]. The order matters: removing the
/// widgets cancels their database streams, drift finishes the cancel on a
/// (fake) timer, and only then can the database close without waiting forever.
Future<void> closeTestDatabase(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await db.close();
}

/// Builds an artwork as the API would send it. Every artwork has its own
/// image, unless [imageId] is given; [hasImage] false means no image.
ArtworkDto artworkDto(
  int id, {
  String? title,
  String? artist = 'Claude Monet\nFrench, 1840–1926',
  String? imageId,
  bool hasImage = true,
  List<String> termTitles = const [],
}) {
  return ArtworkDto(
    id: id,
    title: title ?? 'Artwork $id',
    artistDisplay: artist,
    dateDisplay: '1906',
    imageId: hasImage ? imageId ?? 'image-$id' : null,
    description: '<p>A quiet pond.</p>',
    mediumDisplay: 'Oil on canvas',
    thumbnail: const ThumbnailDto(altText: 'A pond', width: 800, height: 1000),
    color: const ColorDto(hue: 197, saturation: 41, lightness: 37),
    termTitles: termTitles,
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
  Future<ArtworkListResponse> getHighlights({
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

/// Remembers the notifications instead of showing them.
class FakeNotificationService implements NotificationService {
  final List<Artwork> shown = [];
  bool permissionGranted = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> showArtwork(Artwork artwork) async => shown.add(artwork);
}

/// Always chooses the first page and the first artwork.
class FirstChoiceRandom extends Fake implements Random {
  @override
  int nextInt(int max) => 0;
}

/// Replaces the image cache in widget tests. Images never finish loading,
/// so the `lqip` preview stays on screen and nothing goes to the network.
class FakeImageCacheManager extends Fake implements BaseCacheManager {
  /// The headers of every requested image, by address.
  final Map<String, Map<String, String>?> requests = {};

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    requests[url] = headers;
    // Never emits and never closes: the image stays "loading".
    return StreamController<FileResponse>().stream;
  }
}

/// Counts the lifecycle calls instead of searching.
class RecordingSearchNotifier extends SearchNotifier {
  int pauses = 0, resumes = 0;

  @override
  void pause() => pauses++;
  @override
  void resume() => resumes++;
}

/// Counts the refresh checks and never touches the network or database.
class RecordingDiscoverNotifier extends DiscoverNotifier {
  int staleChecks = 0;

  @override
  DiscoverState build() => const DiscoverLoading();

  @override
  Future<void> refreshIfStale({DateTime? now}) async => staleChecks++;
}
