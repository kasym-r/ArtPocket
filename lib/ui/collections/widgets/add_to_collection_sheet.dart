import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/ui/collections/collections_controller.dart';
import 'package:artpocket/ui/collections/collections_providers.dart';
import 'package:artpocket/ui/collections/widgets/collection_form_sheet.dart';
import 'package:artpocket/ui/collections/widgets/cover_deck.dart';
import 'package:artpocket/ui/collections/widgets/sheet_frame.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the list of collections with a checkbox for [artwork].
Future<void> showAddToCollectionSheet(BuildContext context, Artwork artwork) =>
    showAppSheet<void>(context, AddToCollectionSheet(artwork: artwork));

/// Every collection with a checkbox. A tick saves at once; the boxes and
/// counts update from the database streams, not from this widget.
class AddToCollectionSheet extends ConsumerWidget {
  const AddToCollectionSheet({required this.artwork, super.key});

  final Artwork artwork;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider);
    final memberOf =
        ref.watch(collectionIdsForArtworkProvider(artwork.id)).valueOrNull ??
        const <int>{};
    return SheetFrame(
      title: 'Save to collection',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switch (collections) {
            AsyncData(:final value) => Column(
              children: [
                for (final collection in value)
                  _CollectionCheckbox(
                    collection: collection,
                    artworkId: artwork.id,
                    checked: memberOf.contains(collection.id),
                  ),
              ],
            ),
            AsyncError(:final error) => Text(failureMessage(toFailure(error))),
            _ => const LinearProgressIndicator(),
          },
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('New collection'),
            onTap: () =>
                showCollectionFormSheet(context, firstArtwork: artwork),
          ),
        ],
      ),
    );
  }
}

class _CollectionCheckbox extends ConsumerWidget {
  const _CollectionCheckbox({
    required this.collection,
    required this.artworkId,
    required this.checked,
  });

  final Collection collection;
  final int artworkId;
  final bool checked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CheckboxListTile(
      value: checked,
      title: Text(collection.name),
      subtitle: Text(artworkCountLabel(collection.itemCount)),
      onChanged: (isMember) => ref
          .read(collectionsControllerProvider.notifier)
          .setMembership(
            collectionId: collection.id,
            artworkId: artworkId,
            isMember: isMember ?? false,
          ),
    );
  }
}
