import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/data/repositories/artwork_mapper.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeArtApi api;
  late AppDatabase db;
  late ArtworkRepository repository;

  setUp(() {
    api = FakeArtApi([artworkDto(1), artworkDto(2), artworkDto(3)]);
    db = memoryDatabase();
    repository = ArtworkRepository(api, db, random: FirstChoiceRandom());
  });
  tearDown(() => db.close());

  List<int> ids(List<Artwork> artworks) => [for (final a in artworks) a.id];

  Future<List<int>> feedIds() async => ids(await repository.watchFeed().first);

  group('feed', () {
    test('stores the page in API order and skips missing images', () async {
      api.artworks = [
        artworkDto(3),
        artworkDto(2, hasImage: false),
        artworkDto(1),
      ];

      await repository.fetchFeedPage(1);

      expect(await feedIds(), [3, 1]);
    });

    test('skips nudity found in the tags or in the texts', () async {
      api.artworks = [
        artworkDto(1, termTitles: ['painting', 'nudes']),
        artworkDto(2, title: 'Naked Woman'),
        artworkDto(3, title: 'Water Lilies'),
      ];

      await repository.fetchFeedPage(1);

      expect(await feedIds(), [3]);
    });

    test('shows the same image only once, also across pages', () async {
      api.artworks = [
        for (var id = 1; id <= feedPageSize; id++) artworkDto(id),
        artworkDto(100, imageId: 'image-1'),
        artworkDto(101),
      ];

      await repository.fetchFeedPage(1);
      await repository.fetchFeedPage(2);

      expect(await feedIds(), [
        for (var id = 1; id <= feedPageSize; id++) id,
        101,
      ]);
    });

    test('the second page is added after the first', () async {
      api.artworks = [
        for (var id = 1; id <= feedPageSize + 5; id++) artworkDto(id),
      ];

      await repository.fetchFeedPage(1);
      await repository.fetchFeedPage(2);

      expect(await feedIds(), [
        for (var id = 1; id <= feedPageSize + 5; id++) id,
      ]);
    });

    test('a refresh updates artworks without duplicates', () async {
      await repository.fetchFeedPage(1);
      api.artworks = [artworkDto(2, title: 'New title'), artworkDto(1)];

      await repository.fetchFeedPage(1);

      final feed = await repository.watchFeed().first;
      expect(ids(feed), [2, 1]);
      expect(feed.first.title, 'New title');
    });

    test('a refresh keeps the artwork of the day', () async {
      api.artworks = [artworkDto(1)];
      await repository.pickDailyArtwork();

      await repository.fetchFeedPage(1);

      expect(ids(await repository.watchRecentPicks().first), [1]);
    });

    test('a failed refresh keeps the stored feed', () async {
      await repository.fetchFeedPage(1);
      api.fail = true;

      await expectLater(
        repository.fetchFeedPage(1),
        throwsA(isA<OfflineFailure>()),
      );

      expect(await feedIds(), [1, 2, 3]);
    });
  });

  group('one artwork', () {
    test('is downloaded only once', () async {
      await repository.ensureArtwork(1);
      await repository.ensureArtwork(1);

      expect(api.callCount, 1);
      expect((await repository.watchArtwork(1).first)?.title, 'Artwork 1');
    });

    test('an unknown id gives NotFoundFailure', () {
      expect(repository.ensureArtwork(999), throwsA(isA<NotFoundFailure>()));
    });
  });

  group('search', () {
    test('returns stored results in API order', () async {
      api.artworks = [
        artworkDto(5, title: 'Blue lake'),
        artworkDto(2, title: 'Red field'),
        artworkDto(1, title: 'Blue sky'),
      ];

      expect(ids(await repository.search('blue')), [5, 1]);
      expect(await repository.watchArtwork(5).first, isNotNull);
    });

    test('skips nudity', () async {
      api.artworks = [
        artworkDto(1, title: 'Blue nude'),
        artworkDto(2, title: 'Blue sky'),
      ];

      expect(ids(await repository.search('blue')), [2]);
    });

    test('does not add results to the feed', () async {
      await repository.search('artwork');

      expect(await feedIds(), isEmpty);
    });

    test('offline it finds stored artworks by title or artist', () async {
      api.artworks = [
        artworkDto(1, title: 'Water Lilies'),
        artworkDto(2, title: 'Nighthawks', artist: 'Edward Hopper'),
      ];
      await repository.fetchFeedPage(1);
      api.fail = true;

      expect(ids(await repository.search('lilies')), [1]);
      expect(ids(await repository.search('hopper')), [2]);
    });

    test('offline without matches throws OfflineFailure', () {
      api.fail = true;

      expect(repository.search('monet'), throwsA(isA<OfflineFailure>()));
    });
  });

  test('finds other artworks by the same artist', () async {
    api.artworks = [
      artworkDto(1),
      artworkDto(2, artist: 'Claude Monet (French, 1840–1926)'),
      artworkDto(3, artist: 'Edward Hopper'),
    ];
    await repository.fetchFeedPage(1);

    final others = repository.watchByArtist('Claude Monet', excludingId: 1);

    expect(ids(await others.first), [2]);
  });

  test('saves the artwork of the day', () async {
    api.artworks = [artworkDto(7)];

    final picked = await repository.pickDailyArtwork();

    expect(picked.id, 7);
    expect(picked.pickedAt, isNotNull);
    expect(ids(await repository.watchRecentPicks().first), [7]);
  });

  test('turns HTML into plain text', () {
    const html = '<p>A <em>quiet</em> pond &amp; sky.</p>\n<p>Second.</p>\n';

    expect(htmlToPlainText(html), 'A quiet pond & sky.\n\nSecond.');
  });
}
