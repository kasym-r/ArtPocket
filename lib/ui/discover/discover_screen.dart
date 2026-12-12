import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/discover/discover_state.dart';
import 'package:artpocket/ui/discover/widgets/discover_feed.dart';
import 'package:artpocket/ui/discover/widgets/discover_header.dart';
import 'package:artpocket/ui/discover/widgets/discover_skeleton.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The home tab: artworks of the day and an endless feed of artworks.
/// It only draws the state; [DiscoverNotifier] decides what the state is.
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoverProvider);
    final notifier = ref.read(discoverProvider.notifier);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DiscoverHeader(
              refreshFailure: switch (state) {
                DiscoverData(:final refreshFailure) => refreshFailure,
                _ => null,
              },
            ),
            Expanded(
              // Exhaustive: a new state does not compile until it is drawn.
              child: switch (state) {
                DiscoverLoading() => const DiscoverSkeleton(),
                DiscoverError(:final failure) => ErrorView(
                  failure: failure,
                  onRetry: notifier.retry,
                ),
                DiscoverEmpty() => EmptyView(
                  message: 'No artworks yet. Pull the latest from the museum.',
                  actionLabel: 'Refresh',
                  onAction: notifier.refresh,
                ),
                DiscoverData() => DiscoverFeed(state: state),
              },
            ),
          ],
        ),
      ),
    );
  }
}
