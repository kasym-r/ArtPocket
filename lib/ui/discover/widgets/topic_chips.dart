import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Ready-made searches shown under the carousel.
const discoverTopics = ['Impressionism', 'Japan', 'Portraits', 'Landscapes'];

/// A row of chips. A tap starts the search and opens the Search tab.
class TopicChips extends ConsumerWidget {
  const TopicChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          for (final topic in discoverTopics)
            ActionChip(
              label: Text(topic),
              tooltip: 'Search for $topic',
              onPressed: () {
                ref.read(searchProvider.notifier).submit(topic);
                context.go(AppRoutes.search);
              },
            ),
        ],
      ),
    );
  }
}
