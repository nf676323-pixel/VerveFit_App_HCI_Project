import 'package:flutter/material.dart';

/// VerveFit Editorial Design System (Material 3)
/// Verified WCAG 2.1 AA/AAA Contrast & HCI Accessibility Modes
class VerveTheme {
  static const Color bg = Color(0xFFFAF8F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1EEE8);
  static const Color surfaceWarm = Color(0xFFEBE5DA);
  static const Color ink = Color(0xFF141816);
  static const Color inkSecondary = Color(0xFF47504C);
  static const Color inkMuted = Color(0xFF636D68);
  static const Color border = Color(0xFFE0DAD0);

  // Signature Luxury Emerald + Champagne + Terracotta
  static const Color primary = Color(0xFF143628);
  static const Color primaryHover = Color(0xFF0D261C);
  static const Color primarySoft = Color(0xFFE6F0EB);
  static const Color champagne = Color(0xFFC29F5E);
  static const Color champagneSoft = Color(0xFFF7F0E2);
  static const Color terracotta = Color(0xFFB85630);
  static const Color terracottaSoft = Color(0xFFFBF0EB);

  // Semantic Feedback Colors
  static const Color success = Color(0xFF1C6B44);
  static const Color successBg = Color(0xFFE6F4EC);
  static const Color warning = Color(0xFF9A5B00);
  static const Color warningBg = Color(0xFFFEF4E2);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerBg = Color(0xFFFEECEB);
  static const Color info = Color(0xFF175CD3);
  static const Color infoBg = Color(0xFFEBF3FE);

  static ThemeData buildTheme({bool highContrast = false, bool largeText = false}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: highContrast ? const Color(0xFF082619) : primary,
      brightness: Brightness.light,
      primary: highContrast ? const Color(0xFF082619) : primary,
      onPrimary: Colors.white,
      secondary: terracotta,
      onSecondary: Colors.white,
      surface: highContrast ? Colors.white : surface,
      onSurface: highContrast ? Colors.black : ink,
      error: danger,
    );

    final baseBorder = highContrast ? Colors.black : border;
    final scaffold = highContrast ? Colors.white : bg;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffold,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: highContrast ? Colors.white : bg,
        foregroundColor: highContrast ? Colors.black : ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: largeText ? 21 : 19,
          fontWeight: FontWeight.w700,
          color: highContrast ? Colors.black : ink,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: baseBorder, width: highContrast ? 1.5 : 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 50), // >=48dp Fitts's Law target
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: highContrast ? Colors.black : ink,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: baseBorder, width: highContrast ? 1.6 : 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: baseBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: baseBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 0,
        height: 70,
        indicatorColor: primarySoft,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? colorScheme.primary : inkMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
        actionTextColor: const Color(0xFF9DE0BE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
