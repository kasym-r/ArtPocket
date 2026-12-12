import 'package:artpocket/app.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/artwork/artwork_screen.dart';
import 'package:artpocket/ui/theme/app_motion.dart';
import 'package:artpocket/ui/widgets/artwork_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('a card image flies to the artwork page under its own tag', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'permission_asked': true});
    final preferences = await SharedPreferences.getInstance();
    final db = memoryDatabase();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          appDatabaseProvider.overrideWithValue(db),
          artApiProvider.overrideWithValue(
            FakeArtApi([artworkDto(1, title: 'Water Lilies')]),
          ),
          imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
        ],
        child: const ArtPocketApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ArtworkCard));
    await tester.pump();
    // Halfway through the page transition the image is in flight.
    await tester.pump(AppMotion.surfaceEnter ~/ 2);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    final pageHero = tester.widget<Hero>(
      find.descendant(
        of: find.byType(ArtworkScreen),
        matching: find.byType(Hero),
      ),
    );
    expect(pageHero.tag, 'artwork-grid-1');
    await closeTestDatabase(tester, db);
  });
}
