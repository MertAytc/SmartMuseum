part of '../main.dart';

class PilotTrial {
  final int participant, started;
  final String target, design, task;
  PilotTrial(
    this.participant,
    this.started,
    this.target,
    this.design,
    this.task,
  );
  int get limit => task == 'access' ? 60000 : 10000;
  int wrong = 0;
  List<String> candidates = [];
  int? latency;
  bool assisted = false;
  void observe(int elapsed, List<String> ids) {
    if (elapsed >= limit || latency != null || ids.isEmpty) return;
    candidates = List.of(ids);
    latency = elapsed;
  }

  String row(int elapsed, {bool opened = false, bool cancelled = false}) {
    final event = latency != null;
    final result = cancelled
        ? 'cancelled'
        : task == 'access'
        ? (opened && elapsed <= limit
              ? (assisted ? 'assisted' : 'success')
              : 'timeout')
        : task == 'approach'
        ? (event ? 'TP' : 'FN')
        : (event ? 'FP' : 'TN');
    return [
      'P$participant',
      design,
      task,
      target,
      result,
      elapsed.clamp(0, limit),
      wrong,
      latency ?? '',
      candidates.join('|'),
      event ? candidates.contains(target) : '',
      assisted,
    ].join(',');
  }
}

extension _PilotControls on _Visit {
  static const storeKey = 'pilot.rows.v1';
  List<String> get pilotRows => app.prefs.getStringList(storeKey) ?? [];
  void finishPilot({bool opened = false, bool cancelled = false}) {
    final trial = pilot;
    if (trial == null) return;
    pilotTimer?.cancel();
    pilot = null;
    final row = trial.row(
      now - trial.started,
      opened: opened,
      cancelled: cancelled,
    );
    app.prefs.setStringList(storeKey, [...pilotRows, row]).then((saved) {
      if (mounted && !saved) notice(t('Kayıt başarısız', 'Save failed'));
    });
    if (mounted && !cancelled) {
      refresh();
      notice(t('Pilot tamamlandı', 'Trial complete'));
    }
  }

