import 'package:flutter/material.dart';

class AppTypography {
  static const TextStyle screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: Color(0xFFFFFFFF),
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: Color(0xFFFFFFFF),
  );

  static const TextStyle overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.0,
    color: Color(0xFFA1A1AA),
  );

  static const TextStyle metricLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    fontFeatures: [FontFeature.tabularFigures()],
    color: Color(0xFFFFFFFF),
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: Color(0xFFE4E4E7),
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Color(0xFFA1A1AA),
  );
}

class AppTheme {
  static const Color primaryColor = Color(0xFFFFFFFF); // Nike Pure White
  static const Color secondaryColor = Color(0xFFA78BFA); // Soft Lavender
  static const Color accentOrange = Color(0xFFFF5A36); // Strava Coral-Orange
  static const Color iceBlue = Color(0xFF7DD3FC);
  static const Color darkBackground = Color(0xFF0B0C0E);
  static const Color darkSurface = Color(0xFF16181D);
  static const Color darkCard = Color(0xFF16181D);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: darkSurface,
        error: accentOrange,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF262932), width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF20232B),
        selectedColor: primaryColor,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFFFFFFF)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF20232B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.screenTitle,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0E1014),
        selectedItemColor: accentOrange,
        unselectedItemColor: Color(0xFF71717A),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
