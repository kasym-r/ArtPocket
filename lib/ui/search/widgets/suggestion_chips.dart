import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Quick searches under the field.
const searchSuggestions = ['Monet', 'Cats', 'Japan', 'Blue'];

/// A row of chips. A tap searches at once; the chip of the current search
/// is selected.
class SuggestionChips extends ConsumerWidget {
  const SuggestionChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuilt with every state, so the selected chip follows the search.
    ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    final query = notifier.query.toLowerCase();
    return Semantics(
      label: 'Search suggestions',
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            for (final suggestion in searchSuggestions)
              ChoiceChip(
                label: Text(suggestion),
                tooltip: 'Search for $suggestion',
                selected: query == suggestion.toLowerCase(),
                showCheckmark: false,
                onSelected: (_) => notifier.submit(suggestion),
              ),
          ],
        ),
      ),
    );
  }
}
