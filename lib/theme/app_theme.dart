import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// SmartMuseum tasarım sistemi: renk, yazı, boşluk, bileşen stilleri.
///
/// Premium müze galerisi hissi: editoryal, sade, odaklı.
class AppTheme {
  AppTheme._();

  // -----------------------------------------------------------------------
  // Boşluk ölçeği — 8 point grid system
  // -----------------------------------------------------------------------
  static const double spaceXs = 8;
  static const double spaceSm = 12;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;
  static const double spaceXxl = 48;

  static const double screenPadding = 24;

  // -----------------------------------------------------------------------
  // Kenar yuvarlatma — 12–18 px
  // -----------------------------------------------------------------------
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 20;

  // -----------------------------------------------------------------------
  // Dokunma alanı — minimum 48×48 dp
  // -----------------------------------------------------------------------
  static const double touchTarget = 48;
  static const double buttonHeight = 54;

  // -----------------------------------------------------------------------
  // Tipografi hiyerarşisi
  // -----------------------------------------------------------------------
  static const TextStyle styleDisplay = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    color: AppColors.inkNavy,
    letterSpacing: -0.8,
    height: 1.1,
  );

  static const TextStyle styleScreenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.inkNavy,
    letterSpacing: -0.4,
    height: 1.25,
  );

  static const TextStyle styleSectionTitle = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w700,
    color: AppColors.inkNavy,
    letterSpacing: -0.2,
    height: 1.3,
  );

  static const TextStyle styleBody = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    color: AppColors.inkNavy,
    height: 1.6,
  );

  static const TextStyle styleSupporting = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.mutedText,
    height: 1.55,
  );

  static const TextStyle styleButton = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.1,
  );

  static const TextStyle styleCaption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.mutedText,
    letterSpacing: 0.2,
    height: 1.4,
  );

  static const TextStyle styleArtworkTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.inkNavy,
    height: 1.2,
  );

  static const TextStyle styleArtworkArtist = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.mutedText,
    height: 1.4,
  );

  // -----------------------------------------------------------------------
  // Tema verisi — Material 3
  // -----------------------------------------------------------------------
  static ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.warmBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryTeal,
        primary: AppColors.primaryTeal,
        secondary: AppColors.goldAccent,
        surface: AppColors.surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.inkNavy,
        error: AppColors.error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.warmBackground,
        foregroundColor: AppColors.inkNavy,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: styleScreenTitle,
        iconTheme: IconThemeData(color: AppColors.inkNavy),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: const BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.primaryTeal, width: 2),
        ),
        hintStyle: const TextStyle(
          color: AppColors.mutedText,
          fontSize: 15,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primaryTeal,
        unselectedItemColor: AppColors.mutedText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        displayLarge: styleDisplay,
        headlineLarge: styleScreenTitle,
        headlineMedium: styleSectionTitle,
        titleLarge: styleSectionTitle,
        titleMedium: styleBody,
        bodyLarge: styleBody,
        bodyMedium: styleSupporting,
        labelLarge: styleCaption,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 17),
          textStyle: styleButton,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          elevation: 0,
          minimumSize: const Size(double.infinity, buttonHeight),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 17),
          textStyle: styleButton,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          minimumSize: const Size(double.infinity, buttonHeight),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.inkNavy,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(vertical: 17),
          textStyle: styleButton,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          minimumSize: const Size(double.infinity, buttonHeight),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryTeal,
          textStyle: styleButton,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
    );
  }
}
