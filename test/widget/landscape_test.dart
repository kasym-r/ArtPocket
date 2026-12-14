import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/artwork/artwork_screen.dart';
import 'package:artpocket/ui/discover/discover_screen.dart';
import 'package:artpocket/ui/discover/widgets/daily_pick_card.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/search/search_screen.dart';
import 'package:artpocket/ui/settings/notification_permission_sheet.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

/// A phone in both positions, in logical pixels.
const _portrait = Size(360, 780);
const _landscape = Size(780, 360);

void main() {
  late FakeArtApi api;
  late AppDatabase db;

  setUp(() {
    api = FakeArtApi([
      for (var id = 1; id <= 20; id++) artworkDto(id, title: 'Lilies $id'),
    ]);
    db = memoryDatabase();
  });

  void rotateTo(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artApiProvider.overrideWithValue(api),
          appDatabaseProvider.overrideWithValue(db),
          imageCacheManagerProvider.overrideWithValue(FakeImageCacheManager()),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the carousel leaves room for the feed after a rotation', (
    tester,
  ) async {
    final artworks = ArtworkRepository(api, db, random: FirstChoiceRandom());
    await tester.runAsync(artworks.pickDailyArtwork);
    rotateTo(tester, _portrait);
    await pumpScreen(tester, const DiscoverScreen());
    final portraitCard = tester.getSize(find.byType(DailyPickCard));
    expect(portraitCard.height, greaterThan(portraitCard.width));

    rotateTo(tester, _landscape);
    await tester.pumpAndSettle();

    final card = tester.getSize(find.byType(DailyPickCard));
    expect(card.height, lessThan(_landscape.height * 0.75));
    expect(card.width, greaterThan(card.height));
    await closeTestDatabase(tester, db);
  });

  testWidgets('the search field hides on scroll and comes back', (
    tester,
  ) async {
    rotateTo(tester, _landscape);
    await pumpScreen(tester, const SearchScreen());
    await tester.enterText(find.byType(TextField), 'lilies');
    await tester.pump(searchDebounce);
    await tester.pumpAndSettle();
    final field = find.byType(TextField).hitTestable();
    expect(field, findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(field, findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(field, findsOneWidget);
    expect(find.widgetWithText(TextField, 'lilies'), findsOneWidget);
    await closeTestDatabase(tester, db);
  });

  testWidgets('the artwork page puts the image beside the text', (
    tester,
  ) async {
    rotateTo(tester, _landscape);
    await pumpScreen(tester, const ArtworkScreen(artworkId: 1));

    final image = tester.getRect(find.byType(ArtworkImage).first);
    final button = tester.getRect(find.text('Add to collection'));

    expect(image.height, _landscape.height);
    expect(button.left, greaterThan(image.right));
    await closeTestDatabase(tester, db);
  });

  testWidgets('the permission sheet fits a low screen', (tester) async {
    rotateTo(tester, _landscape);

    // An overflow fails the test by itself.
    await pumpScreen(
      tester,
      const Scaffold(body: NotificationPermissionSheet()),
    );

    await tester.ensureVisible(find.text('Not now'));
    expect(find.text('Not now').hitTestable(), findsOneWidget);
    await closeTestDatabase(tester, db);
  });
}
