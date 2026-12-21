import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/artwork.dart';

/// Beacon tarama servisi sırasında oluşan hatalar.
class BeaconScannerException implements Exception {
  final String message;
  const BeaconScannerException(this.message);

  @override
  String toString() => 'BeaconScannerException: $message';
}

/// Tek bir beacon gözlemi.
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

/// Beacon tarama servisi.
///
/// Midas Touch önleme stratejileri:
/// - Minimum dwell time: bir beacon önerilmeden önce sürekli görülmesi gerekir
/// - Suggestion cooldown: reddedilen bir beacon tekrar önerilmeden bekleme
/// - Active artwork lock: kullanıcı aktif bir esere bakarken otomatik geçiş yok
/// - Multiple candidate handling: benzer sinyal güçlerinde rastgele seçim yok
class BeaconScanner {
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  final _observations = <String, BeaconObservation>{};

  /// Beacon advertising kimliği -> Artwork.id eşleme haritası.
  final _beaconToArtwork = <String, String>{};

  /// Her beacon için son kabul edilen RSSI (histerezis için).
  final _lastAcceptedRssi = <String, int>{};

  /// Beacon'ın ilk görünüş zamanı (dwell time takibi için).
  final _firstSeenTimes = <String, DateTime>{};

  /// Reddedilen beacon'lar için son öneri zamanı (cooldown için).
  final _suggestionCooldownTimes = <String, DateTime>{};

  final _controller = StreamController<List<BeaconObservation>>.broadcast();

  /// Önerilen artwork'ı yayınlayan ayrı akış.
  final _suggestionController = StreamController<String?>.broadcast();

  /// Minimum kabul edilen RSSI (dBm). Bu değerden zayıf sinyaller filtrelenir.
  int minRssi = -100;

  /// RSSI histerezis eşiği (dBm).
  int rssiHysteresisThreshold = 5;

  /// Minimum dwell time (saniye). Bu süre boyunca görünen bir beacon
  /// önerilmeye aday olabilir.
  int minDwellTimeSeconds = 3;

  /// Suggestion cooldown (saniye). Reddedilen bir beacon bu süre boyunca
  /// tekrar önerilmez.
  int suggestionCooldownSeconds = 10;

  /// Tarama süresi (saniye).
  int scanTimeoutSeconds = 12;

  /// Aktif artwork lock. Belirli bir artwork kilitlendiğinde otomatik
  /// beacon önerileri durdurulur (Midas Touch önleme).
  String? _activeArtworkLock;

  /// Son önerilen artwork ID.
  String? _lastSuggestedArtworkId;

  Stream<List<BeaconObservation>> get observations => _controller.stream;

  /// Önerilen artwork'ı dinlemek için akış.
  Stream<String?> get suggestedArtwork => _suggestionController.stream;

  bool get isScanning => FlutterBluePlus.isScanningNow;

  /// Aktif artwork kilidini ayarlar. Null kilidi kaldırır.
  void setActiveArtworkLock(String? artworkId) {
    _activeArtworkLock = artworkId;
    if (artworkId != null) {
      // Kilitlendiğinde suggestion'ı sıfırla.
      _lastSuggestedArtworkId = null;
      _suggestionController.add(null);
    }
  }

  /// Belirtilen beacon kimliğini bir esere eşler.
  void registerBeacon(String beaconId, String artworkId) {
    _beaconToArtwork[beaconId] = artworkId;
  }

  /// Beacon kimliğiyle ilişkili Artwork.id'yi döner, eşleşme yoksa null.
  String? artworkIdForBeacon(String beaconId) =>
      _beaconToArtwork[beaconId];

  /// Belirtilen beacon'ı cooldown'dan çıkarır (kullanıcı tekrar görmek istediğinde).
  void clearCooldown(String beaconId) {
    _suggestionCooldownTimes.remove(beaconId);
  }

