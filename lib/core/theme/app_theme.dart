import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.manropeTextTheme(
        base.textTheme,
      ).apply(bodyColor: AppColors.textDark, displayColor: AppColors.textDark),
      cardTheme: const CardThemeData(
        color: AppColors.cream,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.softWhite,
          disabledBackgroundColor: AppColors.cocoa.withValues(alpha: 0.18),
          disabledForegroundColor: AppColors.cocoa.withValues(alpha: 0.42),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cocoa,
          side: BorderSide(color: AppColors.cocoa.withValues(alpha: 0.24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(color: AppColors.mutedText),
        hintStyle: TextStyle(color: AppColors.mutedText.withValues(alpha: 0.7)),
        prefixIconColor: AppColors.olive,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.cream.withValues(alpha: 0.94),
        indicatorColor: AppColors.sage,
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.cream.withValues(alpha: 0.72),
        indicatorColor: AppColors.sage,
        selectedIconTheme: const IconThemeData(color: AppColors.olive),
        selectedLabelTextStyle: GoogleFonts.manrope(
          color: AppColors.textDark,
          fontWeight: FontWeight.w800,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: base.colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary.withValues(alpha: 0.92),
        contentTextStyle: GoogleFonts.manrope(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surfaceDark,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: AppColors.softWhite,
        displayColor: AppColors.softWhite,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark.withValues(alpha: 0.72),
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.sage,
          foregroundColor: AppColors.midnight,
          disabledBackgroundColor: AppColors.softWhite.withValues(alpha: 0.14),
          disabledForegroundColor: AppColors.softWhite.withValues(alpha: 0.38),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.softWhite,
          side: BorderSide(color: AppColors.sage.withValues(alpha: 0.34)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: TextStyle(
          color: AppColors.softWhite.withValues(alpha: 0.76),
        ),
        hintStyle: TextStyle(
          color: AppColors.softWhite.withValues(alpha: 0.54),
        ),
        prefixIconColor: AppColors.sage,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.midnight.withValues(alpha: 0.94),
        indicatorColor: AppColors.olive,
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.midnight.withValues(alpha: 0.72),
        indicatorColor: AppColors.olive,
        selectedIconTheme: const IconThemeData(color: AppColors.sage),
        selectedLabelTextStyle: GoogleFonts.manrope(
          color: AppColors.softWhite,
          fontWeight: FontWeight.w800,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.softWhite,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.softWhite,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.secondary.withValues(alpha: 0.92),
        contentTextStyle: GoogleFonts.manrope(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
