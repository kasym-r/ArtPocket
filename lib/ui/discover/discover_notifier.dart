import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/discover/discover_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _staleAfter = Duration(minutes: 5);

final discoverProvider = NotifierProvider<DiscoverNotifier, DiscoverState>(
  DiscoverNotifier.new,
);

/// The latest artworks of the day for the carousel.
final recentPicksProvider = StreamProvider<List<Artwork>>(
  (ref) => ref.watch(artworkRepositoryProvider).watchRecentPicks(),
);

/// The Discover feed. The items always come from the database; this notifier
/// only asks the repository to download new pages.
class DiscoverNotifier extends Notifier<DiscoverState> {
  /// Null until the database answers for the first time.
  List<Artwork>? _items;
  bool _refreshing = false;
  bool _loadingMore = false;
  AppFailure? _failure;
  DateTime? _lastRefresh;
  int _nextPage = 1;
  bool _hasMore = true;

  ArtworkRepository get _artworks => ref.read(artworkRepositoryProvider);

  @override
  DiscoverState build() {
    final subscription = ref
        .watch(artworkRepositoryProvider)
        .watchFeed()
        .listen(_onFeedChanged);
    ref.onDispose(subscription.cancel);
    // The state can be changed only after build returns.
    Future.microtask(refresh);
    return const DiscoverLoading();
  }

  /// Downloads the first page again. Old items stay if it fails.
  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _updateState();
    try {
      _hasMore = await _artworks.fetchFeedPage(1);
      _items = await _artworks.watchFeed().first;
      _failure = null;
      _nextPage = 2;
      _lastRefresh = DateTime.now();
    } on AppFailure catch (failure) {
      _failure = failure;
    }
    _refreshing = false;
    _updateState();
  }

  /// Tries again after an error.
  Future<void> retry() => refresh();

  /// Refreshes only if the last refresh is older than 5 minutes. Called when
  /// the app comes back from the background.
  Future<void> refreshIfStale({DateTime? now}) async {
    final lastRefresh = _lastRefresh;
    final age = lastRefresh == null
        ? null
        : (now ?? DateTime.now()).difference(lastRefresh);
    if (age == null || age > _staleAfter) await refresh();
  }

  /// Downloads the next page. Only one request runs at a time.
  Future<void> loadMore() async {
    if (_refreshing || _loadingMore) return;
    // Page 1 was never downloaded in this session, e.g. the app was offline.
    if (_nextPage == 1) return refresh();
    if (!_hasMore) return;
    _loadingMore = true;
    _updateState();
    try {
      _hasMore = await _artworks.fetchFeedPage(_nextPage);
      _failure = null;
      _nextPage++;
    } on AppFailure catch (failure) {
      _failure = failure;
    }
    _loadingMore = false;
    _updateState();
  }

  void _onFeedChanged(List<Artwork> items) {
    _items = items;
    _updateState();
  }

  /// The only place that decides what the screen shows.
  void _updateState() {
    final items = _items;
    final failure = _failure;
    if (items != null && items.isNotEmpty) {
      state = DiscoverData(
        items,
        loadingMore: _loadingMore,
        refreshFailure: failure,
      );
    } else if (items == null || _refreshing) {
      state = const DiscoverLoading();
    } else if (failure != null) {
      state = DiscoverError(failure);
    } else {
      state = const DiscoverEmpty();
    }
  }
}
