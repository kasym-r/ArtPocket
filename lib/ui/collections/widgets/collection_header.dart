import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/collections/collections_controller.dart';
import 'package:artpocket/ui/collections/widgets/collection_form_sheet.dart';
import 'package:artpocket/ui/collections/widgets/cover_deck.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Name, live count, description, and the Edit and Delete buttons.
class CollectionHeader extends ConsumerWidget {
  const CollectionHeader({required this.collection, super.key});

  final Collection collection;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteDialog(name: collection.name),
    );
    if (confirmed != true) return;
    final deleted = await ref
        .read(collectionsControllerProvider.notifier)
        .delete(collection.id);
    if (deleted && context.mounted) context.go(AppRoutes.collections);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        0,
        AppSpacing.pageMargin,
        AppSpacing.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Semantics(
            header: true,
            child: Text(collection.name, style: theme.textTheme.headlineLarge),
          ),
          Text(artworkCountLabel(collection.itemCount), style: secondary),
          if (collection.description.isNotEmpty)
            Text(collection.description, style: secondary),
          const SizedBox(height: AppSpacing.xs),
          Row(
            spacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: () =>
                    showCollectionFormSheet(context, collection: collection),
                child: const Text('Edit'),
              ),
              TextButton(
                onPressed: () => _delete(context, ref),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks before deleting. Returns true through the navigator if confirmed.
class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Delete "$name"?'),
      content: const Text('The artworks stay in the app.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
