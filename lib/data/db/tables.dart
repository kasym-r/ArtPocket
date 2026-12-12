import 'package:drift/drift.dart';

/// Every artwork we have downloaded.
@DataClassName('ArtworkRow')
class Artworks extends Table {
  /// The id from the API, so it is not auto-incremented.
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get artist => text().withDefault(const Constant(''))();
  TextColumn get dateDisplay => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get medium => text().withDefault(const Constant(''))();
  TextColumn get imageId => text().nullable()();
  TextColumn get altText => text().nullable()();
  TextColumn get lqip => text().nullable()();

  /// Image width divided by height.
  RealColumn get aspectRatio => real().nullable()();
  RealColumn get colorHue => real().nullable()();
  RealColumn get colorSaturation => real().nullable()();
  RealColumn get colorLightness => real().nullable()();

  /// Position in the Discover feed. Null: not part of the feed.
  IntColumn get feedOrder => integer().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  /// When the daily task picked this artwork. Null: never picked.
  DateTimeColumn get pickedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Collections created by the user.
@DataClassName('CollectionRow')
class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The limits must be plain numbers: drift_dev ignores named constants here.
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Which artwork is in which collection (many-to-many).
@DataClassName('CollectionItemRow')
class CollectionItems extends Table {
  /// Deleting a collection also deletes its items, but not the artworks.
  IntColumn get collectionId =>
      integer().references(Collections, #id, onDelete: KeyAction.cascade)();
  IntColumn get artworkId => integer().references(Artworks, #id)();
  DateTimeColumn get addedAt => dateTime()();

  /// The user's own note. Added in schema version 2.
  TextColumn get note => text().nullable()();

  /// The pair is unique: an artwork can be in a collection only once.
  @override
  Set<Column> get primaryKey => {collectionId, artworkId};
}
