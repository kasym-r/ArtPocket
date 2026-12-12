import 'package:artpocket/data/models/artwork.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Artwork byArtist(String artist) =>
      Artwork(id: 1, title: 'Lily', artist: artist);

  Artwork withRatio(double? ratio) =>
      Artwork(id: 1, title: 'Lily', aspectRatio: ratio);

  test('splits artist name and origin in both API formats', () {
    for (final text in [
      'Claude Monet\nFrench, 1840–1926',
      'Claude Monet (French, 1840–1926)',
    ]) {
      expect(byArtist(text).artistName, 'Claude Monet');
      expect(byArtist(text).artistOrigin, 'French, 1840–1926');
    }
  });

  test('keeps the whole text as name when there is no origin', () {
    expect(byArtist('Unknown artist').artistName, 'Unknown artist');
    expect(byArtist('Unknown artist').artistOrigin, isEmpty);
  });

  test('limits the display ratio', () {
    expect(withRatio(1.2).displayRatio, 1.2);
    expect(withRatio(0.1).displayRatio, 0.5);
    expect(withRatio(9).displayRatio, 1.8);
    expect(withRatio(null).displayRatio, 0.8);
  });

  test('builds the image address only when there is an image', () {
    const artwork = Artwork(id: 1, title: 'Lily', imageId: 'abc');

    expect(
      artwork.imageUrl(400),
      'https://www.artic.edu/iiif/2/abc/full/400,/0/default.jpg',
    );
    expect(withRatio(1).imageUrl(400), isNull);
  });
}
