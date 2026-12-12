import 'package:artpocket/data/db/tables.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// The local SQLite database: the single source of truth of the app.
@DriftDatabase(tables: [Artworks, Collections, CollectionItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the database file on the device. The app and the background task
  /// share one connection, so a write in one is seen by the other.
  AppDatabase.defaults()
    : super(
        driftDatabase(
          name: 'artpocket',
          native: const DriftNativeOptions(shareAcrossIsolates: true),
        ),
      );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Runs only for users who already have an older database.
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(collectionItems, collectionItems.note);
      }
    },
    // SQLite ignores foreign keys unless we switch them on.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
