import 'package:artpocket/app.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/collections/widgets/collection_card.dart';
import 'package:artpocket/ui/widgets/artwork_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers/fakes.dart';

/// Taps through the whole app. Only the API, the images and the settings are
/// fake; the router, the notifiers, the repositories and SQLite are real.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('saves an artwork to a new collection and finds it there', (
    tester,
  ) async {
    // Already asked, so the notification sheet does not cover the feed.
    SharedPreferences.setMockInitialValues({'permission_asked': true});
    final db = memoryDatabase();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          artApiProvider.overrideWithValue(
            FakeArtApi([artworkDto(1, title: 'Water Lilies')]),
          ),
          appDatabaseProvider.overrideWithValue(db),
          imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
        ],
        child: const ArtPocketApp(),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> goBack() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    // Discover -> artwork.
    await tap(find.byType(ArtworkCard));
    expect(find.text('Water Lilies, 1906', findRichText: true), findsOneWidget);

    // Artwork -> new collection. The form refuses an empty name.
    await tap(find.text('Add to collection'));
    await tap(find.text('New collection'));
    await tap(find.text('Create collection'));
    expect(find.text('Enter a name'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Quiet water');
    await tap(find.text('Create collection'));
    expect(find.byType(CheckboxListTile), findsOneWidget);

    // Back closes the sheet, then the artwork page.
    await goBack();
    await goBack();
    expect(find.byType(ArtworkCard), findsOneWidget);

    // Collections tab -> collection detail.
    await tap(find.byIcon(Icons.bookmarks_outlined));
    expect(find.text('1 artwork'), findsOneWidget);
    await tap(find.byType(CollectionCard));
    expect(find.text('Edit'), findsOneWidget);
    expect(find.textContaining('Water Lilies'), findsOneWidget);

    // Back returns to the list of collections.
    await goBack();
    expect(find.text('Edit'), findsNothing);
    expect(find.byType(CollectionCard), findsOneWidget);

    await closeTestDatabase(tester, db);
  });
}
