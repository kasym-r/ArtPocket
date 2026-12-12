import 'dart:async';

import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/search/search_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How long we wait after the last key before we ask the API.
const searchDebounce = Duration(milliseconds: 400);

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

class SearchNotifier extends Notifier<SearchState> {
  Timer? _debounce;
  String _query = '';

  /// Grows with every change of the text. An answer is used only if its
  /// number is still the latest one.
  int _requestId = 0;
  bool _resumeSearch = false;

  @override
  SearchState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const SearchIdle();
  }

  /// The text that is searched for, without spaces at the ends. The screen
  /// shows it in its field, e.g. after a topic chip in Discover.
  String get query => _query;

  /// Called on every change of the text field.
  void onQueryChanged(String text) {
    if (!_changeQuery(text)) return;
    _debounce = Timer(searchDebounce, _search);
  }

  /// Searches at once, without waiting. Used by the topic chips.
  void submit(String text) {
    if (_changeQuery(text)) _search();
  }

  /// Tries again after an error.
  Future<void> retry() => _search();

  /// The app went to the background: do not start a waiting search.
  void pause() {
    _resumeSearch = _debounce?.isActive ?? false;
    _debounce?.cancel();
  }

  /// The app is back: start the search that was waiting.
  void resume() {
    if (_resumeSearch) _search();
    _resumeSearch = false;
  }

  /// Returns true if there is something new to search for.
  bool _changeQuery(String text) {
    final query = text.trim();
    if (query == _query) return false;
    _query = query;
    _debounce?.cancel();
    _requestId++;
    if (query.isEmpty) state = const SearchIdle();
    return query.isNotEmpty;
  }

  Future<void> _search() async {
    final requestId = ++_requestId;
    final query = _query;
    final previous = state.results;
    state = SearchLoading(previous: previous);
    try {
      final results = await ref.read(artworkRepositoryProvider).search(query);
      if (requestId != _requestId) return;
      state = results.isEmpty ? SearchEmpty(query) : SearchData(results);
    } on AppFailure catch (failure) {
      if (requestId != _requestId) return;
      state = SearchError(failure, previous: previous);
    }
  }
}
