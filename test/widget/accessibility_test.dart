import 'package:artpocket/app.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/collection_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

/// A main screen and how to open it in the running app.
typedef _Screen = ({
  String name,
  Future<void> Function(WidgetTester tester, ProviderContainer app) open,
});

/// The collection that [_seedCollection] creates.
const _collectionId = 1;

/// A phone of 360 x 780 dp, held both ways.
const _pixelRatio = 3.0;
const _phoneSizes = {
  'portrait': Size(1080, 2340),
  'landscape': Size(2340, 1080),
};

final List<_Screen> _screens = [
  (name: 'Discover', open: (tester, app) async {}),
  (
    name: 'Search',
    open: (tester, app) async {
      _go(app, AppRoutes.search);
      await tester.pumpAndSettle();
      app.read(searchProvider.notifier).submit('Monet');
    },
  ),
  (
    name: 'Collections',
    open: (tester, app) async => _go(app, AppRoutes.collections),
  ),
  (
    name: 'Collection detail',
    open: (tester, app) async => _go(app, AppRoutes.collection(_collectionId)),
  ),
  (name: 'Settings', open: (tester, app) async => _go(app, AppRoutes.settings)),
  (
    name: 'Artwork',
    open: (tester, app) async => _go(app, AppRoutes.artwork(1)),
  ),
];

void _go(ProviderContainer app, String location) =>
    app.read(routerProvider).go(location);

void main() {
  late AppDatabase db;

  /// Starts the whole app in [theme] on a screen of [size], with the
  /// feed loaded and one collection that holds one artwork.
  Future<ProviderContainer> launch(
    WidgetTester tester,
    ThemeMode theme,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'theme_mode': theme.name,
      'permission_asked': true,
    });
    final preferences = await SharedPreferences.getInstance();
    db = memoryDatabase();
    final app = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        notificationServiceProvider.overrideWithValue(
          FakeNotificationService(),
        ),
        appDatabaseProvider.overrideWithValue(db),
        artApiProvider.overrideWithValue(
          FakeArtApi([
            artworkDto(1, title: 'Water Lilies'),
            artworkDto(2, title: 'Stacks of Wheat'),
            artworkDto(3, title: 'Gare Saint-Lazare'),
          ]),
        ),
        imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
      ],
    );
    addTearDown(app.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: app, child: const ArtPocketApp()),
    );
    await tester.pumpAndSettle();
    await _seedCollection(tester, db);
    return app;
  }

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    for (final textScale in [1.0, 1.5]) {
      for (final MapEntry(key: orientation, value: size)
          in _phoneSizes.entries) {
        for (final screen in _screens) {
          testWidgets(
            '${screen.name}, $orientation, ${theme.name} theme, text x$textScale',
            (tester) async {
              tester.platformDispatcher.textScaleFactorTestValue = textScale;
              addTearDown(
                tester.platformDispatcher.clearTextScaleFactorTestValue,
              );
              final app = await launch(tester, theme, size);

              await screen.open(tester, app);
              await tester.pump(searchDebounce);
              await tester.pumpAndSettle();

              // Large text must fit. An overflow fails the test by itself,
              // with a report of the widget that did not fit.
              // Every button is at least 48 by 48 dp.
              await expectLater(
                tester,
                meetsGuideline(androidTapTargetGuideline),
              );
              // Every button has a label that TalkBack reads.
              await expectLater(
                tester,
                meetsGuideline(labeledTapTargetGuideline),
              );
              // Text stands out from its background (WCAG AA).
              await expectLater(tester, meetsGuideline(textContrastGuideline));
              await closeTestDatabase(tester, db);
            },
          );
        }
      }
    }
  }
}

/// The feed is already in the database: put its first artwork into a new
/// collection, with a note.
Future<void> _seedCollection(WidgetTester tester, AppDatabase db) async {
  await tester.runAsync(() async {
    final collections = CollectionRepository(db);
    final id = await collections.create(
      name: 'Quiet water',
      description: 'Ponds and rivers.',
    );
    await collections.addArtwork(id, 1);
    await collections.updateNote(id, 1, 'Seen in Chicago.');
  });
  await tester.pumpAndSettle();
}
