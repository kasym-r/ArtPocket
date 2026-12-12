import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:artpocket/data/repositories/collection_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late CollectionRepository repository;

  setUp(() async {
    db = memoryDatabase();
    repository = CollectionRepository(db);
    final api = FakeArtApi([for (var id = 1; id <= 4; id++) artworkDto(id)]);
    await ArtworkRepository(api, db).fetchFeedPage(1);
  });
  tearDown(() => db.close());

  Future<Collection> firstCollection() async =>
      (await repository.watchCollections().first).first;

  test('creates, changes and deletes a collection', () async {
    final id = await repository.create(name: 'Water');
    expect((await firstCollection()).name, 'Water');
    expect((await firstCollection()).itemCount, 0);

    await repository.update(id, name: 'Quiet water', description: 'Evening');
    expect((await firstCollection()).name, 'Quiet water');
    expect((await firstCollection()).description, 'Evening');

    await repository.delete(id);
    expect(await repository.watchCollections().first, isEmpty);
    expect(await repository.watchCollection(id).first, isNull);
  });

  test('the item count changes live', () async {
    final id = await repository.create(name: 'Water');
    final counts = repository.watchCollection(id).map((c) => c?.itemCount);
    final expectation = expectLater(counts, emitsInOrder([0, 1, 2, 1]));

    await pumpEventQueue();
    await repository.addArtwork(id, 1);
    await pumpEventQueue();
    await repository.addArtwork(id, 2);
    await pumpEventQueue();
    await repository.removeArtwork(id, 1);

    await expectation;
  });

  test('adding an artwork twice keeps one item', () async {
    final id = await repository.create(name: 'Water');

    await repository.addArtwork(id, 1);
    await repository.addArtwork(id, 1);

    expect((await firstCollection()).itemCount, 1);
  });

  test('shows the three newest artworks as covers', () async {
    final id = await repository.create(name: 'Water');
    for (var artworkId = 1; artworkId <= 4; artworkId++) {
      await repository.addArtwork(id, artworkId);
    }

    final collection = await firstCollection();
    final entries = await repository.watchEntries(id).first;

    expect(collection.itemCount, 4);
    expect(collection.covers.map((artwork) => artwork.id), [4, 3, 2]);
    expect(entries.map((entry) => entry.artwork.id), [4, 3, 2, 1]);
  });

  test('knows which collections contain an artwork', () async {
    final water = await repository.create(name: 'Water');
    final night = await repository.create(name: 'Night');
    await repository.create(name: 'Empty');
    await repository.addArtwork(water, 1);
    await repository.addArtwork(night, 1);

    expect(await repository.watchCollectionIdsFor(1).first, {water, night});
    expect(await repository.watchCollectionIdsFor(2).first, isEmpty);
  });

  test('saves and removes a note', () async {
    final id = await repository.create(name: 'Water');
    await repository.addArtwork(id, 1);
    await repository.addArtwork(id, 2);
    Future<List<String?>> notes() async => [
      for (final entry in await repository.watchEntries(id).first) entry.note,
    ];

    await repository.updateNote(id, 1, 'Room 243');
    expect(await notes(), [null, 'Room 243']);

    await repository.updateNote(id, 1, null);
    expect(await notes(), [null, null]);
  });
}
