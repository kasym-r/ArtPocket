import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/ui/collections/collections_providers.dart';
import 'package:artpocket/ui/collections/widgets/collection_card.dart';
import 'package:artpocket/ui/collections/widgets/collection_form_sheet.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_layout.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:artpocket/ui/widgets/skeletons.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';

/// Size of a placeholder deck while the collections load.
const _skeletonDeckSize = Size(200, 180);
const _skeletonDeckCount = 2;

/// The user's collections. The list and its counts come from a database
/// stream, so they change by themselves after every save.
class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _Header()),
            switch (collections) {
              AsyncData(:final value) when value.isEmpty => SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyView(
                  message:
                      'Start your first collection. Save artworks as you '
                      'browse to curate your own rooms.',
                  icon: Icons.bookmarks_outlined,
                  actionLabel: 'New collection',
                  onAction: () => showCollectionFormSheet(context),
                ),
              ),
              AsyncData(:final value) => _CollectionGrid(collections: value),
              AsyncError(:final error) => SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(
                  failure: toFailure(error),
                  onRetry: () => ref.invalidate(collectionsProvider),
                ),
              ),
              _ => const SliverToBoxAdapter(child: _CollectionsSkeleton()),
            },
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSizes.scrollBottomPadding),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Collections" with a round "+" button.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'Collections',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
          ),
          IconButton.outlined(
            icon: const Icon(Icons.add),
            tooltip: 'New collection',
            onPressed: () => showCollectionFormSheet(context),
          ),
        ],
      ),
    );
  }
}

/// A lazy grid of collection cards, ending with a "New collection" button.
/// One column in portrait, more on wide screens.
class _CollectionGrid extends StatelessWidget {
  const _CollectionGrid({required this.collections});

  final List<Collection> collections;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverMasonryGrid.count(
            crossAxisCount: AppLayout.collectionColumns(context),
            crossAxisSpacing: AppSpacing.md,
            childCount: collections.length,
            itemBuilder: (context, index) => CollectionCard(
              key: ValueKey(collections[index].id),
              collection: collections[index],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.lg),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('New collection'),
                onPressed: () => showCollectionFormSheet(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollectionsSkeleton extends StatelessWidget {
  const _CollectionsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading collections',
      excludeSemantics: true,
      child: Column(
        spacing: AppSpacing.section,
        children: [
          for (var index = 0; index < _skeletonDeckCount; index++)
            SkeletonBox(
              width: _skeletonDeckSize.width,
              height: _skeletonDeckSize.height,
              radius: AppRadius.md,
            ),
        ],
      ),
    );
  }
}
