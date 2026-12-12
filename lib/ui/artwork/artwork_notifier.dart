import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One artwork by id. The state is an [AsyncValue]: loading, error or data.
/// Closed automatically when its page is closed.
final artworkProvider = StreamNotifierProvider.autoDispose
    .family<ArtworkNotifier, Artwork, int>(ArtworkNotifier.new);

/// Identifies the "More by" row of one artwork page.
typedef MoreByArtist = ({String artistName, int excludingId});

/// Other stored artworks by the same artist.
final moreByArtistProvider = StreamProvider.autoDispose
    .family<List<Artwork>, MoreByArtist>(
      (ref, key) => ref
          .watch(artworkRepositoryProvider)
          .watchByArtist(key.artistName, excludingId: key.excludingId),
    );

class ArtworkNotifier extends AutoDisposeFamilyStreamNotifier<Artwork, int> {
  @override
  Stream<Artwork> build(int id) async* {
    final artworks = ref.watch(artworkRepositoryProvider);
    await artworks.ensureArtwork(id);
    yield* artworks
        .watchArtwork(id)
        .where((artwork) => artwork != null)
        .cast<Artwork>();
  }

  /// Tries again after an error.
  void retry() => ref.invalidateSelf();
}
