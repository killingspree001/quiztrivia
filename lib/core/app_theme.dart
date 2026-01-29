import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryGold = Color(0xFFFFD700);
  static const Color secondaryCrimson = Color(0xFF8B0000);
  static const Color backgroundDark = Color(0xFF1A1A1A);
  static const Color surfaceSlate = Color(0xFF2C2C2C);
  static const Color accentCyan = Color(0xFF00FFFF);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: primaryGold,
        secondary: secondaryCrimson,
        surface: surfaceSlate,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.cinzel(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: primaryGold,
          letterSpacing: 2,
        ),
        headlineMedium: GoogleFonts.cinzel(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: primaryGold,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 18,
          color: Colors.white70,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 16,
          color: Colors.white60,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceSlate,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: primaryGold, width: 0.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryCrimson,
          foregroundColor: Colors.white,
          textStyle: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
