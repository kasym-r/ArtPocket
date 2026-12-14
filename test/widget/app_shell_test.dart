import 'package:artpocket/app.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

/// A tab of the pill bar: a button with [label]. The screen titles carry the
/// same words, so a plain text finder would match them too.
Finder tab(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Semantics &&
      widget.properties.button == true &&
      widget.properties.label == label,
);

void main() {
  late ProviderContainer container;
  late RecordingSearchNotifier search;
  late RecordingDiscoverNotifier discover;
  late AppDatabase db;

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
  }) async {
    // Already asked: the permission sheet has its own test.
    SharedPreferences.setMockInitialValues({
      'permission_asked': true,
      ...prefs,
    });
    final preferences = await SharedPreferences.getInstance();
    search = RecordingSearchNotifier();
    discover = RecordingDiscoverNotifier();
    db = memoryDatabase();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        searchProvider.overrideWith(() => search),
        discoverProvider.overrideWith(() => discover),
        // The Collections tab reads the database and shows images.
        appDatabaseProvider.overrideWithValue(db),
        artApiProvider.overrideWithValue(
          FakeArtApi([artworkDto(42, title: 'Water Lilies')]),
        ),
        imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ArtPocketApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Every test here opens the app, so every test closes its database.
  void testShell(String description, WidgetTesterCallback body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await closeTestDatabase(tester, db);
    });
  }

  String location() => container.read(routerProvider).state.uri.toString();

  testShell('starts on Discover and switches tabs', (tester) async {
    await pumpApp(tester);
    expect(location(), AppRoutes.discover);

    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.search);

    await tester.tap(tab('Settings'));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.settings);
  });

  testShell('every tab has a label and a 48 dp tap target', (tester) async {
    await pumpApp(tester);

    for (final label in ['Discover', 'Search', 'Collections', 'Settings']) {
      final item = tab(label);
      expect(item, findsOneWidget, reason: label);
      final size = tester.getSize(item);
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
  });

  testShell('back on another tab returns to Discover', (tester) async {
    await pumpApp(tester);
    await tester.tap(tab('Collections'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.discover);
  });

  testShell('a collection opens inside its tab, back closes it', (
    tester,
  ) async {
    await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.collection(7));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.collection(7));
    // No collection 7 in the empty database.
    expect(find.text('This collection no longer exists.'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.collections);
  });

  testShell('artwork/:id opens the artwork, a bad id goes to Discover', (
    tester,
  ) async {
    await pumpApp(tester);
    final router = container.read(routerProvider);

    router.push(AppRoutes.artwork(42));
    await tester.pumpAndSettle();
    expect(find.text('Water Lilies, 1906', findRichText: true), findsOneWidget);

    router.go('/artwork/abc');
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.discover);
  });

  testShell('the open tab and its text survive a rotation', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpApp(tester);
    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Monet');
    expect(tester.getCenter(tab('Search')).dy, greaterThan(700));

    // The bar moves from the bottom to the left side.
    tester.view.physicalSize = const Size(2400, 1080);
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.search);
    expect(find.widgetWithText(TextField, 'Monet'), findsOneWidget);
    expect(tester.getCenter(tab('Search')).dx, lessThan(100));
    await tester.pump(searchDebounce);
  });

  testShell('pause stops the search, resume refreshes stale data', (
    tester,
  ) async {
    await pumpApp(tester);
    // Android moves through every state in between, one step at a time.
    void goTo(List<AppLifecycleState> steps) {
      for (final step in steps) {
        tester.binding.handleAppLifecycleStateChanged(step);
      }
    }

    goTo(const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    expect(search.pauses, 1);
    expect(discover.staleChecks, 0);

    goTo(const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    expect(search.resumes, 1);
    expect(discover.staleChecks, 1);
  });

  testShell('uses the saved theme mode', (tester) async {
    await pumpApp(tester, prefs: {'theme_mode': 'dark'});

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
