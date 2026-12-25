import 'dart:convert';

import 'package:flutter/services.dart';

String norm(String s) => s
    .trim()
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll('’', "'");

class Work {
  final Map data;
  Work(this.data);
  String get id => data['id'];
  String get artist => data['artist'];
  String get image => data['imageAsset'];
  String title(String lang) => data[lang]['title'];
  bool matches(String q, String lang, {bool exact = false}) {
    final names = [
      title(lang),
      data['originalTitle'] as String,
      if (!exact) artist,
    ];
    return names.any(
      (n) => exact ? norm(n) == norm(q) : norm(n).contains(norm(q)),
    );
  }
}

class Collection {
  final List<Work> works;
  final Map config;
  Collection(this.works, this.config) {
    for (final key in ['id', 'qrPayload', 'imageAsset']) {
      final values = works.map((w) => w.data[key]).toSet();
      if (values.length != works.length ||
          values.any((e) => e is! String || e.isEmpty)) {
        throw FormatException(key);
      }
    }
    for (final w in works) {
      for (final l in ['tr', 'en']) {
        final d = w.data[l];
        if (d['categories'].length != 5 ||
            [
              w.artist,
              w.data['originalTitle'],
              d['title'],
              d['summary'],
              d['details'],
              ...d['categories'],
            ].any((v) => v is! String || v.trim().isEmpty)) {
          throw FormatException(w.id);
        }
      }
    }
    final ids = <String>{}, keys = <String>{};
    for (final row in config['devices']) {
      if (!ids.add(row['artworkId']) ||
          !works.any((w) => w.id == row['artworkId'])) {
        throw const FormatException('artworkId');
      }
      if (row['identifier'] != '' && !keys.add(deviceKey(row))) {
        throw const FormatException('identifier');
      }
    }
    // Only works with physical beacons need a device entry.
  }
  static String deviceKey(Map r) =>
      '${r["protocol"]}:${r["identifier"]}'.toLowerCase();
  Work? qr(String? code) =>
      works.where((w) => w.data['qrPayload'] == code).firstOrNull;
  static Future<Collection> load() async {
    final list =
        jsonDecode(await rootBundle.loadString('assets/works.json')) as List;
    return Collection(
      list.map((m) => Work(m)).toList(),
      jsonDecode(await rootBundle.loadString('assets/beacons.json')),
    );
  }
}

class Signals {
  final Map config;
  Signals(this.config);
  final readings = <String, ({int first, int last, int power})>{};
  final rejected = <String, int>{};
  String? leader;
  int leadStart = 0;
  bool stableLeader(String? id) {
    if (id == null) {
      leader = null;
      return false;
    }
    final sample = readings[id]!;
    if (leader != id || sample.first > leadStart) {
      leader = id;
      leadStart = sample.last;
    }
    return sample.last - leadStart >= config['dwellMs'];
  }

  void clear() {
    leader = null;
    readings.clear();
    rejected.clear();
  }

  void reject(Iterable<String> ids, int now) {
    for (final id in ids) {
      rejected[id] = now;
    }
  }

  void add(String id, int power, int ms) {
    final prev = readings[id];
    if (power < config['threshold'] || power >= 0) {
      readings.remove(id);
      return;
    }
    if (rejected.containsKey(id) && ms - rejected[id]! <= config['exitMs']) {
      rejected[id] = ms;
    }
    final fresh = prev == null || ms - prev.last > config['gapMs'];
    readings[id] = (first: fresh ? ms : prev.first, last: ms, power: power);
  }

  List<String> candidates(int now, [String? active]) =>
      rank(now, active: active);
  List<String> rank(int now, {String? active, bool mature = true}) {
    readings.removeWhere((_, v) => now - v.last > config['gapMs']);
    rejected.removeWhere((_, t) => now - t > config['exitMs']);
    final sorted =
        readings.keys
            .where(
              (id) =>
                  id != active &&
                  !rejected.containsKey(id) &&
                  (!mature ||
                      readings[id]!.last - readings[id]!.first >=
                          config['dwellMs']),
            )
            .toList()
          ..sort((a, b) => readings[b]!.power.compareTo(readings[a]!.power));
    if (sorted.isEmpty) return [];
    final top = readings[sorted.first]!.power;
    return sorted
        .where((id) => top - readings[id]!.power < config['margin'])
        .toList();
  }
}
