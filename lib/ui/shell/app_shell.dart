import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/settings/notification_permission_sheet.dart';
import 'package:artpocket/ui/shell/pill_nav_bar.dart';
import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_layout.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Index of the Discover branch in the router.
const _discoverIndex = 0;

/// The frame around the four tabs: the pill bar, the back button
/// rule, the reaction to the app going to the background and back, and the
/// notification permission sheet on the first launch.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.navigationShell, super.key});

  /// Shows the open tab; every tab keeps its own history.
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: _onPause, onResume: _onResume);
    // A sheet can open only after the first frame is on the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) offerNotificationPermissionOnce(context, ref);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// The app went to the background: no search should start while hidden.
  void _onPause() => ref.read(searchProvider.notifier).pause();

  /// The app is visible again: finish a waiting search and reload the feed
  /// if it is old.
  void _onResume() {
    ref.read(searchProvider.notifier).resume();
    ref.read(discoverProvider.notifier).refreshIfStale();
  }

  /// Tapping the open tab again takes it back to its first page.
  void _selectTab(int index) {
    final shell = widget.navigationShell;
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppLayout.isWide(context);
    // The bar is horizontal in portrait and vertical in landscape.
    final bar = PillNavBar(
      selectedIndex: widget.navigationShell.currentIndex,
      onSelected: _selectTab,
      direction: isWide ? Axis.vertical : Axis.horizontal,
    );
    final onDiscover = widget.navigationShell.currentIndex == _discoverIndex;
    return PopScope(
      // Back on another tab returns to Discover; back on Discover leaves.
      canPop: onDiscover,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.navigationShell.goBranch(_discoverIndex);
      },
      child: Scaffold(
        extendBody: true,
        body: Row(
          children: [
            if (isWide) _SideBar(child: bar),
            Expanded(
              // The key keeps the open tab when the side bar appears.
              key: const ValueKey('tabs'),
              child: MediaQuery.removePadding(
                context: context,
                // The side bar already leaves room for the camera cutout.
                removeLeft: isWide,
                child: widget.navigationShell,
              ),
            ),
          ],
        ),
        bottomNavigationBar: isWide ? null : _BottomBar(child: bar),
      ),
    );
  }
}

/// Portrait: the bar floats over the bottom of the page.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.navBarBottomMargin),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          // Flexible: never wider than the screen.
          children: [Flexible(child: child)],
        ),
      ),
    );
  }
}

/// Landscape: the screen is low, so the bar stands beside the page and
/// covers nothing.
class _SideBar extends StatelessWidget {
  const _SideBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      right: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
        child: Center(widthFactor: 1, child: child),
      ),
    );
  }
}
