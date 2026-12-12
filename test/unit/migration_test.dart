import 'package:artpocket/data/db/app_database.dart';
import 'package:artpocket/data/repositories/collection_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// The tables exactly as version 1 of the app created them.
const _createVersion1 = '''
CREATE TABLE "artworks" (
  "id" INTEGER NOT NULL, "title" TEXT NOT NULL,
  "artist" TEXT NOT NULL DEFAULT '', "date_display" TEXT NOT NULL DEFAULT '',
  "description" TEXT NOT NULL DEFAULT '', "medium" TEXT NOT NULL DEFAULT '',
  "image_id" TEXT NULL, "alt_text" TEXT NULL, "lqip" TEXT NULL,
  "aspect_ratio" REAL NULL, "color_hue" REAL NULL,
  "color_saturation" REAL NULL, "color_lightness" REAL NULL,
  "feed_order" INTEGER NULL, "fetched_at" INTEGER NOT NULL,
  "picked_at" INTEGER NULL, PRIMARY KEY ("id"));
CREATE TABLE "collections" (
  "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL,
  "description" TEXT NOT NULL DEFAULT '', "created_at" INTEGER NOT NULL);
CREATE TABLE "collection_items" (
  "collection_id" INTEGER NOT NULL
    REFERENCES collections (id) ON DELETE CASCADE,
  "artwork_id" INTEGER NOT NULL REFERENCES artworks (id),
  "added_at" INTEGER NOT NULL, PRIMARY KEY ("collection_id", "artwork_id"));
PRAGMA user_version = 1;
''';

const _userData = '''
INSERT INTO artworks (id, title, fetched_at) VALUES (7, 'Water Lilies', 0);
INSERT INTO collections (id, name, created_at) VALUES (1, 'Quiet water', 0);
INSERT INTO collection_items VALUES (1, 7, 0);
''';

void main() {
  test('upgrades version 1 to 2 and keeps the user data', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (sqlite) => sqlite
          ..execute(_createVersion1)
          ..execute(_userData),
      ),
    );
    addTearDown(db.close);
    final collections = CollectionRepository(db);

    final collection = (await collections.watchCollections().first).single;
    final oldEntry = (await collections.watchEntries(1).first).single;
    expect(collection.name, 'Quiet water');
    expect(oldEntry.artwork.title, 'Water Lilies');
    expect(oldEntry.note, isNull);

    await collections.updateNote(1, 7, 'Room 243');
    final newEntry = (await collections.watchEntries(1).first).single;
    expect(newEntry.note, 'Room 243');
  });
}
