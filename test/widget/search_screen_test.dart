import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/search/search_screen.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = memoryDatabase());

  Future<void> pumpSearch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artApiProvider.overrideWithValue(
            FakeArtApi([
              artworkDto(1, title: 'Water Lilies'),
              artworkDto(
                2,
                title: 'Nighthawks',
                artist: 'Edward Hopper\nAmerican, 1882–1967',
              ),
            ]),
          ),
          appDatabaseProvider.overrideWithValue(db),
          imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const SearchScreen()),
      ),
    );
  }

  /// Types like a user, then lets the notifier's debounce run out.
  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(searchDebounce);
    await tester.pumpAndSettle();
  }

  testWidgets('typing shows matching artworks', (tester) async {
    await pumpSearch(tester);
    expect(find.text('Search by artist, title or subject.'), findsOneWidget);

    await type(tester, 'hopper');

    expect(find.text('Edward Hopper'), findsOneWidget);
    expect(find.text('Nighthawks, 1906'), findsOneWidget);
    expect(find.text('Water Lilies, 1906'), findsNothing);
    await closeTestDatabase(tester, db);
  });

  testWidgets('nothing waits in the widget before the debounce', (
    tester,
  ) async {
    await pumpSearch(tester);

    await tester.enterText(find.byType(TextField), 'hopper');
    await tester.pump();

    // The notifier has not searched yet: the hint is still there.
    expect(find.text('Nighthawks, 1906'), findsNothing);
    await tester.pump(searchDebounce);
    await tester.pumpAndSettle();
    expect(find.text('Nighthawks, 1906'), findsOneWidget);
    await closeTestDatabase(tester, db);
  });

  testWidgets('an unknown word shows "Nothing found"', (tester) async {
    await pumpSearch(tester);

    await type(tester, 'xyz');

    expect(find.textContaining("Nothing found for 'xyz'"), findsOneWidget);
    await closeTestDatabase(tester, db);
  });

  testWidgets('the clear button empties the field and the results', (
    tester,
  ) async {
    await pumpSearch(tester);
    await type(tester, 'hopper');

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Nighthawks, 1906'), findsNothing);
    expect(find.text('Search by artist, title or subject.'), findsOneWidget);
    await closeTestDatabase(tester, db);
  });

  testWidgets('a suggestion chip searches and fills the field', (tester) async {
    await pumpSearch(tester);

    await tester.tap(find.text('Monet'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Monet'), findsOneWidget);
    expect(find.text('Water Lilies, 1906'), findsOneWidget);
    await closeTestDatabase(tester, db);
  });
}
