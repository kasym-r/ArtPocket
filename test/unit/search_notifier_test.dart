import 'dart:async';

import 'package:artpocket/data/app_failure.dart';
import 'package:artpocket/data/models/artwork.dart';
import 'package:artpocket/data/repositories/artwork_repository.dart';
import 'package:artpocket/di/providers.dart';
import 'package:artpocket/ui/search/search_notifier.dart';
import 'package:artpocket/ui/search/search_state.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockArtworks extends Mock implements ArtworkRepository {}

void main() {
  const monet = [Artwork(id: 1, title: 'Water Lilies')];
  const hopper = [Artwork(id: 2, title: 'Nighthawks')];
  late _MockArtworks artworks;
  late ProviderContainer container;

  setUp(() {
    artworks = _MockArtworks();
    when(() => artworks.search('monet')).thenAnswer((_) async => monet);
    when(() => artworks.search('hopper')).thenAnswer((_) async => hopper);
    container = ProviderContainer(
      overrides: [artworkRepositoryProvider.overrideWithValue(artworks)],
    );
    addTearDown(container.dispose);
  });

  SearchNotifier notifier() => container.read(searchProvider.notifier);
  SearchState state() => container.read(searchProvider);

  // fakeAsync controls the clock, so the tests do not really wait 400 ms.

  test('fast typing sends one request', () {
    fakeAsync((clock) {
      for (final text in ['m', 'mo', 'mon', 'mone', 'monet', 'monet ']) {
        notifier().onQueryChanged(text);
        clock.elapse(const Duration(milliseconds: 100));
      }
      verifyNever(() => artworks.search(any()));

      clock.elapse(searchDebounce);

      verify(() => artworks.search('monet')).called(1);
      verifyNoMoreInteractions(artworks);
      expect(state(), isA<SearchData>());
      expect(state().results, monet);
    });
  });

  test('keeps the previous results while loading', () {
    fakeAsync((clock) {
      notifier().submit('monet');
      clock.flushMicrotasks();

      notifier().submit('hopper');

      expect(state(), isA<SearchLoading>());
      expect(state().results, monet);
      clock.flushMicrotasks();
      expect(state().results, hopper);
    });
  });

  test('ignores an old answer that arrives late', () {
    fakeAsync((clock) {
      final slowAnswer = Completer<List<Artwork>>();
      when(() => artworks.search('monet')).thenAnswer((_) => slowAnswer.future);
      notifier().submit('monet');
      notifier().submit('hopper');
      clock.flushMicrotasks();

      slowAnswer.complete(monet);
      clock.flushMicrotasks();

      expect(state().results, hopper);
    });
  });

  test('a waiting search stops on pause and starts on resume', () {
    fakeAsync((clock) {
      notifier().onQueryChanged('monet');
      notifier().pause();
      clock.elapse(const Duration(minutes: 1));
      verifyNever(() => artworks.search(any()));

      notifier().resume();
      clock.flushMicrotasks();

      expect(state().results, monet);
    });
  });

  test('empty text clears the results', () {
    fakeAsync((clock) {
      notifier().submit('monet');
      clock.flushMicrotasks();

      notifier().onQueryChanged('');

      expect(state(), isA<SearchIdle>());
      expect(state().results, isEmpty);
    });
  });

  test('shows empty when nothing is found', () {
    fakeAsync((clock) {
      when(() => artworks.search('xyz')).thenAnswer((_) async => []);

      notifier().submit('xyz');
      clock.flushMicrotasks();

      expect((state() as SearchEmpty).query, 'xyz');
    });
  });

  test('keeps the results after an error, and retry works', () {
    fakeAsync((clock) {
      notifier().submit('monet');
      clock.flushMicrotasks();
      when(
        () => artworks.search('hopper'),
      ).thenAnswer((_) async => throw const OfflineFailure());
      notifier().submit('hopper');
      clock.flushMicrotasks();
      expect((state() as SearchError).failure, isA<OfflineFailure>());
      expect(state().results, monet);

      when(() => artworks.search('hopper')).thenAnswer((_) async => hopper);
      notifier().retry();
      clock.flushMicrotasks();

      expect(state().results, hopper);
    });
  });
}
