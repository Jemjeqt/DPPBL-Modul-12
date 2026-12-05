import 'package:flutter/material.dart';

// Palet Peukan Rumoh: Rimba (hutan), Hijau, Kunyit, Kertas.
class AppColors {
  static const Color rimba = Color(0xFF0F2B26);
  static const Color hijau = Color(0xFF0E7C6B);
  static const Color hijauMuda = Color(0xFFE4F1EC);
  static const Color kunyit = Color(0xFFC98A12);
  static const Color kertas = Color(0xFFFBFCFA);
  static const Color latar = Color(0xFFF2F5F2);
  static const Color tinta = Color(0xFF12201C);
  static const Color abu = Color(0xFF5C6C66);
  static const Color garis = Color(0xFFDDE5E0);
  static const Color merah = Color(0xFFA8231B);
}

class AppTheme {
  static ThemeData get light {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final bentukLuwes = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(28),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.hijau,
        primary: AppColors.hijau,
        surface: AppColors.kertas,
        error: AppColors.merah,
      ),
      scaffoldBackgroundColor: AppColors.latar,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.latar,
        foregroundColor: AppColors.tinta,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.tinta,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.kertas,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        labelStyle: const TextStyle(color: AppColors.abu),
        border: border(AppColors.garis),
        enabledBorder: border(AppColors.garis),
        focusedBorder: border(AppColors.hijau, 2),
        errorBorder: border(AppColors.merah),
        focusedErrorBorder: border(AppColors.merah, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.hijau,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: bentukLuwes,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.hijau,
          minimumSize: const Size.fromHeight(54),
          side: const BorderSide(color: AppColors.hijau, width: 1.5),
          shape: bentukLuwes,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.hijau,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.kertas,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.tinta,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.kertas,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }
}
