import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/collection_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/artwork/artwork_screen.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeArtApi api;
  late AppDatabase db;

  setUp(() {
    api = FakeArtApi([artworkDto(1, title: 'Water Lilies')]);
    db = memoryDatabase();
  });

  Future<void> pumpArtwork(WidgetTester tester, int id) async {
    // A phone screen, 390 x 844 like the design, instead of 800 x 600.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artApiProvider.overrideWithValue(api),
          appDatabaseProvider.overrideWithValue(db),
          imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: ArtworkScreen(artworkId: id),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the artwork from the API', (tester) async {
    await pumpArtwork(tester, 1);

    expect(find.text('Claude Monet'), findsOneWidget);
    expect(find.text('French, 1840–1926'), findsOneWidget);
    expect(find.text('Water Lilies, 1906', findRichText: true), findsOneWidget);
    expect(find.text('Oil on canvas'), findsOneWidget);
    expect(find.text('Add to collection'), findsOneWidget);
    // The description is further down the page.
    await tester.scrollUntilVisible(find.text('A quiet pond.'), 200);
    expect(find.text('A quiet pond.'), findsOneWidget);
    await closeTestDatabase(tester, db);
  });

  testWidgets('a missing artwork shows the not-found state', (tester) async {
    await pumpArtwork(tester, 404);

    expect(find.text('Back to Discover'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await closeTestDatabase(tester, db);
  });

  testWidgets('saving to a collection fills the bookmark at once', (
    tester,
  ) async {
    await tester.runAsync(
      () => CollectionRepository(db).create(name: 'Quiet water'),
    );
    await pumpArtwork(tester, 1);
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);

    await tester.ensureVisible(find.text('Add to collection'));
    await tester.tap(find.text('Add to collection'));
    await tester.pumpAndSettle();
    expect(find.text('Save to collection'), findsOneWidget);

    await tester.tap(find.text('Quiet water'));
    await tester.pumpAndSettle();

    // The database stream updated the checkbox and the bookmark.
    final checkbox = tester.widget<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(checkbox.value, isTrue);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    await closeTestDatabase(tester, db);
  });
}
