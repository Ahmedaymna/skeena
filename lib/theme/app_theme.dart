import 'package:flutter/material.dart';

/// هوية بصرية فخمة: كحلي غامق + زمردي + ذهبي، مع دعم وضع نهاري كريمي.
class AppColors {
  static const navyDark = Color(0xFF0A1220);
  static const navyMid = Color(0xFF10203A);
  static const emerald = Color(0xFF13543F);
  static const emeraldLight = Color(0xFF1E8A66);
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFE9CD6B);
  static const cream = Color(0xFFFBF6EA);
  static const creamCard = Color(0xFFF3ECDA);
  static const textLight = Color(0xFFEFE9D8);
  static const textDarkOnCream = Color(0xFF20291F);
}

class AppTheme {
  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.navyDark,
      primaryColor: AppColors.gold,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        secondary: AppColors.emeraldLight,
        surface: AppColors.navyMid,
      ),
      fontFamily: 'Cairo',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.textLight),
        bodyLarge: TextStyle(color: AppColors.textLight),
        titleLarge: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.goldLight,
        centerTitle: true,
      ),
      useMaterial3: true,
    );
  }

  static ThemeData light() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.cream,
      primaryColor: AppColors.emerald,
      colorScheme: const ColorScheme.light(
        primary: AppColors.emerald,
        secondary: AppColors.gold,
        surface: AppColors.creamCard,
      ),
      fontFamily: 'Cairo',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.textDarkOnCream),
        bodyLarge: TextStyle(color: AppColors.textDarkOnCream),
        titleLarge: TextStyle(color: AppColors.emerald, fontWeight: FontWeight.bold),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.emerald,
        centerTitle: true,
      ),
      useMaterial3: true,
    );
  }

  static LinearGradient backgroundGradient(bool isDark) {
    return isDark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.navyDark, AppColors.navyMid, Color(0xFF0D3327)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.cream, Color(0xFFF6EFDD), Color(0xFFEFE6C8)],
          );
  }
}
