import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/models/artwork.dart';

/// What the Search screen shows: always exactly one of these five.
sealed class SearchState {
  const SearchState({this.results = const []});

  /// The artworks on the screen. While loading, these are the previous ones.
  final List<Artwork> results;
}

/// The field is empty.
class SearchIdle extends SearchState {
  const SearchIdle();
}

class SearchLoading extends SearchState {
  const SearchLoading({required List<Artwork> previous})
    : super(results: previous);
}

class SearchData extends SearchState {
  const SearchData(List<Artwork> results) : super(results: results);
}

class SearchEmpty extends SearchState {
  const SearchEmpty(this.query);

  final String query;
}

class SearchError extends SearchState {
  const SearchError(this.failure, {required List<Artwork> previous})
    : super(results: previous);

  final AppFailure failure;
}
