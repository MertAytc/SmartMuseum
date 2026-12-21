import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'catalog.dart';

String hex(Iterable<int> bytes) =>
    bytes.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
Iterable<String> packetIds(
  Map<int, List<int>> makers,
  Map<String, List<int>> services,
) sync* {
  for (final pair in makers.entries) {
    final d = pair.value;
    if (pair.key == 76 && d.length >= 22 && d[0] == 2 && d[1] == 21) {
      yield 'ibeacon:${hex(d.skip(2).take(20))}';
    }
    yield 'manufacturer:${pair.key}:${hex(d)}';
  }
  for (final e in services.entries) {
    if ((e.key == 'feaa' || e.key.startsWith('0000feaa-')) &&
        e.value.length >= 18 &&
        e.value.first == 0) {
      yield 'eddystone:${hex(e.value.skip(2).take(16))}';
    }
  }
}

enum RadioStatus {
  starting,
  off,
  denied,
  missing,
  failed,
  on,
  paused,
  simulation,
}

class RadioSession {
  final Collection library;
  final void Function(RadioStatus) status;
  final void Function(String, int) observe;
  RadioSession(this.library, this.status, this.observe);
  StreamSubscription<List<ScanResult>>? packets;
  StreamSubscription<BluetoothAdapterState>? adapter;
  int generation = 0;
  Future<void> stop() async {
    generation++;
    await adapter?.cancel();
    await packets?.cancel();
    if (packets != null) {
      await FlutterBluePlus.stopScan();
      packets = null;
    }
  }

  Future<void> start() async {
    final token = ++generation;
    void report(RadioStatus s) {
      if (token == generation) status(s);
    }

    final mapping = {
      for (final r in library.config['devices'])
        if (r['identifier'] != '')
          Collection.deviceKey(r): r['artworkId'] as String,
    };
    if (mapping.isEmpty) {
      report(RadioStatus.missing);
      return;
    }
    try {
      bool legacy = false;
      if (defaultTargetPlatform == TargetPlatform.android) {
        legacy = (await DeviceInfoPlugin().androidInfo).version.sdkInt < 31;
        final requests = legacy
            ? [Permission.locationWhenInUse]
            : [Permission.bluetoothScan, Permission.bluetoothConnect];
        if ((await requests.request()).values.any((s) => !s.isGranted)) {
          report(RadioStatus.denied);
          return;
        }
      }
      if (token != generation) return;
      adapter = FlutterBluePlus.adapterState
          .where((s) => s != BluetoothAdapterState.unknown)
          .distinct()
          .listen((s) async {
            if (token != generation) return;
            if (s != BluetoothAdapterState.on) {
              report(
                s == BluetoothAdapterState.unauthorized
                    ? RadioStatus.denied
                    : RadioStatus.off,
              );
              return;
            }
            try {
              await packets?.cancel();
              if (token != generation) return;
              packets = FlutterBluePlus.onScanResults.listen((rows) {
                if (token != generation) return;
                for (final row in rows) {
                  final a = row.advertisementData;
                  for (final key in packetIds(
                    a.manufacturerData,
                    a.serviceData.map(
                      (k, v) => MapEntry(k.toString().toLowerCase(), v),
                    ),
                  )) {
                    final id = mapping[key];
                    if (id != null) observe(id, row.rssi);
                  }
                }
              }, onError: (_) => report(RadioStatus.failed));
              await FlutterBluePlus.startScan(
                continuousUpdates: true,
                oneByOne: true,
                androidUsesFineLocation: legacy,
                androidCheckLocationServices: legacy,
              );
              if (token != generation) {
                await FlutterBluePlus.stopScan();
                return;
              }
              report(RadioStatus.on);
            } catch (_) {
              report(RadioStatus.failed);
            }
          }, onError: (_) => report(RadioStatus.failed));
    } catch (_) {
      report(RadioStatus.failed);
    }
  }
}
