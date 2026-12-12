import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Live data for the collection screens. Each stream emits again after every
// change in the database, so the screens never refresh by hand.

/// All collections with counts and covers.
final collectionsProvider = StreamProvider.autoDispose<List<Collection>>(
  (ref) => ref.watch(collectionRepositoryProvider).watchCollections(),
);

/// One collection by id. Null after it is deleted.
final collectionProvider = StreamProvider.autoDispose.family<Collection?, int>(
  (ref, id) => ref.watch(collectionRepositoryProvider).watchCollection(id),
);

/// The artworks of one collection.
final collectionEntriesProvider = StreamProvider.autoDispose
    .family<List<CollectionEntry>, int>(
      (ref, id) => ref.watch(collectionRepositoryProvider).watchEntries(id),
    );

/// The ids of the collections that contain an artwork.
final collectionIdsForArtworkProvider = StreamProvider.autoDispose
    .family<Set<int>, int>(
      (ref, artworkId) => ref
          .watch(collectionRepositoryProvider)
          .watchCollectionIdsFor(artworkId),
    );
