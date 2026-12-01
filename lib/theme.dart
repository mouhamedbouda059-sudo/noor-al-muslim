import 'package:flutter/material.dart';

const darkGreen = Color(0xFF0B4D3B);
const deepGreen = Color(0xFF07352A);
const gold = Color(0xFFC9A227);
const lightGold = Color(0xFFE3C25A);
const mint = Color(0xFFCDE3DA);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final background = dark ? const Color(0xFF0F1714) : const Color(0xFFF3F7F5);
  final card = dark ? const Color(0xFF18231F) : Colors.white;
  final border = dark ? const Color(0xFF2C3D36) : const Color(0xFFD5E2DC);
  final scheme = ColorScheme.fromSeed(
    seedColor: darkGreen,
    brightness: brightness,
  ).copyWith(
    primary: dark ? const Color(0xFF7FD1B3) : darkGreen,
    onPrimary: dark ? const Color(0xFF00382A) : Colors.white,
    secondary: gold,
    secondaryContainer:
        dark ? const Color(0xFF3A3113) : const Color(0xFFFBF3D8),
    onSecondaryContainer:
        dark ? const Color(0xFFEBD27A) : const Color(0xFF6A520A),
    surface: card,
    onSurface: dark ? const Color(0xFFE8F1ED) : const Color(0xFF12251E),
    onSurfaceVariant: dark ? const Color(0xFF9DB1A8) : const Color(0xFF4F655C),
    outlineVariant: border,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Tajawal',
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
    ),
  );
}
