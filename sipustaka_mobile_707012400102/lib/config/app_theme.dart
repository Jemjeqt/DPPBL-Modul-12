import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFF5F5F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF101418);
  static const Color textGrey = Color(0xFF5E666E);
  static const Color line = Color(0xFFD5D7D8);
  static const Color primary = Color(0xFF1F3A5F);
  static const Color danger = Color(0xFFB42318);

  /// Warna kain sampul untuk buku tanpa gambar.
  static const List<Color> coverColors = [
    Color(0xFF1F3A5F),
    Color(0xFF2F4F3E),
    Color(0xFF5B2A3C),
    Color(0xFF3A3A3A),
    Color(0xFF7A5F1E),
    Color(0xFF2B5D6B),
  ];
}

class AppFonts {
  static const String serif = 'serif';
  static const String mono = 'monospace';
}

class AppTheme {
  static ThemeData get light {
    UnderlineInputBorder underline(Color color, [double width = 1]) {
      return UnderlineInputBorder(
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final square = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.line,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.serif,
          color: AppColors.textDark,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        labelStyle: const TextStyle(color: AppColors.textGrey),
        border: underline(AppColors.textDark),
        enabledBorder: underline(AppColors.textDark),
        focusedBorder: underline(AppColors.primary, 2),
        errorBorder: underline(AppColors.danger),
        focusedErrorBorder: underline(AppColors.danger, 2),
        errorStyle: const TextStyle(color: AppColors.danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: square,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textDark,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.textDark),
          shape: square,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        titleTextStyle: const TextStyle(
          fontFamily: AppFonts.serif,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
