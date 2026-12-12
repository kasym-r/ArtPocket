import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/data/repositories/artwork_mapper.dart';
import 'package:drift/drift.dart';

const _maxCovers = 3;

/// Personal collections. They exist only in the local database.
class CollectionRepository {
  CollectionRepository(this._db);

  final AppDatabase _db;

  /// All collections, newest first, with item count and covers. Emits again
  /// when a collection, its items or their artworks change.
  Stream<List<Collection>> watchCollections() =>
      _collectionsWithArtworks().watch().map(_groupByCollection);

  /// One collection. Emits null after it is deleted.
  Stream<Collection?> watchCollection(int id) {
    final query = _collectionsWithArtworks()
      ..where(_db.collections.id.equals(id));
    return query.watch().map((rows) => _groupByCollection(rows).firstOrNull);
  }

  /// The artworks of a collection, the last added first.
  Stream<List<CollectionEntry>> watchEntries(int collectionId) {
    final query =
        _db.select(_db.collectionItems).join([
            innerJoin(
              _db.artworks,
              _db.artworks.id.equalsExp(_db.collectionItems.artworkId),
            ),
          ])
          ..where(_db.collectionItems.collectionId.equals(collectionId))
          ..orderBy(_newestItemFirst);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          CollectionEntry(
            artwork: row.readTable(_db.artworks).toModel(),
            addedAt: row.readTable(_db.collectionItems).addedAt,
            note: row.readTable(_db.collectionItems).note,
          ),
      ],
    );
  }

  /// The ids of all collections that contain the artwork.
  Stream<Set<int>> watchCollectionIdsFor(int artworkId) {
    final query = _db.select(_db.collectionItems)
      ..where((item) => item.artworkId.equals(artworkId));
    return query.watch().map(
      (items) => {for (final item in items) item.collectionId},
    );
  }

  /// Creates a collection and returns its id.
  Future<int> create({required String name, String description = ''}) => _db
      .into(_db.collections)
      .insert(
        CollectionsCompanion.insert(
          name: name,
          description: Value(description),
          createdAt: DateTime.now(),
        ),
      );

  /// Changes the name and the description.
  Future<void> update(
    int id, {
    required String name,
    required String description,
  }) {
    final statement = _db.update(_db.collections)
      ..where((collection) => collection.id.equals(id));
    return statement.write(
      CollectionsCompanion(name: Value(name), description: Value(description)),
    );
  }

  /// Deletes the collection. Its artworks stay in the database.
  Future<void> delete(int id) {
    final statement = _db.delete(_db.collections)
      ..where((collection) => collection.id.equals(id));
    return statement.go();
  }

  /// Adds a stored artwork. Adding it twice changes nothing.
  Future<void> addArtwork(int collectionId, int artworkId) => _db
      .into(_db.collectionItems)
      .insert(
        CollectionItemsCompanion.insert(
          collectionId: collectionId,
          artworkId: artworkId,
          addedAt: DateTime.now(),
        ),
        onConflict: DoNothing(),
      );

  /// Saves a note for an artwork in a collection. Null removes the note.
  Future<void> updateNote(int collectionId, int artworkId, String? note) {
    final statement = _db.update(_db.collectionItems)
      ..where((item) => _isItem(item, collectionId, artworkId));
    return statement.write(CollectionItemsCompanion(note: Value(note)));
  }

  /// Removes the artwork from the collection, but not from the database.
  Future<void> removeArtwork(int collectionId, int artworkId) {
    final statement = _db.delete(_db.collectionItems)
      ..where((item) => _isItem(item, collectionId, artworkId));
    return statement.go();
  }

  Expression<bool> _isItem(
    $CollectionItemsTable item,
    int collectionId,
    int artworkId,
  ) =>
      item.collectionId.equals(collectionId) & item.artworkId.equals(artworkId);

  /// One row per collection and artwork. Left joins keep empty collections.
  JoinedSelectStatement<HasResultSet, dynamic> _collectionsWithArtworks() =>
      _db.select(_db.collections).join([
        leftOuterJoin(
          _db.collectionItems,
          _db.collectionItems.collectionId.equalsExp(_db.collections.id),
        ),
        leftOuterJoin(
          _db.artworks,
          _db.artworks.id.equalsExp(_db.collectionItems.artworkId),
        ),
      ])..orderBy([
        OrderingTerm.desc(_db.collections.createdAt),
        OrderingTerm.desc(_db.collections.id),
        ..._newestItemFirst,
      ]);

  /// Dates are stored in seconds, so the row id decides between equal dates.
  List<OrderingTerm> get _newestItemFirst => [
    OrderingTerm.desc(_db.collectionItems.addedAt),
    OrderingTerm.desc(_db.collectionItems.rowId),
  ];

  /// Turns the joined rows into collections. A Dart map keeps insertion order,
  /// so the order of the query is kept too.
  List<Collection> _groupByCollection(List<TypedResult> rows) {
    final artworksByCollection = <CollectionRow, List<ArtworkRow>>{};
    for (final row in rows) {
      final artworks = artworksByCollection.putIfAbsent(
        row.readTable(_db.collections),
        () => [],
      );
      final artwork = row.readTableOrNull(_db.artworks);
      if (artwork != null) artworks.add(artwork);
    }
    return [
      for (final MapEntry(key: collection, value: artworks)
          in artworksByCollection.entries)
        Collection(
          id: collection.id,
          name: collection.name,
          description: collection.description,
          createdAt: collection.createdAt,
          itemCount: artworks.length,
          covers: [
            for (final artwork in artworks.take(_maxCovers)) artwork.toModel(),
          ],
        ),
    ];
  }
}
