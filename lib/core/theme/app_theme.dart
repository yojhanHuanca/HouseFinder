import 'package:flutter/material.dart';

abstract final class AppColors {
  static const forest = Color(0xFF145C43);
  static const leaf = Color(0xFF24845B);
  static const sage = Color(0xFFE7F3EC);
  static const mist = Color(0xFFF5F7F5);
  static const ink = Color(0xFF17231D);
  static const muted = Color(0xFF78847C);
  static const border = Color(0xFFE5EAE6);
  static const amber = Color(0xFFF6E8C9);
  static const danger = Color(0xFFB84D45);
}

ThemeData buildAppTheme() {
  final base = ThemeData(colorSchemeSeed: AppColors.forest, useMaterial3: true);
  final textTheme = base.textTheme.apply(
    fontFamily: 'Roboto',
    bodyColor: AppColors.ink,
    displayColor: AppColors.ink,
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.mist,
    textTheme: textTheme,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.forest,
      secondary: AppColors.leaf,
      surface: Colors.white,
      error: AppColors.danger,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.mist,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
      iconTheme: const IconThemeData(color: AppColors.ink),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.forest, width: 1.5),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.sage,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      height: 68,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
