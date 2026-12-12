import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/discover/discover_screen.dart';
import 'package:artpocket/ui/discover/widgets/daily_pick_card.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:artpocket/ui/widgets/artwork_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeArtApi api;
  late AppDatabase db;

  setUp(() {
    api = FakeArtApi([
      artworkDto(1, title: 'Water Lilies'),
      artworkDto(
        2,
        title: 'Nighthawks',
        artist: 'Edward Hopper\nAmerican, 1882–1967',
      ),
    ]);
    db = memoryDatabase();
  });

  Future<void> pumpDiscover(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artApiProvider.overrideWithValue(api),
          appDatabaseProvider.overrideWithValue(db),
          imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const DiscoverScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Removes the screen first, so its database streams are cancelled.
  /// Drift finishes the cancel on a timer, so fake time must move on before
  /// the database is closed.
  Future<void> closeDatabase(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  testWidgets('"Try again" loads the feed after an error', (tester) async {
    api.fail = true;
    await pumpDiscover(tester);

    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Water Lilies'), findsNothing);

    api.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsNothing);
    expect(find.text('Water Lilies'), findsOneWidget);
    expect(find.text('Nighthawks'), findsOneWidget);
    await closeDatabase(tester);
  });

  testWidgets('offline with saved artworks still shows the feed', (
    tester,
  ) async {
    // An earlier visit saved the feed into the database.
    await tester.runAsync(() => ArtworkRepository(api, db).fetchFeedPage(1));
    api.fail = true;

    await pumpDiscover(tester);

    expect(find.text('Water Lilies'), findsOneWidget);
    expect(find.text('Nighthawks'), findsOneWidget);
    expect(find.text('Offline. Showing saved artworks.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await closeDatabase(tester);
  });

  testWidgets('the grid builds only the cards near the screen', (tester) async {
    api.artworks = [for (var id = 1; id <= 20; id++) artworkDto(id)];

    await pumpDiscover(tester);

    final built = find.byType(ArtworkCard).evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(20));
    await closeDatabase(tester);
  });

  test('daily picks are labelled by calendar day', () {
    final now = DateTime(2026, 12, 13, 9);

    expect(pickedAgoLabel(DateTime(2026, 12, 13, 1), now), 'Today');
    expect(pickedAgoLabel(DateTime(2026, 12, 12, 23), now), 'Yesterday');
    expect(pickedAgoLabel(DateTime(2026, 12, 10, 12), now), '3 days ago');
  });
}
