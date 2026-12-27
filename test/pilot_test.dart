import 'package:flutter_test/flutter_test.dart';
import 'package:smartmuseum/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'Paired median uses first completed unassisted attempts for both designs',
    () {
      String row(int i, String d, int ms) =>
          PilotTrial(i, 0, 'artwork_02', d, 'access').row(ms, opened: true);
      expect(
        pilotMetrics([
          row(1, 'A', 5000),
          row(1, 'B', 3000),
          row(2, 'A', 4000),
          row(2, 'B', 5000),
          row(3, 'A', 62000),
          row(3, 'B', 2000),
        ], 'en'),
        contains('median -0.50 s (n=2)'),
      );
    },
  );

  test('Distinct detection and identification, fixed observation window', () {
    PilotTrial trial(String task) => PilotTrial(2, 0, 'artwork_01', 'B', task);
    final hit = trial('approach')
      ..observe(3100, ['artwork_02'])
      ..observe(4200, ['artwork_01']);
    final miss = trial('approach')..observe(10000, ['artwork_01']);
    final alarm = trial('walk-by')..observe(4000, ['artwork_02']);
    final quiet = trial('walk-by');
    final rows = [hit, miss, alarm, quiet].map((t) => t.row(10000)).toList();
    expect(rows.first, contains('TP,10000,0,3100,artwork_02,false'));
    final stats = pilotMetrics(rows, 'en');
    expect(stats, contains('TP 1 · FP 1 · FN 1 · TN 1'));
    expect(stats, contains('Precision 50.0% · Recall 50.0%'));
    expect(stats, contains('Target included 0.0%'));
  });
  test('Timed access excludes assistance and distinguishes timeout and cancellation', () {
    final trial = PilotTrial(1, 0, 'artwork_02', 'A', 'access');
    expect(trial.row(59999, opened: true), contains('success'));
    expect(trial.row(61000, opened: true), contains('timeout,60000'));
    trial.assisted = true;
    expect(trial.row(5200, opened: true), contains('assisted'));
    expect(trial.row(8500, cancelled: true), contains('cancelled'));
  });
  testWidgets('Start a pilot and open the assigned story through the list', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 840);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'lang': 'en'});
    await t.pumpWidget(const SmartMuseumApp());
    for (int i = 0; i < 25 && find.text('DESIGN A').evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump();
    }
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.first);
      await t.pumpAndSettle();
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    await tap(find.text('DESIGN A'));
    await tap(find.byTooltip('Settings'));
    await tap(find.text('Pilot study'));
    await tap(find.text('Start trial'));
    await tap(find.text('Select from list'));
    await t.enterText(find.byType(TextField), 'Socrates');
    await t.pumpAndSettle();
    await tap(find.text('The Death of Socrates'));
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getStringList('pilot.rows.v1')!.single,
      contains('P1,A,access,artwork_18,success'),
    );
    await t.pumpWidget(const SizedBox());
  });
}
