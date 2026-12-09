import 'package:flutter/material.dart';

abstract final class AppColors {
  // Cartografía urbana: profundidad azul petróleo, superficies minerales,
  // coral para acciones y lima reservado para señales de ubicación.
  static const forest = Color(0xFF193841);
  static const leaf = Color(0xFF367C73);
  static const coral = Color(0xFFB7523E);
  static const locator = Color(0xFFD9E36B);
  static const sage = Color(0xFFDDE9E7);
  static const mist = Color(0xFFF0F2EF);
  static const ink = Color(0xFF192C32);
  static const muted = Color(0xFF62747A);
  static const border = Color(0xFFD7E0E0);
  static const amber = Color(0xFFFFE6B5);
  static const danger = Color(0xFFB2473E);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    colorSchemeSeed: AppColors.forest,
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
  );
  final textTheme = base.textTheme
      .apply(
        fontFamily: 'Roboto',
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      )
      .copyWith(
        displayLarge: base.textTheme.displayLarge?.copyWith(
          fontFamily: 'serif',
          fontWeight: FontWeight.w600,
          letterSpacing: -1.1,
          color: AppColors.ink,
        ),
        displayMedium: base.textTheme.displayMedium?.copyWith(
          fontFamily: 'serif',
          fontWeight: FontWeight.w600,
          letterSpacing: -.7,
          color: AppColors.ink,
        ),
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontFamily: 'serif',
          fontWeight: FontWeight.w600,
          letterSpacing: -.45,
          color: AppColors.ink,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontFamily: 'serif',
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.42),
      );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.mist,
    textTheme: textTheme,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.forest,
      secondary: AppColors.leaf,
      tertiary: AppColors.coral,
      surface: const Color(0xFFFCFCF9),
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
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.coral,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.forest,
        minimumSize: const Size(48, 46),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.forest),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFFFCFCF9),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFCFCF9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.coral, width: 1.6),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Color(0xFFFCFCF9),
      indicatorColor: AppColors.locator,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      height: 68,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.coral,
      foregroundColor: Colors.white,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
