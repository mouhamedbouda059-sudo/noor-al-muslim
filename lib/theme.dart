import 'package:flutter/material.dart';

const darkGreen = Color(0xFF0B4D3B);
const gold = Color(0xFFC9A227);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: darkGreen,
    brightness: brightness,
  ).copyWith(
    primary: dark ? const Color(0xFF7FD1B3) : darkGreen,
    onPrimary: dark ? const Color(0xFF00382A) : Colors.white,
    secondary: gold,
    surface: dark ? const Color(0xFF0F1714) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: darkGreen,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: gold.withValues(alpha: 0.45)),
      ),
    ),
  );
}
