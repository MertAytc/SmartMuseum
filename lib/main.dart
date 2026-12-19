import 'package:flutter/material.dart';

import 'models/artwork.dart';
import 'screens/artwork_detail_level_screen.dart';
import 'screens/artwork_info_screen.dart';
import 'screens/artwork_qa_screen.dart';
import 'screens/artwork_verification_screen.dart';
import 'screens/museum_home_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartMuseumApp());
}

class SmartMuseumApp extends StatelessWidget {
  const SmartMuseumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartMuseum',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme(),
      home: const MuseumHomeScreen(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/verification':
            final artwork = settings.arguments as Artwork;
            return MaterialPageRoute(
              builder: (_) => ArtworkVerificationScreen(artwork: artwork),
            );
          case '/qr':
            return MaterialPageRoute(
              builder: (_) => const QrScannerScreen(),
            );
          case '/detail-level':
            final artwork = settings.arguments as Artwork;
            return MaterialPageRoute(
              builder: (_) => ArtworkDetailLevelScreen(artwork: artwork),
            );
          case '/info':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => ArtworkInfoScreen(
                artwork: args['artwork'] as Artwork,
                level: args['level'] as String? ?? 'Kısa',
              ),
            );
          case '/qa':
            final artwork = settings.arguments as Artwork;
            return MaterialPageRoute(
              builder: (_) => ArtworkQAScreen(artwork: artwork),
            );
          default:
            return null;
        }
      },
    );
  }
}
