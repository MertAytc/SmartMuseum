import 'package:flutter_test/flutter_test.dart';

import 'package:smartmuseum/models/artwork.dart';

void main() {
  final artwork = Artwork(
    id: 'artwork-1',
    title: 'Eser A',
    artist: 'Sanatçı',
    period: '20. yüzyıl',
    descriptionShort: 'Kısa açıklama.',
    descriptionMedium: 'Orta uzunluktaki açıklama.',
    descriptionLong: 'Uzun ve kapsamlı açıklama.',
    image: '',
    availableLanguages: const ['tr'],
    verifiedSource: false,
    icon: '🖼️',
  );

  test('descriptionForLevel returns short for "Kısa"', () {
    expect(artwork.descriptionForLevel('Kısa'), 'Kısa açıklama.');
  });

  test('descriptionForLevel returns medium for "Orta"', () {
    expect(artwork.descriptionForLevel('Orta'), 'Orta uzunluktaki açıklama.');
  });

  test('descriptionForLevel returns long for "Uzun"', () {
    expect(artwork.descriptionForLevel('Uzun'), 'Uzun ve kapsamlı açıklama.');
  });

  test('descriptionForLevel falls back to short for unknown level', () {
    expect(artwork.descriptionForLevel('Geçersiz'), 'Kısa açıklama.');
  });

  test('beaconId is null by default', () {
    expect(artwork.beaconId, isNull);
  });

  test('verifiedSource is false for demo artwork', () {
    expect(artwork.verifiedSource, isFalse);
  });
}
