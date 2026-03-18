import 'package:flutter/material.dart';

ThemeData buildDriftLabTheme() {
  const background = Color(0xFF07111F);
  const card = Color(0xFF0F1D31);
  const primary = Color(0xFFFF7A45);
  const secondary = Color(0xFF4DD7C1);
  const ink = Color(0xFFF4F5F7);

  final base = ThemeData.dark(useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: card,
      onPrimary: Color(0xFF0A1018),
      onSecondary: Color(0xFF081119),
      onSurface: ink,
    ),
    textTheme: base.textTheme.copyWith(
      headlineLarge: const TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        height: 1.0,
      ),
      headlineMedium: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      titleLarge: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: const TextStyle(
        fontSize: 16,
        height: 1.45,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        color: Color(0xFFB5C0CF),
      ),
    ),
    cardTheme: CardThemeData(
      color: card.withValues(alpha: 0.94),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(color: Color(0xFF7E8A9A)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white.withValues(alpha: 0.08),
      selectedColor: secondary.withValues(alpha: 0.18),
      side: BorderSide(
        color: Colors.white.withValues(alpha: 0.08),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );
}
