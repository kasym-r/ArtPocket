import 'package:artpocket/ui/artwork/artwork_screen.dart';
import 'package:artpocket/ui/artwork/artwork_viewer_screen.dart';
import 'package:artpocket/ui/collections/collection_detail_screen.dart';
import 'package:artpocket/ui/collections/collections_screen.dart';
import 'package:artpocket/ui/discover/discover_screen.dart';
import 'package:artpocket/ui/search/search_screen.dart';
import 'package:artpocket/ui/settings/settings_screen.dart';
import 'package:artpocket/ui/shell/app_shell.dart';
import 'package:artpocket/ui/widgets/artwork_hero.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every address of the app in one place.
abstract final class AppRoutes {
  static const discover = '/discover';
  static const search = '/search';
  static const collections = '/collections';
  static const settings = '/settings';

  static String artwork(int id) => '/artwork/$id';
  static String artworkViewer(int id) => '/artwork/$id/view';
  static String collection(int id) => '$collections/$id';
}

const _idParameter = 'id';

/// The app's router. It lives in a provider, so it is created once and the
/// open tab survives rebuilds such as a screen rotation.
final routerProvider = Provider<GoRouter>((ref) {
  // The root navigator. Pages on it cover the tab shell and its bar.
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.discover,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          _branch(AppRoutes.discover, (_) => const DiscoverScreen()),
          _branch(AppRoutes.search, (_) => const SearchScreen()),
          _branch(
            AppRoutes.collections,
            (_) => const CollectionsScreen(),
            routes: [
              // Inside the tab, so the pill bar stays visible.
              GoRoute(
                path: ':$_idParameter',
                redirect: _redirectIfBadId,
                builder: (context, state) =>
                    CollectionDetailScreen(collectionId: _idOf(state)),
              ),
            ],
          ),
          _branch(AppRoutes.settings, (_) => const SettingsScreen()),
        ],
      ),
      // On the root navigator: the artwork page is full screen.
      GoRoute(
        path: '/artwork/:$_idParameter',
        parentNavigatorKey: rootNavigatorKey,
        redirect: _redirectIfBadId,
        builder: (context, state) =>
            ArtworkScreen(artworkId: _idOf(state), link: _linkOf(state)),
        routes: [
          // The image alone, full screen, with zoom.
          GoRoute(
            path: 'view',
            builder: (context, state) =>
                ArtworkViewerScreen(artworkId: _idOf(state)),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// One tab with its own navigation history.
StatefulShellBranch _branch(
  String path,
  Widget Function(BuildContext context) screen, {
  List<RouteBase> routes = const [],
}) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        builder: (context, state) => screen(context),
        routes: routes,
      ),
    ],
  );
}

/// An address like /artwork/abc has no valid id: go to Discover instead.
String? _redirectIfBadId(BuildContext context, GoRouterState state) {
  final id = int.tryParse(state.pathParameters[_idParameter] ?? '');
  return id == null ? AppRoutes.discover : null;
}

/// The artwork a list passed on tap. A typed address has none, and then the
/// page simply loads without a Hero.
ArtworkLink? _linkOf(GoRouterState state) => switch (state.extra) {
  ArtworkLink link when link.artwork.id == _idOf(state) => link,
  _ => null,
};

/// Safe after [_redirectIfBadId] checked the id.
int _idOf(GoRouterState state) =>
    int.parse(state.pathParameters[_idParameter]!);
