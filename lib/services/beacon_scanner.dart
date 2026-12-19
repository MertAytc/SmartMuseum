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

class BeaconScanner {
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  final _observations = <String, BeaconObservation>{};

  /// Beacon advertising kimliği -> Artwork.id eşleme haritası.
  final _beaconToArtwork = <String, String>{};

  final _controller = StreamController<List<BeaconObservation>>.broadcast();

  /// Minimum kabul edilen RSSI (dBm). Bu değerden zayıf sinyaller filtrelenir.
  int minRssi = -100;

  /// Tarama süresi (saniye).
  int scanTimeoutSeconds = 12;

  Stream<List<BeaconObservation>> get observations => _controller.stream;
  bool get isScanning => FlutterBluePlus.isScanningNow;

  /// Belirtilen beacon kimliğini bir esere eşler.
  void registerBeacon(String beaconId, String artworkId) {
    _beaconToArtwork[beaconId] = artworkId;
  }

  /// Beacon kimliğiyle ilişkili Artwork.id'yi döner, eşleşme yoksa null.
  String? artworkIdForBeacon(String beaconId) =>
      _beaconToArtwork[beaconId];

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
    await _scanSubscription?.cancel();

    _scanSubscription = FlutterBluePlus.onScanResults.listen(
      (results) {
        final found = <String, BeaconObservation>{};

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

          found[id] = BeaconObservation(
            id: id,
            name: name,
            rssi: rssi,
            proximity: proximityForRssi(rssi),
            artworkId: artworkIdForBeacon(id),
          );
        }

        // Mevcut gözlemleri güncelle: yeni gelenlerle eşleşmeyenleri kaldır,
        // mevcut olanları koruyarak titreşimi azalt.
        _observations
          ..clear()
          ..addAll(found);

        final sorted = _observations.values.toList()
          ..sort((a, b) => b.rssi.compareTo(a.rssi));
        _controller.add(List.unmodifiable(sorted));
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
  }
}
