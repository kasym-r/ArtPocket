import 'package:artpocket/data/models/artwork.dart';

/// A personal collection with the data its card needs.
class Collection {
  const Collection({
    required this.id,
    required this.name,
    required this.createdAt,
    this.description = '',
    this.itemCount = 0,
    this.covers = const [],
  });

  final int id;
  final String name;
  final String description;
  final DateTime createdAt;
  final int itemCount;

  /// The first artworks, shown as a small deck.
  final List<Artwork> covers;
}

/// One artwork inside a collection.
class CollectionEntry {
  const CollectionEntry({
    required this.artwork,
    required this.addedAt,
    this.note,
  });

  final Artwork artwork;
  final DateTime addedAt;

  /// The user's own note, or null.
  final String? note;
}