  Future<void> pilotMenu() async {
    var participant = app.prefs.getInt('pilot.participant') ?? 1;
    var target = lib.beaconWorks.first.id;
    var task = 'access';
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (c) => StatefulBuilder(
        builder: (c, update) {
          final rows = pilotRows;
          final ready =
              pilot == null &&
              current == null &&
              !browsing &&
              !paused &&
              scenario == 0 &&
              (!widget.b || status == RadioStatus.on);
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading('Pilot · $key', 24),
                  Text(
                    t(
                      'Katılımcının onayıyla başlat. Kod, eser, süre ve sonuç yerel olarak kaydedilir.',
                      'Start with consent. Code, artwork, time and result stay on this device.',
                    ),
                  ),
                  if (pilot == null) ...[
                    DropdownButton<int>(
                      isExpanded: true,
                      value: participant,
                      items: [
                        for (int i = 1; i <= 8; i++)
                          DropdownMenuItem(value: i, child: Text('P$i')),
                      ],
                      onChanged: (v) => update(() => participant = v!),
                    ),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: target,
                      items: [
                        for (final w in lib.beaconWorks)
                          DropdownMenuItem(
                            value: w.id,
                            child: Text(w.title(lang)),
                          ),
                      ],
                      onChanged: (v) => update(() => target = v!),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final type in [
                          'access',
                          if (widget.b) ...['approach', 'walk-by'],
                        ])
                          ChoiceChip(
                            label: Text(
                              type == 'access'
                                  ? t('Erişim · 60 sn', 'Access · 60 s')
                                  : type == 'approach'
                                  ? t('Yaklaş · 10 sn', 'Approach · 10 s')
                                  : t('Geç · 10 sn', 'Walk by · 10 s'),
                            ),
                            selected: task == type,
                            onSelected: (_) => update(() => task = type),
                          ),
                      ],
                    ),
                    if (!ready)
                      Text(
                        t(
                          'Ana seçim ekranına dön. B için canlı tarama açık olmalı.',
                          'Return to the selection screen. B requires live scanning.',
                        ),
                      ),
                    gap,
                    FilledButton(
                      onPressed: !ready
                          ? null
                          : () {
                              Navigator.pop(c);
                              app.prefs.setInt(
                                'pilot.participant',
                                participant,
                              );
                              reset();
                              pilot = PilotTrial(
                                participant,
                                now,
                                target,
                                key,
                                task,
                              );
                              pilotTimer = Timer(
                                Duration(milliseconds: pilot!.limit),
                                () => finishPilot(),
                              );
                              refresh();
                            },
                      child: Text(t('Başlat', 'Start trial')),
                    ),
                  ] else ...[
                    if (pilot!.task == 'access')
                      TextButton(
                        onPressed: () {
                          pilot!.assisted = true;
                          Navigator.pop(c);
                        },
                        child: Text(t('Yardım verildi', 'Mark assisted')),
                      ),
                    TextButton(
                      onPressed: () {
                        finishPilot(cancelled: true);
                        Navigator.pop(c);
                        refresh();
                      },
                      child: Text(t('Denemeyi iptal et', 'Cancel trial')),
                    ),
                  ],
                  if (rows.isNotEmpty) ...[
                    gap,
                    Text(pilotMetrics(rows, lang)),
                    gap,
                    Text(t('Son kayıt', 'Latest result')),
                    SelectableText(rows.last),
                    OutlinedButton(
                      onPressed: () async {
                        final csv = [
                          'participant,design,task,target,result,elapsed_ms,wrong_opens,first_suggestion_ms,candidates,target_present,assisted',
                          ...rows,
                        ].join('\n');
                        await Clipboard.setData(ClipboardData(text: csv));
                        if (c.mounted) {
                          Navigator.pop(c);
                          notice(t('CSV kopyalandı', 'CSV copied'));
                        }
                      },
                      child: Text(
                        "${t('CSV kopyala', 'Copy CSV')} (${rows.length})",
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

String pilotMetrics(List<String> rows, String lang) {
  final entries = rows
      .map((e) => e.split(','))
      .where((r) => r.length == 11 && r[4] != 'cancelled')
      .toList();
  int count(String label) => entries.where((r) => r[4] == label).length;
  final tp = count('TP'), fp = count('FP'), fn = count('FN'), tn = count('TN');
  String ratio(int a, int b) =>
      b == 0 ? '—' : '${(100 * a / b).toStringAsFixed(1)}%';
  final access = entries.where((r) => r[2] == 'access');
  final lines = <String>[];
  for (final design in ['A', 'B']) {
    final group = access.where((r) => r[1] == design);
    final ok = group.where((r) => r[4] == 'success').length;
    lines.add(
      '$design · $ok/${group.length} ${lang == 'tr' ? 'yardımsız başarı' : 'unassisted successes'}',
    );
  }
  lines.add('TP $tp · FP $fp · FN $fn · TN $tn');
  lines.add('Precision ${ratio(tp, tp + fp)} · Recall ${ratio(tp, tp + fn)}');
  lines.add(
    '${lang == 'tr' ? 'Yanlış alarm' : 'False alarm'} ${ratio(fp, fp + tn)}',
  );
  final matches = entries.where((r) => r[4] == 'TP');
  lines.add(
    '${lang == 'tr' ? 'Hedef listede' : 'Target included'} ${ratio(matches.where((r) => r[9] == 'true').length, tp)}',
  );
  final paired = <int>[];
  for (var i = 1; i <= 8; i++) {
    final own = access.where((r) => r.first == 'P$i');
    final a = own.where((r) => r[1] == 'A');
    final b = own.where((r) => r[1] == 'B');
    if (a.isEmpty ||
        b.isEmpty ||
        a.first[4] != 'success' ||
        b.first[4] != 'success') {
      continue;
    }
    paired.add(int.parse(b.first[5]) - int.parse(a.first[5]));
  }
  if (paired.isNotEmpty) {
    paired.sort();
    final middle = paired.length ~/ 2;
    final median = (paired[middle] + paired[(paired.length - 1) ~/ 2]) / 2000;
    lines.add(
      "B − A · ${lang == 'tr' ? 'medyan' : 'median'} ${median.toStringAsFixed(2)} s (n=${paired.length})",
    );
  }
  return lines.join('\n');
}
