import 'package:artpocket/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void main() {
  test('builds the repositories from replaced data sources', () async {
    SharedPreferences.setMockInitialValues({});
    final db = memoryDatabase();
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        artApiProvider.overrideWithValue(FakeArtApi([artworkDto(1)])),
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final artworks = container.read(artworkRepositoryProvider);
    final collections = container.read(collectionRepositoryProvider);
    await artworks.fetchFeedPage(1);
    final id = await collections.create(name: 'Water');
    await collections.addArtwork(id, 1);

    expect((await collections.watchCollection(id).first)?.itemCount, 1);
    expect(
      container.read(settingsRepositoryProvider).read().dailyPickEnabled,
      isTrue,
    );
  });
}
