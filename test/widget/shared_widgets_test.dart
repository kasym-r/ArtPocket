import 'package:artpocket/data/api/api_headers.dart';
import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/theme/app_theme.dart';
import 'package:artpocket/ui/widgets/artwork_card.dart';
import 'package:artpocket/ui/widgets/artwork_image.dart';
import 'package:artpocket/ui/widgets/failure_text.dart';
import 'package:artpocket/ui/widgets/offline_pill.dart';
import 'package:artpocket/ui/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fakes.dart';

/// A 1x1 GIF, the same format the API uses for `lqip`.
const _tinyGif =
    'data:image/gif;base64,'
    'R0lGODlhAQABAIAAAP///wAAACH5BAEAAAAALAAAAAABAAEAAAICRAEAOw==';

/// No `imageId`: the image widget never goes to the network in tests.
const _monet = Artwork(
  id: 1,
  title: 'Water Lilies',
  artist: 'Claude Monet\nFrench, 1840–1926',
);

Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  FakeImageCacheManager? images,
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        imageCacheManagerProvider.overrideWithValue(
          images ?? FakeImageCacheManager(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  test('every failure has its own friendly message', () {
    const failures = [
      OfflineFailure(),
      ServerFailure(),
      NotFoundFailure(),
      UnknownFailure(),
    ];

    final messages = failures.map(failureMessage).toSet();

    expect(messages, hasLength(failures.length));
    expect(messages.every((message) => message.isNotEmpty), isTrue);
  });

  testWidgets('ErrorView shows the message and "Try again" retries', (
    tester,
  ) async {
    var retries = 0;
    await pumpInApp(
      tester,
      ErrorView(failure: const OfflineFailure(), onRetry: () => retries++),
    );

    expect(find.text(failureMessage(const OfflineFailure())), findsOneWidget);
    await tester.tap(find.text('Try again'));

    expect(retries, 1);
  });

  testWidgets('EmptyView shows the message and its action', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      EmptyView(
        message: 'Nothing here yet.',
        actionLabel: 'Refresh',
        onAction: () => taps++,
      ),
    );

    expect(find.text('Nothing here yet.'), findsOneWidget);
    await tester.tap(find.text('Refresh'));

    expect(taps, 1);
  });

  testWidgets('ArtworkCard is one labelled button', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      SingleChildScrollView(
        child: ArtworkCard(artwork: _monet, onTap: () => taps++),
      ),
    );

    expect(find.text('Claude Monet'), findsOneWidget);
    expect(find.text('Water Lilies'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Water Lilies by Claude Monet'));

    expect(taps, 1);
  });

  testWidgets('an artwork without an image shows the fallback', (tester) async {
    const artwork = Artwork(id: 2, title: 'Lost', altText: 'A quiet pond');
    await pumpInApp(
      tester,
      const SizedBox.square(
        dimension: 200,
        child: ArtworkImage(artwork: artwork),
      ),
    );

    expect(find.byType(MissingImage), findsOneWidget);
    expect(find.bySemanticsLabel('A quiet pond'), findsOneWidget);
  });

  testWidgets('images are requested with the museum header', (tester) async {
    final images = FakeImageCacheManager();
    const artwork = Artwork(
      id: 3,
      title: 'Pond',
      imageId: 'abc',
      lqip: _tinyGif,
    );
    await pumpInApp(
      tester,
      const SizedBox.square(
        dimension: 200,
        child: ArtworkImage(artwork: artwork),
      ),
      images: images,
    );
    await tester.pump();

    expect(
      images.requests[artwork.imageUrl(ArtworkImageWidth.grid)],
      artApiHeaders,
    );
    // While the image loads, the lqip preview is shown, not a spinner.
    expect(find.byType(LqipPreview), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('the lqip preview is decoded from its data address', (
    tester,
  ) async {
    await pumpInApp(tester, const LqipPreview(lqip: _tinyGif));
    expect(find.byType(Image), findsOneWidget);

    await pumpInApp(tester, const LqipPreview(lqip: 'not a data address'));
    expect(find.byType(Image), findsNothing);
    expect(find.byType(MissingImage), findsOneWidget);
  });

  testWidgets('OfflinePill tells that saved artworks are shown', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const Center(child: OfflinePill(failure: OfflineFailure())),
    );

    expect(find.text('Offline. Showing saved artworks.'), findsOneWidget);
    final semantics = tester.getSemantics(
      find.bySemanticsLabel('Offline. Showing saved artworks.'),
    );
    expect(semantics.flagsCollection.isLiveRegion, isTrue);
  });
}
