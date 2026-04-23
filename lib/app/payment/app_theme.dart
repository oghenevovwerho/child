import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:child/core/theme/app_theme.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get displayLarge => GoogleFonts.winkySans(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );
  static TextStyle get headlineLarge =>
      GoogleFonts.winkySans(fontSize: 24, fontWeight: FontWeight.w700);
  static TextStyle get headlineMedium =>
      GoogleFonts.winkySans(fontSize: 20, fontWeight: FontWeight.w700);
  static TextStyle get headlineSmall =>
      GoogleFonts.winkySans(fontSize: 17, fontWeight: FontWeight.w600);
  static TextStyle get titleLarge =>
      GoogleFonts.winkySans(fontSize: 15, fontWeight: FontWeight.w600);
  static TextStyle get titleMedium =>
      GoogleFonts.winkySans(fontSize: 14, fontWeight: FontWeight.w600);
  static TextStyle get titleSmall =>
      GoogleFonts.winkySans(fontSize: 13, fontWeight: FontWeight.w600);
  static TextStyle get bodyLarge =>
      GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w400);
  static TextStyle get bodyMedium =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400);
  static TextStyle get bodySmall =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400);
  static TextStyle get labelLarge => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );
  static TextStyle get labelMedium => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );
  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.darkCard,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.white,
    ),
    textTheme: _buildTextTheme(Colors.white),
    cardTheme: CardThemeData(
      color: AppColors.darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.darkBorder, width: 1),
      ),
    ),
    inputDecorationTheme: _inputTheme(isDark: true),
    elevatedButtonTheme: _elevatedButtonTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkBg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.headlineMedium.copyWith(
        color: Colors.white,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBg,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.lightCard,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF1A1A2E),
    ),
    textTheme: _buildTextTheme(const Color(0xFF1A1A2E)),
    cardTheme: CardThemeData(
      color: AppColors.lightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.lightBorder, width: 1),
      ),
    ),
    inputDecorationTheme: _inputTheme(isDark: false),
    elevatedButtonTheme: _elevatedButtonTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.lightBg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.headlineMedium.copyWith(
        color: const Color(0xFF1A1A2E),
      ),
      iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
    ),
  );

  static TextTheme _buildTextTheme(Color color) => TextTheme(
    displayLarge: AppTextStyles.displayLarge.copyWith(color: color),
    headlineLarge: AppTextStyles.headlineLarge.copyWith(color: color),
    headlineMedium: AppTextStyles.headlineMedium.copyWith(color: color),
    headlineSmall: AppTextStyles.headlineSmall.copyWith(color: color),
    titleLarge: AppTextStyles.titleLarge.copyWith(color: color),
    titleMedium: AppTextStyles.titleMedium.copyWith(color: color),
    titleSmall: AppTextStyles.titleSmall.copyWith(color: color),
    bodyLarge: AppTextStyles.bodyLarge.copyWith(color: color),
    bodyMedium: AppTextStyles.bodyMedium.copyWith(color: color),
    bodySmall: AppTextStyles.bodySmall.copyWith(color: color),
    labelLarge: AppTextStyles.labelLarge.copyWith(color: color),
    labelMedium: AppTextStyles.labelMedium.copyWith(color: color),
    labelSmall: AppTextStyles.labelSmall.copyWith(color: color),
  );

  static InputDecorationTheme _inputTheme({required bool isDark}) =>
      InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkSurface : AppColors.lightBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        labelStyle: AppTextStyles.labelMedium.copyWith(
          color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: (isDark ? AppColors.textSecDark : AppColors.textSecLight)
              .withAlpha(153),
        ),
      );

  static ElevatedButtonThemeData _elevatedButtonTheme() =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      );
}
