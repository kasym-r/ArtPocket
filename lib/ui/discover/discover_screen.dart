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
        // Exhaustive: a new state does not compile until it is drawn.
        child: switch (state) {
          DiscoverLoading() => const _WithHeader(child: DiscoverSkeleton()),
          DiscoverError(:final failure) => _WithHeader(
            child: ErrorView(failure: failure, onRetry: notifier.retry),
          ),
          DiscoverEmpty() => _WithHeader(
            child: EmptyView(
              message: 'No artworks yet. Pull the latest from the museum.',
              actionLabel: 'Refresh',
              onAction: notifier.refresh,
            ),
          ),
          // The feed has the header inside, so it scrolls away.
          DiscoverData() => DiscoverFeed(state: state),
        },
      ),
    );
  }
}

/// The header above a state that does not scroll.
class _WithHeader extends StatelessWidget {
  const _WithHeader({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DiscoverHeader(),
        Expanded(child: child),
      ],
    );
  }
}
