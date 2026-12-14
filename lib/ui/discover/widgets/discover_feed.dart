import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/discover/discover_state.dart';
import 'package:artpocket/ui/discover/widgets/artwork_grid.dart';
import 'package:artpocket/ui/discover/widgets/daily_carousel.dart';
import 'package:artpocket/ui/discover/widgets/discover_header.dart';
import 'package:artpocket/ui/discover/widgets/topic_chips.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/skeletons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How close to the end (in pixels) the next page starts loading.
const _loadMoreDistance = 600.0;

/// Proportions of the two skeleton cards shown while the next page loads.
const _loadingCardRatio = 0.8;

/// The feed: header, carousel, topic chips and the masonry grid in one scroll view.
/// Pull down to refresh; scrolling near the end loads the next page.
class DiscoverFeed extends ConsumerWidget {
  const DiscoverFeed({required this.state, super.key});

  final DiscoverData state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(discoverProvider.notifier);
    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // After a failure (e.g. offline) we wait for pull to refresh,
          // instead of sending a request on every scroll event.
          // depth 0: the feed itself, not the carousel or the chips inside.
          final isFeed = notification.depth == 0;
          final canLoad = isFeed && state.refreshFailure == null;
          final nearEnd = notification.metrics.extentAfter < _loadMoreDistance;
          if (canLoad && nearEnd) {
            // The notifier ignores the call if a page is already loading.
            notifier.loadMore();
          }
          return false;
        },
        child: CustomScrollView(
          // Lets pull to refresh work even when the feed is short.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Hides when scrolling down and comes back when scrolling up.
            SliverFloatingHeader(
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surface,
                child: DiscoverHeader(refreshFailure: state.refreshFailure),
              ),
            ),
            const SliverToBoxAdapter(child: DailyCarousel()),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.section),
                child: TopicChips(),
              ),
            ),
            ArtworkGrid(artworks: state.items),
            if (state.loadingMore) const _LoadingMoreRow(),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSizes.scrollBottomPadding),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two skeleton cards under the grid while the next page loads.
class _LoadingMoreRow extends StatelessWidget {
  const _LoadingMoreRow();

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.xl,
        AppSpacing.pageMargin,
        0,
      ),
      sliver: SliverToBoxAdapter(
        child: Semantics(
          label: 'Loading more artworks',
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: ArtworkCardSkeleton(aspectRatio: _loadingCardRatio),
              ),
              Expanded(
                child: ArtworkCardSkeleton(aspectRatio: _loadingCardRatio),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
