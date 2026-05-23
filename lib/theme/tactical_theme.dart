import 'package:flutter/material.dart';

/// Tactical Rescue Theme - Dark, high-contrast, military-grade UI
class TacticalTheme {
  TacticalTheme._();

  // -- Color Palette ----------------------------------------------------------
  static const Color background = Color(0xFF0A0E14);
  static const Color surface = Color(0xFF131820);
  static const Color surfaceLight = Color(0xFF1C2533);
  static const Color border = Color(0xFF2A3442);

  static const Color primary = Color(0xFF00E5FF); // Cyan - data/network
  static const Color primaryDim = Color(0xFF0088A0);
  static const Color accent = Color(0xFFFF6B35); // Orange - alerts/warnings
  static const Color danger = Color(0xFFFF1744); // Red - SOS/Emergency
  static const Color dangerDim = Color(0xFFB71C1C);
  static const Color success = Color(0xFF00E676); // Green - connected/OK
  static const Color warning = Color(0xFFFFD600); // Yellow - caution

  static const Color textPrimary = Color(0xFFE8EAED);
  static const Color textSecondary = Color(0xFF9AA0A6);
  static const Color textDim = Color(0xFF5F6368);

  // -- Text Styles -----------------------------------------------------------
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: 1.2,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 1.0,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 0.8,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: textSecondary,
    letterSpacing: 1.5,
  );

  static const TextStyle monoStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: primary,
    fontFamily: 'monospace',
    letterSpacing: 0.5,
  );

  // -- Theme Data ------------------------------------------------------------
  static ThemeData get themeData {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
        error: danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: 1.0,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border, width: 1),
        ),
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: background,
      ),
    );
  }
}
