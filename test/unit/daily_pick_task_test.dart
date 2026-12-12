import 'package:artpocket/background/callback_dispatcher.dart';
import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeArtApi api;
  late AppDatabase db;
  late ArtworkRepository artworks;
  late FakeNotificationService notifications;

  setUp(() {
    api = FakeArtApi([artworkDto(7)]);
    db = memoryDatabase();
    artworks = ArtworkRepository(api, db, random: FirstChoiceRandom());
    notifications = FakeNotificationService();
  });
  tearDown(() => db.close());

  test('saves an artwork and shows one notification', () async {
    final success = await runDailyPick(artworks, notifications);

    final picks = await artworks.watchRecentPicks().first;
    expect(success, isTrue);
    expect(picks.single.id, 7);
    expect(notifications.shown.single.id, 7);
  });

  test('offline it shows nothing and asks for a retry', () async {
    api.fail = true;

    final success = await runDailyPick(artworks, notifications);

    expect(success, isFalse);
    expect(notifications.shown, isEmpty);
    expect(await artworks.watchRecentPicks().first, isEmpty);
  });
}
