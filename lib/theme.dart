import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF5B5BD6);
  static const Color green = Color(0xFF22A06B);
  static const Color red = Color(0xFFE5484D);

  /// Habit colors are stored in SQLite as an index into this list.
  static const List<Color> habitColors = [
    Color(0xFF5B5BD6),
    Color(0xFF22A06B),
    Color(0xFFF5A524),
    Color(0xFFE5484D),
    Color(0xFF0EA5E9),
  ];

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color card(BuildContext c) => isDark(c) ? const Color(0xFF1F2030) : Colors.white;
  static Color border(BuildContext c) => isDark(c) ? const Color(0xFF2E3044) : const Color(0xFFE6E8F0);
  static Color subText(BuildContext c) => isDark(c) ? const Color(0xFF9AA0B4) : const Color(0xFF6B7080);
  static Color mutedFill(BuildContext c) => isDark(c) ? const Color(0xFF2A2C40) : const Color(0xFFF0F1F6);
  static Color primarySoft(BuildContext c) => isDark(c) ? const Color(0xFF2B2C4D) : const Color(0xFFEEEEFC);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final cardColor = dark ? const Color(0xFF1F2030) : Colors.white;
    final borderColor = dark ? const Color(0xFF2E3044) : const Color(0xFFE6E8F0);

    OutlineInputBorder outline(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );

    final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: b)
        .copyWith(primary: primary, onPrimary: Colors.white);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? const Color(0xFF14151F) : const Color(0xFFF6F7FB),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: dark ? Colors.white : const Color(0xFF1B1D2A),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: outline(borderColor),
        enabledBorder: outline(borderColor),
        focusedBorder: outline(primary, 1.5),
        errorBorder: outline(red, 1.5),
        focusedErrorBorder: outline(red, 1.5),
        errorStyle: const TextStyle(color: red, fontWeight: FontWeight.w500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
