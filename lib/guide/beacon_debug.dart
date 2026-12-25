part of '../main.dart';

class _SignalHistory {
  final values = <int>[];
  int last = 0;

  void add(int power, int ms) {
    last = ms;
    values.add(power);
    if (values.length > 24) values.removeAt(0);
  }

  double get mean => values.reduce((a, b) => a + b) / values.length;
}

extension _BeaconDebug on _Visit {
  Widget beaconDebug() {
    final ms = now;
    final config = lib.config;
    final dwell = config['dwellMs'] as int;
    final live =
        samples.keys
            .where((id) => ms - samples[id]!.last <= (config['gapMs'] as int))
            .toList()
          ..sort(
            (a, b) =>
                samples[b]!.values.last.compareTo(samples[a]!.values.last),
          );
    String title(String id) =>
        lib.works.firstWhere((w) => w.id == id).title(lang);
    String seconds(int n) => (n / 1000).toStringAsFixed(1);
    void close() {
      debugging = false;
      reset();
      refresh();
    }

    Widget card(Map device) {
      final id = device['artworkId'] as String;
      final sample = samples[id];
      final active = live.contains(id);
      final reading = signals.readings[id];
      final elapsed = active && reading != null
          ? reading.last - reading.first
          : 0;
      final selected = nearby.contains(id);
      return Card(
        color: selected ? const Color(0xffd9f2e9) : Colors.white,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                children: [
                  Text(
                    title(id),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    active ? '${sample!.values.last} dBm' : '—',
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              Text(device['identifier'] as String),
              if (sample == null)
                Text(t('Henüz sinyal yok', 'No signal yet'))
              else ...[
                Text(
                  '${t("Son paket", "Last packet")} • ${seconds(ms - sample.last)} s'
                  '    ${t("Ortalama", "Mean")} • ${sample.mean.toStringAsFixed(1)} dBm',
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(24, (i) {
                      final index = i - (24 - sample.values.length);
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          height: index < 0
                              ? 0.0
                              : ((sample.values[index] + 100) / 70)
                                        .clamp(.04, 1.0)
                                        .toDouble() *
                                    36,
                          color: active ? green : Colors.grey,
                        ),
                      );
                    }),
                  ),
                ),
                if (!active) Text(t('Sinyal güncel değil', 'Signal expired')),
              ],
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: (elapsed / dwell).clamp(0.0, 1.0).toDouble(),
              ),
              Text(
                '${t("Eşik üstünde", "Above threshold")} • ${seconds(elapsed)} / ${seconds(dwell)} s',
              ),
            ],
          ),
        ),
      );
    }

    final running =
        status == RadioStatus.on || status == RadioStatus.simulation;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (ok, _) {
        if (!ok) close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: close),
          title: const Text('Beacon Debug'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              heading(
                '${live.length}/${config['devices'].length}  ${t("aktif", "live")}',
                24,
              ),
              Text(scanMessage),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(t('Gerçek BLE', 'Live BLE')),
                    selected: scenario == 0,
                    onSelected: (_) => scan(),
                  ),
                  ChoiceChip(
                    label: Text(t('Manuel RSSI', 'Manual RSSI')),
                    selected: scenario == _Visit.manual,
                    onSelected: (_) => openManual(),
                  ),
                ],
              ),
              if (scenario == _Visit.manual) ...[
                for (final device in config['devices'])
                  Builder(
                    builder: (_) {
                      final id = device['artworkId'] as String;
                      final power = powers[id]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${title(id)} · ${device["identifier"]}'),
                          Row(
                            children: [
                              Expanded(
                                child: Slider(
                                  value: power.toDouble(),
                                  min: -100,
                                  max: -30,
                                  divisions: 70,
                                  label: '$power dBm',
                                  onChanged: (v) {
                                    powers[id] = v.round();
                                    refresh();
                                  },
                                ),
                              ),
                              SizedBox(width: 84, child: Text('$power dBm')),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                FilledButton(
                  onPressed: close,
                  child: Text(t('Design B’de göster', 'Show in Design B')),
                ),
              ],
              if (status == RadioStatus.denied || status == RadioStatus.failed)
                TextButton(
                  onPressed: openAppSettings,
                  child: Text(t('Ayarları aç', 'Open settings')),
                ),
              Wrap(
                spacing: 10,
                children: [
                  FilledButton(
                    onPressed: status == RadioStatus.starting
                        ? null
                        : () => scan(sim: scenario, pause: running),
                    child: Text(
                      running ? t('Durdur', 'Stop') : t('Başlat', 'Start'),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      if (scenario == _Visit.manual) {
                        powers.updateAll((_, _) => -85);
                      }
                      reset();
                      refresh();
                    },
                    child: Text(t('Sıfırla', 'Reset')),
                  ),
                ],
              ),
              gap,
              Text(
                '${t("En güçlü", "Strongest")} • ${live.isEmpty ? "—" : title(live.first)}',
              ),
              Text(
                '${t("Öneri", "Suggestion")} • ${nearby.isEmpty ? "—" : nearby.map(title).join(" / ")}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),
              Text(
                '${t("Eşik", "Threshold")} ≥ ${config["threshold"]} dBm    '
                '${t("Yakın sinyal farkı", "Close signal gap")} < ${config["margin"]} dB',
              ),
              gap,
              for (final device in config['devices']) card(device),
              Text(
                t(
                  'Çubuklar ve ortalama son 24 paketi gösterir. Öneri için anlık RSSI kullanılır.',
                  'Bars and mean show up to 24 recent packets. Suggestions use live RSSI.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
