import 'dart:async';

import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/repositories/collection_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The same limit as in the `collections` table.
const maxCollectionNameLength = 40;

final collectionsControllerProvider =
    AsyncNotifierProvider<CollectionsController, void>(
      CollectionsController.new,
    );

/// Changes collections. The state says only whether a change is running or
/// failed; the data itself comes from `collections_providers.dart`.
///
/// Methods return true if the change was saved.
class CollectionsController extends AsyncNotifier<void> {
  CollectionRepository get _collections =>
      ref.read(collectionRepositoryProvider);

  @override
  FutureOr<void> build() {}

  /// Returns the error text for the form, or null if the name is fine.
  String? validateName(String? name) {
    final length = name?.trim().length ?? 0;
    if (length == 0) return 'Enter a name';
    if (length > maxCollectionNameLength) {
      return 'Use $maxCollectionNameLength characters or fewer';
    }
    return null;
  }

  /// Creates a collection, or changes it if [id] is given. A new collection
  /// can get its first artwork at once.
  Future<bool> save({
    required String name,
    String description = '',
    int? id,
    int? firstArtworkId,
  }) async {
    if (validateName(name) != null) return false;
    return _run(() async {
      final newName = name.trim();
      final newDescription = description.trim();
      if (id != null) {
        return _collections.update(
          id,
          name: newName,
          description: newDescription,
        );
      }
      final newId = await _collections.create(
        name: newName,
        description: newDescription,
      );
      if (firstArtworkId != null) {
        await _collections.addArtwork(newId, firstArtworkId);
      }
    });
  }

  Future<bool> delete(int id) => _run(() => _collections.delete(id));

  /// Adds the artwork to the collection or removes it.
  Future<bool> setMembership({
    required int collectionId,
    required int artworkId,
    required bool isMember,
  }) => _run(
    () => isMember
        ? _collections.addArtwork(collectionId, artworkId)
        : _collections.removeArtwork(collectionId, artworkId),
  );

  /// Saves a note. An empty text removes it.
  Future<bool> updateNote({
    required int collectionId,
    required int artworkId,
    required String note,
  }) {
    final text = note.trim();
    return _run(
      () => _collections.updateNote(
        collectionId,
        artworkId,
        text.isEmpty ? null : text,
      ),
    );
  }

  /// Runs one change at a time, so a double tap cannot save twice. A database
  /// error becomes our own failure type.
  Future<bool> _run(Future<void> Function() change) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    try {
      await change();
      state = const AsyncData(null);
      return true;
    } on Exception catch (_, stackTrace) {
      state = AsyncError(const UnknownFailure(), stackTrace);
      return false;
    }
  }
}
