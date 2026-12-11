import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF76B59C);
  static const Color teal = primary;
  static const Color accent = Color(0xFFFF9B71);
  static const Color income = Color(0xFF2E7D5E);
  static const Color incomeBg = Color(0xFFE4F5EE);
  static const Color expense = Color(0xFFD96B43);
  static const Color expenseBg = Color(0xFFFFF0E8);
  static const Color background = Color(0xFFFAFAF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEAE8E1);
  static const Color ink = Color(0xFF1F2D27);

  static const LinearGradient gradient = LinearGradient(
    colors: [Color(0xFF88C4AC), primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Warna grafik donat (senada & pastel).
  static const List<Color> chartPalette = [
    Color(0xFF76B59C), // Mint
    Color(0xFFFFD166), // Butter Yellow
    Color(0xFFFF9B71), // Peach
    Color(0xFF98C1D9), // Baby Blue
  ];

  /// Pilihan warna untuk kategori.
  static const List<int> palette = [
    0xFF76B59C,
    0xFFFFD166,
    0xFFFF9B71,
    0xFF98C1D9,
    0xFFB8A9C9,
    0xFFF4A261,
    0xFF2E7D5E,
    0xFFD96B43,
    0xFF81B29A,
    0xFFE9C46A,
  ];
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  );

  OutlineInputBorder border(Color c, [double w = 1.5]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: AppColors.ink),
      titleTextStyle: TextStyle(
        color: AppColors.ink,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 2),
      errorBorder: border(AppColors.expense),
      focusedErrorBorder: border(AppColors.expense, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      indicatorColor: AppColors.primary.withValues(alpha: 0.2),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
    ),
  );
}
