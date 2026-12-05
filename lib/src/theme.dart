import 'package:flutter/material.dart';

/// Subwise identity: midnight blue, soft lavender, white.
class SubwiseTheme {
  static const Color midnight = Color(0xFF161B3C);
  static const Color midnightSoft = Color(0xFF232A55);
  static const Color lavender = Color(0xFFBDB0EE);
  static const Color lavenderDeep = Color(0xFF8A7BD8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF4F3F8);
  static const Color ink = Color(0xFF161B3C);
  static const Color inkSoft = Color(0xFF5A5F7E);
  static const Color good = Color(0xFF2E9E63);
  static const Color warn = Color(0xFFC77700);
  static const Color bad = Color(0xFFD23B3B);

  static bool _hasArabic(String s) =>
      s.runes.any((r) => (r >= 0x0600 && r <= 0x06FF) || (r >= 0xFB50 && r <= 0xFEFF));

  static TextStyle text(BuildContext context, String sample,
      {double size = 15, FontWeight weight = FontWeight.w400, Color? color, double? height}) {
    final family = _hasArabic(sample) ? 'PlexArabic' : 'Inter';
    return TextStyle(
        fontFamily: family, fontSize: size, fontWeight: weight, color: color, height: height);
  }

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: offWhite,
      colorScheme: ColorScheme.fromSeed(
        seedColor: midnight,
        primary: midnight,
        secondary: lavenderDeep,
        surface: white,
        onSurface: ink,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: offWhite,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.w700, color: ink),
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: midnight, foregroundColor: white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: midnight,
        unselectedItemColor: inkSoft,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
