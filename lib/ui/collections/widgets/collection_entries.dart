import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/ui/collections/collections_providers.dart';
import 'package:artpocket/ui/collections/widgets/note_sheet.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_layout.dart';
import 'package:artpocket/ui/widgets/artwork_card.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';

/// The artworks of a collection in a lazy masonry grid, each with its note.
class CollectionEntries extends ConsumerWidget {
  const CollectionEntries({required this.collectionId, super.key});

  final int collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(collectionEntriesProvider(collectionId))) {
      AsyncData(:final value) when value.isEmpty => const SliverToBoxAdapter(
        child: EmptyView(
          message: 'No artworks here yet. Save one from its page.',
          icon: Icons.bookmark_border,
        ),
      ),
      AsyncData(:final value) => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        sliver: SliverMasonryGrid.count(
          crossAxisCount: AppLayout.artworkColumns(context),
          mainAxisSpacing: AppSpacing.xl,
          crossAxisSpacing: AppSpacing.md,
          childCount: value.length,
          itemBuilder: (context, index) => _EntryCard(
            key: ValueKey(value[index].artwork.id),
            collectionId: collectionId,
            entry: value[index],
          ),
        ),
      ),
      AsyncError(:final error) => SliverToBoxAdapter(
        child: ErrorView(
          failure: toFailure(error),
          onRetry: () =>
              ref.invalidate(collectionEntriesProvider(collectionId)),
        ),
      ),
      _ => const SliverToBoxAdapter(
        child: LinearProgressIndicator(semanticsLabel: 'Loading artworks'),
      ),
    };
  }
}

/// An artwork card with the note under it and a button to edit the note.
class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.collectionId,
    required this.entry,
    super.key,
  });

  final int collectionId;
  final CollectionEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = entry.note;
    final artwork = entry.artwork;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        ArtworkCard(
          artwork: artwork,
          heroTag: artworkHeroTag(artwork, HeroSource.collection),
          onTap: () => context.openArtwork(artwork, HeroSource.collection),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            label: 'Note and options for ${artwork.title}',
            button: true,
            excludeSemantics: true,
            child: TextButton.icon(
              icon: const Icon(Icons.edit_note),
              label: Text(note == null ? 'Add note' : 'Edit note'),
              onPressed: () => showNoteSheet(
                context,
                collectionId: collectionId,
                entry: entry,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
