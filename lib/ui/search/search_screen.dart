import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/search/search_state.dart';
import 'package:artpocket/ui/search/widgets/search_field.dart';
import 'package:artpocket/ui/search/widgets/search_results.dart';
import 'package:artpocket/ui/search/widgets/suggestion_chips.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Height of the thin progress bar under the field.
const _progressHeight = 2.0;

/// Live search. The field only passes the text on; waiting for the user to
/// stop typing (debounce) and the request itself live in [SearchNotifier].
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.lg,
                AppSpacing.pageMargin,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Search',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                  const SearchField(),
                  // Always takes its space, so nothing jumps when it shows.
                  SizedBox(
                    height: _progressHeight,
                    child: state is SearchLoading
                        ? const LinearProgressIndicator(
                            minHeight: _progressHeight,
                            semanticsLabel: 'Updating search results',
                          )
                        : null,
                  ),
                ],
              ),
            ),
            const SuggestionChips(),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              // Exhaustive: a new state does not compile until it is drawn.
              child: switch (state) {
                SearchIdle() => const _Hint(
                  'Search by artist, title or subject.',
                ),
                // The previous results stay while the new ones load.
                SearchLoading(:final results) => SearchResults(
                  artworks: results,
                ),
                SearchData(:final results) => SearchResults(artworks: results),
                SearchEmpty(:final query) => _Hint(
                  "Nothing found for '$query'. "
                  'Try an artist, colour, or place instead.',
                ),
                SearchError(:final failure, :final results)
                    when results.isEmpty =>
                  ErrorView(failure: failure, onRetry: notifier.retry),
                SearchError(:final results) => SearchResults(
                  artworks: results,
                  showRefreshFailed: true,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// A quiet sentence in place of results.
class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.xl,
      ),
      child: Text(
        text,
        style: theme.textTheme.headlineSmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}
