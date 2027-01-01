import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartmuseum/main.dart';
import 'package:smartmuseum/guide/catalog.dart';
import 'package:smartmuseum/guide/radio.dart';

void main() {
  showDevelopmentControls = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All 30 records have bilingual stories, sources and offline answers',
    () async {
      final library = await Collection.load();
      expect(library.works, hasLength(30));
      for (final work in library.works) {
        expect(Uri.parse(work.data['source']).host, endsWith('metmuseum.org'));
        for (final lang in ['tr', 'en']) {
          final prompts = work.prompts(lang);
          expect(work.data[lang]['details'].length, greaterThan(90));
          expect(work.offlineAnswer(lang, prompts[0]), contains(work.artist));
          expect(
            work.offlineAnswer(lang, prompts[1]),
            contains(work.data[lang]['details']),
          );
          expect(
            work.offlineAnswer(lang, prompts[2]),
            contains(work.data[lang]['date']),
          );
          expect(
            work.offlineAnswer(lang, prompts[3]),
            work.data[lang]['categories'][1],
          );
          expect(
            work.offlineAnswer(lang, 'xyz'),
            contains(lang == 'tr' ? 'çevrimdışı' : 'offline'),
          );
        }
      }
    },
  );
  test('Signals down to -100 dBm qualify and close signals are listed', () {
    final signals = Signals({
      'gapMs': 1600,
      'exitMs': 2400,
      'threshold': -100,
      'margin': 6,
      'dwellMs': 3000,
    });
    for (final ms in [0, 1000, 2000]) {
      signals.add('a', -54, ms);
      signals.add('b', -57, ms);
      signals.add('c', -100, ms);
      signals.add('too-far', -101, ms);
    }
    expect(signals.candidates(2999), isEmpty);
    signals.add('a', -54, 3000);
    signals.add('b', -57, 3000);
    signals.add('c', -100, 3000);
    expect(signals.candidates(3000), ['a', 'b']);
    expect(signals.readings.containsKey('c'), isTrue);
    signals.add('a', -50, 3100);
    expect(signals.candidates(3100), ['a']);
  });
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
  test('New leader needs three seconds and a tie resets the timer', () {
    final s = Signals({
      'gapMs': 1600,
      'exitMs': 2400,
      'threshold': -100,
      'margin': 6,
      'dwellMs': 3000,
    });
    for (final ms in [0, 1000, 2000, 3000, 4000, 5000, 6000]) {
      s.add('a', -60, ms);
      s.add('b', ms == 2000 ? -59 : -50, ms);
      final live = s.rank(ms, mature: false);
      expect(s.stableLeader(live.length == 1 ? live.single : null), ms == 6000);
    }
    s.clear();
    expect(s.leader, isNull);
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
    expect(lib.beaconWorks.map((w) => w.id), [
      'artwork_18',
      'artwork_23',
      'artwork_07',
    ]);
    expect(lib.ordered('tr').map((w) => int.parse(w.id.substring(8))), [
      2,
      1,
      8,
      10,
      21,
      22,
      13,
      6,
      23,
      29,
      9,
      27,
      26,
      20,
      19,
      28,
      12,
      25,
      24,
      16,
      11,
      4,
      18,
      14,
      5,
      15,
      3,
      17,
      30,
      7,
    ]);
    expect(lib.ordered('en').map((w) => int.parse(w.id.substring(8))), [
      15,
      30,
      28,
      11,
      9,
      5,
      26,
      2,
      25,
      6,
      1,
      21,
      19,
      13,
      8,
      20,
      18,
      10,
      22,
      29,
      23,
      27,
      17,
      3,
      16,
      4,
      24,
      7,
      12,
      14,
    ]);
    for (final w in lib.beaconWorks) {
      expect(lib.qr(w.data['qrPayload']), same(w));
    }

    expect(lib.works.length, 30);
    expect(lib.config['devices'], hasLength(3));
    for (final w in lib.works) {
      expect(lib.qr(w.data['qrPayload']), same(w));
    }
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
        expect(find.text('Evet, aç'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('Evet, aç'), findsNothing);
        await tap('1 öneri');
        await tap('Evet, aç');
      } else {
        await tap('Listeden seç');
        await tester.enterText(find.byType(TextField), 'chardin');
        await tester.pumpAndSettle();
        expect(find.text('Üç Kadın'), findsNothing);
        await tap('Gümüş Çorbalık');
      }
      expect(find.textContaining('Gümüş bir kap'), findsOneWidget);
      await tap('Daha fazla');
      await tester.scrollUntilVisible(
        find.text('Sanatçı'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tap('Sanatçı');
      expect(find.textContaining('Jean Siméon Chardin · 1699'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('English, larger text, shortlist and offline museum answers', (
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
    await tap('The Death of Socrates');
    await tester.pump(const Duration(seconds: 6));
    await tap('Ask a question');
    await tap('Who created this artwork?');
    expect(find.textContaining('Jacques Louis David.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Dark collection, language change and inline details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'lang': 'en', 'darkTheme': true});
    await tester.pumpWidget(const SmartMuseumApp());
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
    });
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final f = find.text(label).first;
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap('DESIGN A');
    expect(
      Theme.of(tester.element(find.text('Scan QR code'))).brightness,
      Brightness.dark,
    );
    await tap('Select from list');
    await tester.enterText(find.byType(TextField), 'Shoe');
    await tester.pumpAndSettle();
    await tap('Shoes');
    await tester.scrollUntilVisible(
      find.text('Learn more'),
      140,
      scrollable: find.byType(Scrollable).first,
    );
    await tap('Learn more');
    await tap('EN');
    await tap('Türkçe');
    for (final label in ['Kısa', 'Orta', 'Uzun']) {
      expect(find.text(label), findsNothing);
    }
    await tester.scrollUntilVisible(
      find.text('Sanatçı'),
      140,
      scrollable: find.byType(Scrollable).first,
    );
    await tap('Sanatçı');
    await tap('Daha az');
    expect(find.text('Sanatçı'), findsNothing);
    expect(find.text('Daha fazla'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
