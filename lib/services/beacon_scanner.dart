import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/artwork.dart';

class BeaconScanner {
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  final _observations = <String, BeaconObservation>{};
  final _controller = StreamController<List<BeaconObservation>>.broadcast();

  Stream<List<BeaconObservation>> get observations => _controller.stream;
  bool get isScanning => FlutterBluePlus.isScanningNow;

  Future<void> start() async {
    if (!await FlutterBluePlus.isSupported) {
      throw StateError('Bu telefonda Bluetooth Low Energy desteklenmiyor.');
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final scanPermission = await Permission.bluetoothScan.request();
      final connectPermission = await Permission.bluetoothConnect.request();
      if (!scanPermission.isGranted || !connectPermission.isGranted) {
        throw StateError('Beacon taraması için Bluetooth izinleri gerekli.');
      }
    }

    final adapterState = await FlutterBluePlus.adapterState.first;
    if (adapterState != BluetoothAdapterState.on) {
      throw StateError('Telefonun Bluetooth özelliğini açıp tekrar deneyin.');
    }

    _observations.clear();
    await _scanSubscription?.cancel();
    _scanSubscription = FlutterBluePlus.onScanResults.listen((results) {
      for (final result in results) {
        final id = result.device.remoteId.toString();
        final advertisedName = result.advertisementData.advName;
        final platformName = result.device.platformName;
        _observations[id] = BeaconObservation(
          id: id,
          name: advertisedName.isNotEmpty
              ? advertisedName
              : (platformName.isNotEmpty ? platformName : 'İsimsiz BLE cihazı'),
          rssi: result.rssi,
        );
      }

      final sorted = _observations.values.toList()
        ..sort((a, b) => b.rssi.compareTo(a.rssi));
      _controller.add(List.unmodifiable(sorted));
    }, onError: _controller.addError);

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 12));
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
