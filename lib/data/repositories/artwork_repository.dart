import 'dart:math';

import 'package:artpocket/data/api/art_api.dart';
import 'package:artpocket/data/api/artwork_dto.dart';
import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/data/repositories/artwork_filter.dart';
import 'package:artpocket/data/repositories/artwork_mapper.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

const feedPageSize = 20;
const _searchLimit = 30;
const _sameArtistLimit = 10;
const _recentPicksLimit = 3;

/// The daily artwork is chosen from the first 20 pages of the highlights.
/// The museum has about 425 of them, which is 22 pages.
const _dailyPickPages = 20;
const _notFoundStatus = 404;

/// Offline-first artworks: the API writes into the database, and the app reads
/// only from the database. Methods that use the API throw [AppFailure].
class ArtworkRepository {
  ArtworkRepository(this._api, this._db, {Random? random})
    : _random = random ?? Random();

  final ArtApi _api;
  final AppDatabase _db;
  final Random _random;

  /// The Discover feed without repeated images. Emits a new list after every
  /// change in the database.
  Stream<List<Artwork>> watchFeed() {
    final query = _db.select(_db.artworks)
      ..where((row) => row.feedOrder.isNotNull())
      ..orderBy([(row) => OrderingTerm.asc(row.feedOrder)]);
    return query.watch().map((rows) => _toModels(rows).withoutRepeatedImages());
  }

  /// Downloads one feed page into the database. Page 1 starts a new feed.
  /// Returns false if this was the last page.
  Future<bool> fetchFeedPage(int page) async {
    final response = await _guard(
      () => _api.getHighlights(page: page, limit: feedPageSize),
    );
    final artworks = _suitable(response.data);
    final firstOrder = (page - 1) * feedPageSize;
    await _db.transaction(() async {
      if (page == 1) await _clearFeedOrder();
      for (final (index, dto) in artworks.indexed) {
        await _upsert(dto.toCompanion(feedOrder: firstOrder + index));
      }
    });
    return response.data.length == feedPageSize;
  }

  /// One artwork. Emits null while it is not stored.
  Stream<Artwork?> watchArtwork(int id) =>
      _selectById(id).watchSingleOrNull().map((row) => row?.toModel());

  /// Downloads the artwork only if it is not stored yet.
  Future<void> ensureArtwork(int id) async {
    final stored = await _selectById(id).getSingleOrNull();
    if (stored != null) return;
    final response = await _guard(() => _api.getArtwork(id));
    await _upsert(response.data.toCompanion());
  }

  /// Searches the API and stores the results. Without internet it searches the
  /// stored artworks, and throws [OfflineFailure] if none match.
  Future<List<Artwork>> search(String query) async {
    try {
      final response = await _guard(
        () => _api.searchArtworks(query: query, page: 1, limit: _searchLimit),
      );
      final artworks = _suitable(response.data);
      await _db.transaction(() async {
        for (final dto in artworks) {
          await _upsert(dto.toCompanion());
        }
      });
      return await _readInOrder([for (final dto in artworks) dto.id]);
    } on OfflineFailure {
      final stored = await _searchStored(query);
      if (stored.isEmpty) rethrow;
      return stored;
    }
  }

  /// Other stored artworks by the same artist.
  Stream<List<Artwork>> watchByArtist(
    String artistName, {
    required int excludingId,
  }) {
    if (artistName.isEmpty) return Stream.value(const []);
    final query = _db.select(_db.artworks)
      ..where(
        (row) =>
            row.artist.like('$artistName%') &
            row.id.equals(excludingId).not() &
            row.imageId.isNotNull(),
      )
      ..limit(_sameArtistLimit);
    return query.watch().map(_toModels);
  }

  /// The latest artworks of the day, newest first.
  Stream<List<Artwork>> watchRecentPicks() {
    final query = _db.select(_db.artworks)
      ..where((row) => row.pickedAt.isNotNull())
      ..orderBy([(row) => OrderingTerm.desc(row.pickedAt)])
      ..limit(_recentPicksLimit);
    return query.watch().map(_toModels);
  }

  /// Downloads a random artwork and saves it as the artwork of the day.
  Future<Artwork> pickDailyArtwork() async {
    final page = _random.nextInt(_dailyPickPages) + 1;
    final response = await _guard(
      () => _api.getHighlights(page: page, limit: feedPageSize),
    );
    final artworks = _suitable(response.data);
    if (artworks.isEmpty) throw const NotFoundFailure();
    final picked = artworks[_random.nextInt(artworks.length)];
    await _upsert(picked.toCompanion(pickedAt: DateTime.now()));
    return (await _selectById(picked.id).getSingle()).toModel();
  }

  SimpleSelectStatement<$ArtworksTable, ArtworkRow> _selectById(int id) =>
      _db.select(_db.artworks)..where((row) => row.id.equals(id));

  /// Inserts the artwork, or updates it if the id already exists.
  Future<void> _upsert(ArtworksCompanion artwork) =>
      _db.into(_db.artworks).insertOnConflictUpdate(artwork);

  Future<void> _clearFeedOrder() => _db
      .update(_db.artworks)
      .write(const ArtworksCompanion(feedOrder: Value(null)));

  /// SQL returns rows in any order, so we restore the order of [ids].
  Future<List<Artwork>> _readInOrder(List<int> ids) async {
    final query = _db.select(_db.artworks)..where((row) => row.id.isIn(ids));
    final byId = {for (final row in await query.get()) row.id: row};
    return [for (final id in ids) byId[id]!.toModel()];
  }

  Future<List<Artwork>> _searchStored(String query) async {
    final select = _db.select(_db.artworks)
      ..where(
        (row) =>
            (row.title.contains(query) | row.artist.contains(query)) &
            row.imageId.isNotNull(),
      )
      ..limit(_searchLimit);
    return _toModels(await select.get());
  }

  List<ArtworkDto> _suitable(List<ArtworkDto> artworks) =>
      artworks.where((dto) => dto.isSuitable).toList();

  List<Artwork> _toModels(List<ArtworkRow> rows) => [
    for (final row in rows) row.toModel(),
  ];

  /// Runs an API call and turns its errors into our own [AppFailure].
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw _toFailure(error);
    } on TypeError {
      // The answer is not the JSON we expect, e.g. a Wi-Fi login page.
      throw const ServerFailure();
    }
  }

  AppFailure _toFailure(DioException error) => switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const OfflineFailure(),
    DioExceptionType.badResponse =>
      error.response?.statusCode == _notFoundStatus
          ? const NotFoundFailure()
          : const ServerFailure(),
    _ => const UnknownFailure(),
  };
}