  Future<void> start() async {
    if (!await FlutterBluePlus.isSupported) {
      throw BeaconScannerException(
        'Bu telefonda Bluetooth Low Energy desteklenmiyor.',
      );
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final scanPermission = await Permission.bluetoothScan.request();
      final connectPermission = await Permission.bluetoothConnect.request();
      if (!scanPermission.isGranted || !connectPermission.isGranted) {
        throw BeaconScannerException(
          'Beacon taraması için Bluetooth izinleri gerekli.',
        );
      }
    }

    final adapterState = await FlutterBluePlus.adapterState.first;
    if (adapterState != BluetoothAdapterState.on) {
      throw BeaconScannerException(
        'Telefonun Bluetooth özelliğini açıp tekrar deneyin.',
      );
    }

    _observations.clear();
    _firstSeenTimes.clear();
    await _scanSubscription?.cancel();

    _scanSubscription = FlutterBluePlus.onScanResults.listen(
      (results) {
        final found = <String, BeaconObservation>{};
        final now = DateTime.now();

        for (final result in results) {
          final rssi = result.rssi;
          if (rssi < minRssi) continue;

          final id = result.device.remoteId.toString();
          final advertisedName = result.advertisementData.advName;
          final platformName = result.device.platformName;
          final name = advertisedName.isNotEmpty
              ? advertisedName
              : (platformName.isNotEmpty
                  ? platformName
                  : 'İsimsiz BLE cihazı');

          // İlk görünüş zamanını kaydet.
          _firstSeenTimes.putIfAbsent(id, () => now);

          found[id] = BeaconObservation(
            id: id,
            name: name,
            rssi: rssi,
            proximity: proximityForRssi(rssi),
            artworkId: artworkIdForBeacon(id),
            lastSeen: now,
          );
        }

        // Histerezisli güncelleme.
        for (final entry in found.entries) {
          final id = entry.key;
          final observation = entry.value;
          final previousRssi = _lastAcceptedRssi[id];

          if (previousRssi != null &&
              (observation.rssi - previousRssi).abs() <
                  rssiHysteresisThreshold) {
            found[id] = BeaconObservation(
              id: observation.id,
              name: observation.name,
              rssi: previousRssi,
              proximity: proximityForRssi(previousRssi),
              artworkId: observation.artworkId,
              lastSeen: observation.lastSeen,
            );
          } else {
            _lastAcceptedRssi[id] = observation.rssi;
          }
        }

        // Görünmeyen beacon'ları temizle ama dwell time bilgisini koru.
        final currentIds = found.keys.toSet();
        _observations.removeWhere((key, _) => !currentIds.contains(key));
        _lastAcceptedRssi.removeWhere((key, _) => !currentIds.contains(key));

        _observations
          ..clear()
          ..addAll(found);

        final sorted = _observations.values.toList()
          ..sort((a, b) => b.rssi.compareTo(a.rssi));
        _controller.add(List.unmodifiable(sorted));

        // Suggestion değerlendirmesi (active artwork lock yoksa).
        if (_activeArtworkLock == null) {
          _evaluateSuggestion(now);
        }
      },
      onError: (Object error, StackTrace? stackTrace) {
        _controller.addError(
          BeaconScannerException('Tarama sırasında hata oluştu: $error'),
          stackTrace,
        );
      },
    );

    await FlutterBluePlus.startScan(
      timeout: Duration(seconds: scanTimeoutSeconds),
    );
  }

  /// En iyi uygun beacon'ı değerlendirir ve önerir.
  void _evaluateSuggestion(DateTime now) {
    final candidates = <BeaconObservation>[];

    for (final obs in _observations.values) {
      // Cooldown kontrolü.
      final cooldownTime = _suggestionCooldownTimes[obs.id];
      if (cooldownTime != null &&
          now.difference(cooldownTime).inSeconds <
              suggestionCooldownSeconds) {
        continue;
      }

      // Dwell time kontrolü.
      final firstSeen = _firstSeenTimes[obs.id];
      if (firstSeen == null ||
          now.difference(firstSeen).inSeconds < minDwellTimeSeconds) {
        continue;
      }

      // Sadece eşleştirilmiş beacon'ları öner.
      if (obs.artworkId == null) continue;

      candidates.add(obs);
    }

    if (candidates.isEmpty) {
      _suggestionController.add(null);
      return;
    }

    // En güçlü sinyali olanı seç (çakışma durumunda ilk sırada olan).
    candidates.sort((a, b) => b.rssi.compareTo(a.rssi));
    final best = candidates.first;

    // Aynı artwork zaten önerilmişse tekrar önerme.
    if (best.artworkId == _lastSuggestedArtworkId) return;

    _lastSuggestedArtworkId = best.artworkId;
    _suggestionController.add(best.artworkId);
  }

  /// Belirtilen beacon'ı cooldown'a alır (kullanıcı reddettiğinde çağrılır).
  void dismissBeacon(String beaconId) {
    _suggestionCooldownTimes[beaconId] = DateTime.now();
    _lastSuggestedArtworkId = null;
    _suggestionController.add(null);
  }

  Future<void> stop() async {
    if (FlutterBluePlus.isScanningNow) {
      await FlutterBluePlus.stopScan();
    }
    await _scanSubscription?.cancel();
    _scanSubscription = null;
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
    await _suggestionController.close();
  }
}
