import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/discover/discover_notifier.dart';
import 'package:artpocket/ui/discover/discover_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';
import '../helpers/wait_for_state.dart';

void main() {
  late FakeArtApi api;
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    api = FakeArtApi([artworkDto(1), artworkDto(2)]);
    db = memoryDatabase();
    container = ProviderContainer(
      overrides: [
        artApiProvider.overrideWithValue(api),
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  DiscoverNotifier notifier() => container.read(discoverProvider.notifier);

  Future<T> waitFor<T extends DiscoverState>([bool Function(T)? where]) =>
      waitForState<T>(container, discoverProvider, where: where);

  test('shows loading first and then the artworks', () async {
    expect(container.read(discoverProvider), isA<DiscoverLoading>());

    final data = await waitFor<DiscoverData>();

    expect(data.items.map((artwork) => artwork.id), [1, 2]);
    expect(data.refreshFailure, isNull);
  });

  test('shows empty when the API has no artworks', () async {
    api.artworks = [];

    expect(await waitFor<DiscoverEmpty>(), isA<DiscoverEmpty>());
  });

  test('shows an error, and retry loads the artworks', () async {
    api.fail = true;
    final error = await waitFor<DiscoverError>();
    expect(error.failure, isA<OfflineFailure>());

    api.fail = false;
    await notifier().retry();

    expect((await waitFor<DiscoverData>()).items, hasLength(2));
  });

  test('offline it shows the stored artworks and the failure', () async {
    await ArtworkRepository(api, db).fetchFeedPage(1);
    api.fail = true;

    final data = await waitFor<DiscoverData>(
      (state) => state.refreshFailure != null,
    );

    expect(data.items, hasLength(2));
    expect(data.refreshFailure, isA<OfflineFailure>());
  });

  test('loadMore adds one page, even if it is called twice', () async {
    api.artworks = [
      for (var id = 1; id <= feedPageSize * 3; id++) artworkDto(id),
    ];
    await waitFor<DiscoverData>();
    await notifier().refresh();
    final callsBefore = api.callCount;

    await Future.wait([notifier().loadMore(), notifier().loadMore()]);

    final data = await waitFor<DiscoverData>(
      (state) => state.items.length > feedPageSize,
    );
    expect(data.items, hasLength(feedPageSize * 2));
    expect(data.loadingMore, isFalse);
    expect(api.callCount, callsBefore + 1);
  });

  test('loadMore stops after the last page', () async {
    await waitFor<DiscoverData>();
    await notifier().refresh();
    final callsBefore = api.callCount;

    await notifier().loadMore();

    expect(api.callCount, callsBefore);
  });

  test('refreshes after a break only if the data is old', () async {
    await waitFor<DiscoverData>();
    await notifier().refresh();
    final callsBefore = api.callCount;
    final now = DateTime.now();

    await notifier().refreshIfStale(now: now.add(const Duration(minutes: 4)));
    expect(api.callCount, callsBefore);

    await notifier().refreshIfStale(now: now.add(const Duration(minutes: 6)));
    expect(api.callCount, callsBefore + 1);
  });

  test('shows a new artwork of the day without a refresh', () async {
    api.artworks = [artworkDto(9)];
    container.listen(recentPicksProvider, (_, _) {});
    expect(await container.read(recentPicksProvider.future), isEmpty);

    await ArtworkRepository(
      api,
      db,
      random: FirstChoiceRandom(),
    ).pickDailyArtwork();

    final picks = await waitForState<AsyncData<List<Artwork>>>(
      container,
      recentPicksProvider,
      where: (state) => state.value.isNotEmpty,
    );
    expect(picks.value.map((artwork) => artwork.id), [9]);
  });
}
