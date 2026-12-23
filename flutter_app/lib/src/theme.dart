import 'package:flutter/material.dart';

const toneThreeBackground = Color(0xFF0D0F12);
const toneThreeSurface = Color(0xFF15181D);
const toneThreeSurfaceHigh = Color(0xFF1C2026);
const toneThreeBorder = Color(0xFF2B3038);
const toneThreeLime = Color(0xFFB8FF68);
const toneThreeText = Color(0xFFF4F5F7);
const toneThreeMuted = Color(0xFF9299A5);

ThemeData buildToneThreeTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: toneThreeLime,
    brightness: Brightness.dark,
    surface: toneThreeSurface,
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: toneThreeBackground,
    useMaterial3: true,
    fontFamily: 'sans-serif',
    appBarTheme: const AppBarTheme(
      backgroundColor: toneThreeBackground,
      foregroundColor: toneThreeText,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: toneThreeSurfaceHigh,
      hintStyle: const TextStyle(color: toneThreeMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: toneThreeBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: toneThreeBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: toneThreeLime),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: toneThreeLime,
        foregroundColor: toneThreeBackground,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    cardTheme: CardThemeData(
      color: toneThreeSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: toneThreeBorder),
      ),
    ),
  );
}
