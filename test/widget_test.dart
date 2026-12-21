import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartmuseum/main.dart';
import 'package:smartmuseum/guide/catalog.dart';
import 'package:smartmuseum/guide/radio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('B01–05 time, ranking, expiry, rejection, reset', () {
    final s = Signals({
      'gapMs': 1600,
      'exitMs': 2400,
      'threshold': -65,
      'margin': 6,
      'dwellMs': 3000,
    });
    s.add('x', -50, 0);
    expect(s.candidates(3000), isEmpty);
    for (final i in [4000, 5000, 6000, 6900]) {
      s.add('x', -54, i);
      s.add('y', -56, i);
      s.add('z', -62, i);
    }
    expect(s.candidates(6900), isEmpty);
    for (final id in ['x', 'y', 'z']) {
      s.add(id, {'x': -54, 'y': -56, 'z': -62}[id]!, 7000);
    }
    expect(s.candidates(7000), ['x', 'y']);
    expect(s.candidates(7000, 'x'), ['y']);
    s.reject(['x'], 7000);
    s.add('y', -80, 7200);
    expect(s.candidates(7200), ['z']);
    expect(s.candidates(10000), isEmpty);
    s.clear();
    expect(s.readings, isEmpty);
  });
  test('protocol and unknown packet', () {
    expect(
      packetIds({
        76: [2, 21, ...List.filled(20, 1)],
      }, {}).first,
      'ibeacon:${'01' * 20}',
    );
    expect(packetIds({}, {}), isEmpty);
  });
  test('QR whitelist and full-title only', () async {
    final lib = await Collection.load();
    expect(lib.qr('https://example.com'), isNull);
    expect(lib.qr('QR-002')!.matches('Vincent', 'tr', exact: true), false);
    expect(
      lib.qr('QR-002')!.matches(' Arleslı   Kadın ', 'tr', exact: true),
      true,
    );
  });
  for (final b in [false, true]) {
    testWidgets('Design ${b ? "B" : "A"} reaches shared summary', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const SmartMuseumApp());
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      Future<void> tap(String label) async {
        final f = find.text(label).first;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap('Türkçe');
      await tap(b ? 'DESIGN B' : 'DESIGN A');
      if (b) {
        expect(find.byType(TextField), findsNothing);
        await tap('Tek eser');
        await tester.pump(const Duration(milliseconds: 3500));
        await tester.pump();
        expect(find.text('Evet'), findsOneWidget);
        await tester.pump(const Duration(seconds: 6));
        await tap('1 öneri');
        await tap('Evet');
      } else {
        await tester.enterText(find.byType(TextField), 'vincent');
        await tester.pumpAndSettle();
        expect(find.text('Üç Kadın'), findsNothing);
        await tap('Arleslı Kadın');
      }
      expect(find.textContaining('Bir kadın elini'), findsOneWidget);
      await tap('Daha fazla');
      await tester.scrollUntilVisible(
        find.text('Sanatçı'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tap('Sanatçı');
      expect(find.textContaining('Van Gogh kontrast'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('English, larger text, shortlist and explicit demo chat', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'lang': 'en', 'sizeB': 1.4});
    await tester.pumpWidget(const SmartMuseumApp());
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
    });
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final f = find.text(label).first;
      if (find.text(label).evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          find.text(label),
          140,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap('DESIGN B');
    await tap('Two candidates');
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('Three Women'), findsNothing);
    await tap('Shoes');
    await tester.pump(const Duration(seconds: 6));
    await tap('Ask AI');
    await tap('Who created this artwork?');
    expect(find.textContaining('Local summary'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
