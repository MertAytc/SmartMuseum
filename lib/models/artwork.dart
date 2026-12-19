/// Müzede sergilenen bir eser.
class Artwork {
  const Artwork({
    required this.id,
    required this.title,
    required this.artist,
    required this.period,
    required this.descriptionShort,
    required this.descriptionMedium,
    required this.descriptionLong,
    required this.image,
    required this.availableLanguages,
    required this.verifiedSource,
    required this.icon,
    this.beaconId,
  });

  /// Eser kimliği (yerel veya müze koleksiyon kaydı).
  final String id;

  /// Eser adı (görünür).
  final String title;

  /// Sanatçı / üretici.
  final String artist;

  /// Dönem / tarih aralığı.
  final String period;

  /// Kısa açıklama (ilk görünümde gösterilir).
  final String descriptionShort;

  /// Orta uzunlukta açıklama (detay seviyesi: Orta).
  final String descriptionMedium;

  /// Uzun açıklama (detay seviyesi: Uzun).
  final String descriptionLong;

  /// Eser görseli (dosya yolu veya asset). Yoksa yer tutucu gösterilir.
  final String image;

  /// İçeriğin mevcut olduğu diller (ISO kodları, ör: ['tr', 'en']).
  final List<String> availableLanguages;

  /// Müze tarafından doğrulanmış içerik mi?
  final bool verifiedSource;

  /// Emoji / simge (UI yer tutucu olarak kullanılır).
  final String icon;

  /// BLE beacon advertising kimliği (eşleştirme kurulduğunda doldurulur).
  final String? beaconId;

  /// Seçilen ayrıntı seviyesine göre uygun açıklamayı döner.
  String descriptionForLevel(String level) {
    switch (level) {
      case 'Kısa':
        return descriptionShort;
      case 'Orta':
        return descriptionMedium;
      case 'Uzun':
        return descriptionLong;
      default:
        return descriptionShort;
    }
  }
}

/// Beacon kimliği ile eser arasındaki kalıcı eşleme.
class BeaconArtworkMapping {
  const BeaconArtworkMapping({
    required this.beaconStableId,
    required this.artworkId,
    required this.museumId,
    this.room,
  });

  /// Doğrulanmış sabit beacon kimliği (reklam paketinden).
  final String beaconStableId;

  /// İlgili Artwork.id.
  final String artworkId;

  /// Müze kimliği.
  final String museumId;

  /// İsteğe bağlı oda / konum bilgisi.
  final String? room;
}

enum BeaconProximity {
  /// Cihaz beacon'ın hemen yanında (yaklaşık -55 dBm ve üzeri).
  immediate,
  /// Yakın mesafede (yaklaşık -70 dBm ile -55 dBm arası).
  near,
  /// Orta mesafede (yaklaşık -85 dBm ile -70 dBm arası).
  far,
  /// Sinyal çok zayıf ya da ölçülmedi.
  unknown,
}

class BeaconObservation {
  const BeaconObservation({
    required this.id,
    required this.name,
    required this.rssi,
    this.proximity = BeaconProximity.unknown,
    this.artworkId,
    this.lastSeen,
  });

  /// Cihazın BLE kimliği (tarama sırasında eşsizdir, geçicidir).
  final String id;

  /// İnsan tarafından okunabilir cihaz adı.
  final String name;

  /// Sinyal gücü (dBm).
  final int rssi;

  /// RSSI'den türetilmiş fiziksel yakınlık tahmini.
  final BeaconProximity proximity;

  /// Eğer bu beacon bir esere eşleştirilmişse ilgili Artwork.id.
  final String? artworkId;

  /// Son gözleme zamanı.
  final DateTime? lastSeen;

  /// İnsan için okunabilir yakınlık etiketi.
  String get proximityLabel {
    switch (proximity) {
      case BeaconProximity.immediate:
        return 'Çok yakın';
      case BeaconProximity.near:
        return 'Yakın';
      case BeaconProximity.far:
        return 'Uzak';
      case BeaconProximity.unknown:
        return 'Bilinmiyor';
    }
  }
}

/// RSSI değerinden fiziksel yakınlık sınıfını tahmin eder.
BeaconProximity proximityForRssi(int rssi) {
  if (rssi >= -55) return BeaconProximity.immediate;
  if (rssi >= -70) return BeaconProximity.near;
  if (rssi >= -85) return BeaconProximity.far;
  return BeaconProximity.unknown;
}
