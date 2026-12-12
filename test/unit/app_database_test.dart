import 'package:artpocket/data/db/app_database.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 12, 12);
  late AppDatabase db;

  setUp(() => db = memoryDatabase());
  tearDown(() => db.close());

  Future<int> addArtwork(int id) => db
      .into(db.artworks)
      .insert(
        ArtworksCompanion.insert(id: Value(id), title: 'Lily', fetchedAt: now),
      );

  Future<int> addCollection(String name) => db
      .into(db.collections)
      .insert(CollectionsCompanion.insert(name: name, createdAt: now));

  Future<int> addItem(int collectionId, int artworkId) => db
      .into(db.collectionItems)
      .insert(
        CollectionItemsCompanion.insert(
          collectionId: collectionId,
          artworkId: artworkId,
          addedAt: now,
        ),
      );

  test('saves and reads an artwork', () async {
    await addArtwork(7);

    final row = await db.select(db.artworks).getSingle();

    expect(row.id, 7);
    expect(row.title, 'Lily');
    expect(row.feedOrder, isNull);
    expect(row.pickedAt, isNull);
  });

  test('deleting a collection removes its items but keeps artworks', () async {
    await addArtwork(1);
    final collectionId = await addCollection('Water');
    await addItem(collectionId, 1);

    await db.delete(db.collections).go();

    expect(await db.select(db.collectionItems).get(), isEmpty);
    expect(await db.select(db.artworks).get(), hasLength(1));
  });

  test('rejects an item with an unknown artwork', () async {
    final collectionId = await addCollection('Water');

    expect(addItem(collectionId, 999), throwsA(isA<SqliteException>()));
  });

  test('rejects the same artwork twice in one collection', () async {
    await addArtwork(1);
    final collectionId = await addCollection('Water');
    await addItem(collectionId, 1);

    expect(addItem(collectionId, 1), throwsA(isA<SqliteException>()));
  });

  test('accepts collection names from 1 to 40 characters', () async {
    await addCollection('a' * 40);

    expect(() => addCollection(''), throwsA(isA<InvalidDataException>()));
    expect(() => addCollection('a' * 41), throwsA(isA<InvalidDataException>()));
  });
}
