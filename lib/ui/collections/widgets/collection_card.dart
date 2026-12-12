import 'package:artpocket/data/models/collection.dart';
import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/collections/widgets/cover_deck.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A collection in the list: a deck of covers, the name and the live count.
class CollectionCard extends StatelessWidget {
  const CollectionCard({required this.collection, super.key});

  final Collection collection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = artworkCountLabel(collection.itemCount);
    return Semantics(
      button: true,
      label: '${collection.name}, $count',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.push(AppRoutes.collection(collection.id)),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xl)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              CoverDeck(covers: collection.covers),
              const SizedBox(height: AppSpacing.md),
              Text(
                collection.name,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              Text(
                count,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
