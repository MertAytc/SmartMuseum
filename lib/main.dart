import 'dart:async';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import 'package:clock/clock.dart' as time;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:http/http.dart' as http;

import 'guide/catalog.dart';
import 'guide/radio.dart';
part 'guide/visit.dart';
part 'guide/beacon_debug.dart';
part 'guide/input.dart';
part 'guide/story.dart';
part 'guide/pilot.dart';
part 'guide/museum_design.dart';

void main() => runApp(const SmartMuseumApp());
const ink = Color(0xff102b35),
    green = Color(0xff005c39),
    paper = Color(0xfffaf8f2),
    gold = Color(0xff8cddbb);
const demo = kDebugMode || bool.fromEnvironment('DEMO');
// Geçici geliştirme arayüzü. Normal kullanımda kapalıdır.
bool showDevelopmentControls = false;
const gap = SizedBox(height: 16);
typedef Translate = String Function(String, String);
Widget heading(String text, [double size = 29]) => Text(
  text,
  style: TextStyle(
    fontFamily: 'serif',
    fontSize: size,
    height: 1.15,
    fontWeight: FontWeight.w600,
  ),
);
Widget picture(
  Work w, {
  double height = 90,
  double? width = 86,
  BoxFit fit = BoxFit.cover,
}) => ClipRRect(
  borderRadius: BorderRadius.circular(14),
  child: Image.asset(
    w.image,
    width: width,
    height: height,
    fit: fit,
    cacheWidth: width == null ? 900 : 250,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => SizedBox(
      height: height,
      width: width,
      child: const Icon(Icons.image_not_supported_outlined),
    ),
  ),
);

class SmartMuseumApp extends StatefulWidget {
  const SmartMuseumApp({super.key});
  @override
  State<SmartMuseumApp> createState() => _App();
}

class _App extends State<SmartMuseumApp> {
  late SharedPreferences prefs;
  late Collection library;
  String lang = 'tr';
  bool dark = false;
  bool ready = false, failed = false, first = true;
  String t(String a, String b) => lang == 'tr' ? a : b;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      prefs = await SharedPreferences.getInstance();
      lang = prefs.getString('lang') ?? 'tr';
      dark = prefs.getBool('darkTheme') ?? false;
      first = !prefs.containsKey('lang');
      library = await Collection.load();
      ready = true;
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() {});
  }

  void language(String code) {
    prefs.setString('lang', code);
    setState(() {
      lang = code;
      first = false;
    });
  }

  void setDark(bool value) {
    prefs.setBool('darkTheme', value);
    setState(() => dark = value);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SmartMuseum',
    debugShowCheckedModeBanner: false,
    locale: Locale(lang),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('tr'), Locale('en')],
    theme: museumTheme(false),
    darkTheme: museumTheme(true),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Builder(
      builder: (ctx) => Scaffold(
        body: SafeArea(
          child: Center(
            child: failed
                ? const Text('Koleksiyon okunamadı / Collection unavailable')
                : !ready
                ? const CircularProgressIndicator()
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: ListView(
                      scrollCacheExtent: const ScrollCacheExtent.pixels(1200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      children: [
                        Row(
                          children: [
                            const Expanded(child: _MuseumBrand()),
                            if (!first) _languageMenu(this),
                            IconButton(
                              tooltip: t('Temayı değiştir', 'Switch theme'),
                              onPressed: () => setDark(!dark),
                              icon: Icon(
                                dark
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                              ),
                            ),
                          ],
                        ),
                        gap,
                        const _Exhibit(
                          'assets/met-437853.jpg',
                          landscape: true,
                        ),
                        const SizedBox(height: 24),
                        if (first) ...[
                          heading('Dil seçin', 27),
                          const Text('Choose your language'),
                          gap,
                          for (final code in ['tr', 'en'])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FilledButton(
                                onPressed: () => language(code),
                                child: Text(
                                  code == 'tr' ? 'Türkçe' : 'English',
                                ),
                              ),
                            ),
                        ] else ...[
                          heading(
                            t(
                              'Nasıl keşfetmek istersin?',
                              'How would you like to explore?',
                            ),
                            28,
                          ),
                          gap,
                          for (final b in [false, true]) mode(ctx, b),
                          Row(
                            children: [
                              Icon(Icons.qr_code_2, color: museumAccent(ctx)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  t(
                                    'Her iki rehberde QR ile açabilir, dinleyebilir ve soru sorabilirsin.',
                                    'Both guides include QR access, narration and questions.',
                                  ),
                                  style: const TextStyle(height: 1.45),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
  Widget mode(BuildContext ctx, bool b) {
    final accent = museumAccent(ctx);
    final fg = Theme.of(ctx).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: museumPanel(ctx),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withValues(alpha: .4)),
        ),

        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            ctx,
            MaterialPageRoute(builder: (_) => _VisitScreen(b, this)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      b ? Icons.sensors : Icons.touch_app_outlined,
                      color: accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        b ? 'DESIGN B' : 'DESIGN A',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, color: accent),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  b
                      ? t('Yakındaki eserler', 'Nearby artworks')
                      : t('Kendim seçeyim', 'Choose an artwork'),
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w600,
                    color: fg,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  b
                      ? t(
                          'Bluetooth ile yakınındaki eserleri keşfet.',
                          'Discover nearby art with Bluetooth.',
                        )
                      : t(
                          'Eser adını söyle, sanatçı ara veya koleksiyona göz at.',
                          'Say the title, search by artist or browse the collection.',
                        ),
                  style: TextStyle(color: fg, height: 1.4, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
