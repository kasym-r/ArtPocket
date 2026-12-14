import 'package:artpocket/ui/collections/collections_providers.dart';
import 'package:artpocket/ui/collections/widgets/collection_entries.dart';
import 'package:artpocket/ui/collections/widgets/collection_header.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One collection, opened by the route `/collections/:id`: its name, live
/// count and description, then its artworks with the user's notes.
class CollectionDetailScreen extends ConsumerWidget {
  const CollectionDetailScreen({required this.collectionId, super.key});

  final int collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(collectionProvider(collectionId));
    return Scaffold(
      appBar: AppBar(),
      // In landscape the camera cutout is on the side.
      body: SafeArea(
        top: false,
        bottom: false,
        child: switch (collection) {
          AsyncData(:final value?) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: CollectionHeader(collection: value)),
              CollectionEntries(collectionId: collectionId),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSizes.scrollBottomPadding),
              ),
            ],
          ),
          // The stream sends null once the collection is deleted.
          AsyncData() => const EmptyView(
            message: 'This collection no longer exists.',
            icon: Icons.bookmarks_outlined,
          ),
          AsyncError(:final error) => ErrorView(
            failure: toFailure(error),
            onRetry: () => ref.invalidate(collectionProvider(collectionId)),
          ),
          _ => const Align(
            alignment: Alignment.topCenter,
            child: LinearProgressIndicator(
              semanticsLabel: 'Loading collection',
            ),
          ),
        },
      ),
    );
  }
}
