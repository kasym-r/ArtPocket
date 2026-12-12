import 'package:artpocket/app.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/di/router.dart';
import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/discover/discover_state.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Counts the lifecycle calls instead of searching.
class _RecordingSearch extends SearchNotifier {
  int pauses = 0;
  int resumes = 0;

  @override
  void pause() => pauses++;

  @override
  void resume() => resumes++;
}

/// Counts the refresh checks and never touches the network or database.
class _RecordingDiscover extends DiscoverNotifier {
  int staleChecks = 0;

  @override
  DiscoverState build() => const DiscoverLoading();

  @override
  Future<void> refreshIfStale({DateTime? now}) async => staleChecks++;
}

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
  late _RecordingSearch search;
  late _RecordingDiscover discover;

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final preferences = await SharedPreferences.getInstance();
    search = _RecordingSearch();
    discover = _RecordingDiscover();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        searchProvider.overrideWith(() => search),
        discoverProvider.overrideWith(() => discover),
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

  String location() => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .toString();

  testWidgets('starts on Discover and switches tabs', (tester) async {
    await pumpApp(tester);
    expect(location(), AppRoutes.discover);

    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.search);

    await tester.tap(tab('Settings'));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.settings);
  });

  testWidgets('every tab has a label and a 48 dp tap target', (tester) async {
    await pumpApp(tester);

    for (final label in ['Discover', 'Search', 'Collections', 'Settings']) {
      final item = tab(label);
      expect(item, findsOneWidget, reason: label);
      final size = tester.getSize(item);
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
  });

  testWidgets('back on another tab returns to Discover', (tester) async {
    await pumpApp(tester);
    await tester.tap(tab('Collections'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.discover);
  });

  testWidgets('a collection opens inside its tab, back closes it', (
    tester,
  ) async {
    await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.collection(7));
    await tester.pumpAndSettle();
    expect(find.text('Collection 7'), findsWidgets);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.collections);
  });

  testWidgets('artwork/:id opens the artwork with its id', (tester) async {
    await pumpApp(tester);

    container.read(routerProvider).push(AppRoutes.artwork(42));
    await tester.pumpAndSettle();

    expect(find.text('Artwork 42'), findsWidgets);
  });

  testWidgets('a wrong artwork id goes to Discover', (tester) async {
    await pumpApp(tester);

    container.read(routerProvider).go('/artwork/abc');
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.discover);
  });

  testWidgets('the open tab survives a rotation', (tester) async {
    await pumpApp(tester);
    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(2400, 1080);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.search);
  });

  testWidgets('pause stops the search, resume refreshes stale data', (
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

  testWidgets('uses the saved theme mode', (tester) async {
    await pumpApp(tester, prefs: {'theme_mode': 'dark'});

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
