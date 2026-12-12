import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/models/artwork.dart';

/// What the Discover screen shows: always exactly one of these four.
sealed class DiscoverState {
  const DiscoverState();
}

/// Nothing is stored yet and the first page is loading.
class DiscoverLoading extends DiscoverState {
  const DiscoverLoading();
}

/// Nothing is stored and loading failed.
class DiscoverError extends DiscoverState {
  const DiscoverError(this.failure);

  final AppFailure failure;
}

/// Loading worked, but there are no artworks.
class DiscoverEmpty extends DiscoverState {
  const DiscoverEmpty();
}

/// Artworks from the database.
class DiscoverData extends DiscoverState {
  const DiscoverData(
    this.items, {
    this.loadingMore = false,
    this.refreshFailure,
  });

  final List<Artwork> items;

  /// Whether the next page is loading.
  final bool loadingMore;

  /// Why the last request failed. Not null: [items] may be old.
  final AppFailure? refreshFailure;
}
