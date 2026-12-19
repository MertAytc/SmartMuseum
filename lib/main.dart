import 'package:flutter/material.dart';

import 'models/artwork.dart';
import 'screens/artwork_detail_level_screen.dart';
import 'screens/artwork_info_screen.dart';
import 'screens/artwork_qa_screen.dart';
import 'screens/artwork_verification_screen.dart';
import 'screens/museum_home_screen.dart';
import 'theme/app_colors.dart';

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
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.teal,
          primary: AppColors.teal,
          secondary: const Color(0xFFC59155),
          surface: const Color(0xFFF8F7F3),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F7F3),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
          titleLarge: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: AppColors.ink, height: 1.45),
          bodyMedium: TextStyle(color: Color(0xFF586A78), height: 1.4),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F7F3),
          foregroundColor: AppColors.ink,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE7E9E5)),
          ),
        ),
      ),
      home: const MuseumHomeScreen(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/verification':
            final artwork = settings.arguments as Artwork;
            return MaterialPageRoute(
              builder: (_) => ArtworkVerificationScreen(artwork: artwork),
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
