import 'package:flutter/material.dart';

class AppColors {
  static const Color teal = Color(0xFF00897B);
  static const Color blue = Color(0xFF0277BD);
  static const Color income = Color(0xFF2E9E6B);
  static const Color expense = Color(0xFFE5534B);
  static const Color background = Color(0xFFF3F8F8);
  static const Color ink = Color(0xFF12302E);

  static const LinearGradient gradient = LinearGradient(
    colors: [blue, teal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Pilihan warna untuk kategori.
  static const List<int> palette = [
    0xFF00897B,
    0xFF0288D1,
    0xFF5E35B1,
    0xFFD81B60,
    0xFFEF6C00,
    0xFFF9A825,
    0xFFE53935,
    0xFF2E9E6B,
    0xFFAB47BC,
    0xFF607D8B,
  ];
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.teal,
    brightness: Brightness.light,
  );

  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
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
      fillColor: Colors.white,
      border: border(Colors.grey.shade300),
      enabledBorder: border(Colors.grey.shade300),
      focusedBorder: border(AppColors.teal, 2),
      errorBorder: border(AppColors.expense),
      focusedErrorBorder: border(AppColors.expense, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.teal.withValues(alpha: 0.15),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.teal,
      foregroundColor: Colors.white,
    ),
  );
}
