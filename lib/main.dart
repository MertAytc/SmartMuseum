import 'dart:async';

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

void main() => runApp(const SmartMuseumApp());
const ink = Color(0xff102b35),
    green = Color(0xff006b62),
    paper = Color(0xfffaf8f2),
    gold = Color(0xfff2c78c);
const demo = kDebugMode || bool.fromEnvironment('DEMO');
const gap = SizedBox(height: 14);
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

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SmartMuseum',
    debugShowCheckedModeBanner: false,
    locale: Locale(lang),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('tr'), Locale('en')],
    theme: ThemeData(
      dividerColor: const Color(0xffd4e0dc),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xffb8ccc5)),
          minimumSize: const Size(48, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        primary: green,
        onSurface: ink,
        surface: paper,
      ),
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 50)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xffd6ded9)),
          borderRadius: BorderRadius.circular(16),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: green, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.account_balance_outlined,
                              color: green,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: heading('SmartMuseum', 22)),
                            if (!first)
                              OutlinedButton.icon(
                                onPressed: () => language(t('en', 'tr')),
                                icon: const Icon(Icons.language, size: 18),
                                label: Text(t('EN', 'TR')),
                              ),
                          ],
                        ),
                        gap,
                        galleryBanner(
                          first
                              ? 'SmartMuseum'
                              : t(
                                  'Nasıl keşfetmek istersin?',
                                  'How would you like to explore?',
                                ),
                          first ? 300 : 212,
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
                          for (final b in [false, true]) mode(ctx, b),
                          Row(
                            children: [
                              const Icon(Icons.qr_code_2, color: green),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  t(
                                    'Her iki rehberde QR ile açabilir, dinleyebilir ve soru sorabilirsin.',
                                    'Both guides include QR access, narration and questions.',
                                  ),
                                  style: const TextStyle(
                                    height: 1.45,
                                    color: Color(0xff40595d),
                                  ),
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
    final accent = b ? gold : green;
    final fg = b ? Colors.white : ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: b ? ink : const Color(0xffe2eee7),
        borderRadius: BorderRadius.circular(20),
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
                    Icon(b ? Icons.sensors : Icons.mic_none, color: accent),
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
                          'Bluetooth ile yakındaki eserleri keşfet. Hangi öneriyi açacağına sen karar ver.',
                          'Explore nearby art with Bluetooth. You choose which suggestion to open.',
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

Widget galleryBanner(String title, double height) => ClipRRect(
  borderRadius: BorderRadius.circular(22),
  child: Stack(
    children: [
      Positioned.fill(
        child: Image.asset(
          'assets/hero.png',
          fit: BoxFit.cover,
          cacheWidth: 1050,
          excludeFromSemantics: true,
        ),
      ),
      Container(
        constraints: BoxConstraints(minHeight: height),
        alignment: Alignment.bottomLeft,
        padding: const EdgeInsets.fromLTRB(20, 48, 32, 20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0x40102b35), Color(0xfa091f27)],
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 31,
            height: 1.12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    ],
  ),
);
