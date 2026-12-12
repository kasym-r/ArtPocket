import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/ui/collections/collections_providers.dart';
import 'package:artpocket/ui/collections/widgets/add_to_collection_sheet.dart';
import 'package:artpocket/ui/widgets/save_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The bookmark for one artwork. Filled while the artwork is in any
/// collection; the database stream updates it the moment that changes.
/// A tap opens the collection checkboxes.
class ArtworkSaveButton extends ConsumerWidget {
  const ArtworkSaveButton({
    required this.artwork,
    this.showLabel = false,
    super.key,
  });

  final Artwork artwork;
  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberOf = ref
        .watch(collectionIdsForArtworkProvider(artwork.id))
        .valueOrNull;
    return SaveButton(
      saved: memberOf?.isNotEmpty ?? false,
      showLabel: showLabel,
      onPressed: () => showAddToCollectionSheet(context, artwork),
    );
  }
}
