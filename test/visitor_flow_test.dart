import 'package:flutter_test/flutter_test.dart';
import 'package:smartmuseum/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Design A prioritizes speech and list over QR', (t) async {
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
    double top(String label) => t.getTopLeft(find.text(label)).dy;
    expect(top('Press to speak'), lessThan(top('Select from list')));
    expect(top('Select from list'), lessThan(top('Scan QR code')));
    await tap(find.byTooltip('Settings'));
    expect(find.text('Pilot study'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
