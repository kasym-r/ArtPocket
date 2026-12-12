import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/data/repositories/collection_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/collections/collections_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late CollectionRepository repository;

  setUp(() async {
    db = memoryDatabase();
    container = ProviderContainer(
      overrides: [
        artApiProvider.overrideWithValue(FakeArtApi([artworkDto(1)])),
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    repository = container.read(collectionRepositoryProvider);
    await container.read(artworkRepositoryProvider).fetchFeedPage(1);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  CollectionsController controller() =>
      container.read(collectionsControllerProvider.notifier);

  Future<List<Collection>> collections() => repository.watchCollections().first;

  test('checks the name', () {
    expect(controller().validateName(null), 'Enter a name');
    expect(controller().validateName('   '), 'Enter a name');
    expect(controller().validateName('a' * 41), 'Use 40 characters or fewer');
    expect(controller().validateName('a' * 40), isNull);
    expect(controller().validateName(' Water '), isNull);
  });

  test('creates a collection with its first artwork', () async {
    final saved = await controller().save(name: ' Water ', firstArtworkId: 1);

    final collection = (await collections()).single;
    expect(saved, isTrue);
    expect(collection.name, 'Water');
    expect(collection.itemCount, 1);
  });

  test('does not save a wrong name', () async {
    expect(await controller().save(name: ' '), isFalse);
    expect(await collections(), isEmpty);
  });

  test('a double tap creates one collection', () async {
    final results = await Future.wait([
      controller().save(name: 'Water'),
      controller().save(name: 'Water'),
    ]);

    expect(results, [true, false]);
    expect(await collections(), hasLength(1));
  });

  test('changes and deletes a collection', () async {
    await controller().save(name: 'Water');
    final id = (await collections()).single.id;

    await controller().save(id: id, name: 'Night', description: 'Dark');
    expect((await collections()).single.name, 'Night');
    expect((await collections()).single.description, 'Dark');

    expect(await controller().delete(id), isTrue);
    expect(await collections(), isEmpty);
  });

  test('adds and removes an artwork and its note', () async {
    await controller().save(name: 'Water');
    final id = (await collections()).single.id;
    Future<CollectionEntry> entry() async =>
        (await repository.watchEntries(id).first).single;

    await controller().setMembership(
      collectionId: id,
      artworkId: 1,
      isMember: true,
    );
    await controller().updateNote(
      collectionId: id,
      artworkId: 1,
      note: ' Room 243 ',
    );
    expect((await entry()).note, 'Room 243');

    await controller().updateNote(collectionId: id, artworkId: 1, note: ' ');
    expect((await entry()).note, isNull);

    await controller().setMembership(
      collectionId: id,
      artworkId: 1,
      isMember: false,
    );
    expect((await collections()).single.itemCount, 0);
  });

  test('a database error becomes UnknownFailure', () async {
    final saved = await controller().setMembership(
      collectionId: 999,
      artworkId: 1,
      isMember: true,
    );

    final state = container.read(collectionsControllerProvider);
    expect(saved, isFalse);
    expect(state.error, isA<UnknownFailure>());
  });
}
