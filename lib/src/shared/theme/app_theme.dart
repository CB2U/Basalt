import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final ThemeData oledDarkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF111111), // True Black
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFFFFFFF), // White Text
      secondary: Color(0xFFB3B3B3), // Dimmed Text
      surface: Color(0xFF222222), // Dark Grey Surface
      background: Color(0xFF111111), // True Black Background
      tertiary: Color(0xFF7D53DE), // Purple Accent
    ),
    textTheme: TextTheme(
      bodyMedium: GoogleFonts.roboto(
        color: const Color(0xFFFFFFFF),
        fontSize: 14,
      ),
      bodySmall: GoogleFonts.roboto(
        color: const Color(0xFFB3B3B3),
        fontSize: 12,
      ),
      titleMedium: GoogleFonts.roboto(
        color: const Color(0xFFFFFFFF),
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF222222),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      dense: true,
      textColor: Color(0xFFFFFFFF),
      iconColor: Color(0xFFB3B3B3),
    ),
  );
}
