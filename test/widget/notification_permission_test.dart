import 'package:artpocket/app.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late SharedPreferences prefs;

  /// Starts the whole app, like a launch of the phone app.
  Future<void> launch(WidgetTester tester, Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    prefs = await SharedPreferences.getInstance();
    db = memoryDatabase();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationServiceProvider.overrideWithValue(
            FakeNotificationService(),
          ),
          appDatabaseProvider.overrideWithValue(db),
          artApiProvider.overrideWithValue(FakeArtApi()),
          imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
          discoverProvider.overrideWith(RecordingDiscoverNotifier.new),
          searchProvider.overrideWith(RecordingSearchNotifier.new),
        ],
        child: const ArtPocketApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the first launch offers notifications, "Not now" is saved', (
    tester,
  ) async {
    await launch(tester, {});
    expect(find.text('One artwork every morning'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.text('One artwork every morning'), findsNothing);
    expect(prefs.getBool('permission_asked'), isTrue);
    await closeTestDatabase(tester, db);
  });

  testWidgets('"Allow notifications" asks Android and closes the sheet', (
    tester,
  ) async {
    await launch(tester, {});

    await tester.tap(find.text('Allow notifications'));
    await tester.pumpAndSettle();

    expect(find.text('One artwork every morning'), findsNothing);
    expect(prefs.getBool('permission_asked'), isTrue);
    await closeTestDatabase(tester, db);
  });

  testWidgets('after the first launch the sheet never comes back', (
    tester,
  ) async {
    await launch(tester, {'permission_asked': true});

    expect(find.text('One artwork every morning'), findsNothing);
    await closeTestDatabase(tester, db);
  });
}
