import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/artwork/artwork_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/wait_for_state.dart';

void main() {
  late FakeArtApi api;
  late ProviderContainer container;

  setUp(() {
    api = FakeArtApi([artworkDto(1), artworkDto(2)]);
    final db = memoryDatabase();
    container = ProviderContainer(
      overrides: [
        artApiProvider.overrideWithValue(api),
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  /// Keeps the page "open", like a widget that watches the provider.
  void openPage(int id) => container.listen(artworkProvider(id), (_, _) {});

  test('downloads the artwork', () async {
    openPage(1);
    expect(container.read(artworkProvider(1)).isLoading, isTrue);

    final artwork = await container.read(artworkProvider(1).future);

    expect(artwork.title, 'Artwork 1');
  });

  test('an unknown id gives NotFoundFailure', () async {
    openPage(999);

    final state = await waitForState<AsyncError<Artwork>>(
      container,
      artworkProvider(999),
    );

    expect(state.error, isA<NotFoundFailure>());
  });

  test('retry loads the artwork after an error', () async {
    api.fail = true;
    openPage(1);
    await waitForState<AsyncError<Artwork>>(container, artworkProvider(1));

    api.fail = false;
    container.read(artworkProvider(1).notifier).retry();

    final state = await waitForState<AsyncData<Artwork>>(
      container,
      artworkProvider(1),
    );
    expect(state.value.id, 1);
  });

  test('shows other artworks by the same artist', () async {
    await container.read(artworkRepositoryProvider).fetchFeedPage(1);
    final provider = moreByArtistProvider((
      artistName: 'Claude Monet',
      excludingId: 1,
    ));
    container.listen(provider, (_, _) {});

    final others = await container.read(provider.future);

    expect(others.map((artwork) => artwork.id), [2]);
  });
}
