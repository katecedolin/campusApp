import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Remove if you prefer system fonts

ThemeData buildLightTheme() {
  const seed = Color(0xFFA6192E);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.light,
  );

  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: Colors.white,
    useMaterial3: true,
    textTheme: GoogleFonts.interTextTheme().copyWith(
      displayMedium: GoogleFonts.inter(
          fontSize: 28, fontWeight: FontWeight.w700, height: 1.25),
      headlineSmall: GoogleFonts.inter(
          fontSize: 22, fontWeight: FontWeight.w700),
      titleMedium: GoogleFonts.inter(
          fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: GoogleFonts.inter(fontSize: 16),
      bodyMedium: GoogleFonts.inter(fontSize: 14),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: const CardThemeData(
    elevation: 3,
    margin: EdgeInsets.symmetric(vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),

  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
    ),
  );
}
