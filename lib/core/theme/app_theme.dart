import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletonizer/skeletonizer.dart';

// ──────────────────────────────────────────────────────────────────────────────
// Palette — Deep Indigo / Violet + Amber accent + rich supporting colours
// ──────────────────────────────────────────────────────────────────────────────
class AppColors {
  // Category colors
  static const amber = Color(0xFFF59E0B);
  static const emerald = Color(0xFF10B981);
  static const sky = Color(0xFF0EA5E9);
  static const indigo = Color(0xFF4F46E5);
  static const violet = Color(0xFF7C3AED);
  static const orange = Color(0xFFF97316);

  // Primary — deep indigo/violet
  static const Color primary = Color(0xFF4F46E5); // indigo-600
  static const Color primaryLight = Color(0xFF818CF8); // indigo-400
  static const Color primaryDark = Color(0xFF3730A3); // indigo-800
  static const Color primaryContainer = Color(0xFFE0E7FF); // indigo-100
  static const Color primaryContainerLight = Color(0xFFEDE9FE);
  static const Color onPrimary = Colors.white;

  // Secondary — violet
  static const Color secondary = Color(0xFF7C3AED); // violet-600
  static const Color secondaryLight = Color(0xFFA78BFA); // violet-400
  static const Color secondaryContainer = Color(0xFFEDE9FE); // violet-100

  // Accent — amber/gold
  static const Color amberLight = Color(0xFFFCD34D);
  static const Color amberContainer = Color(0xFFFEF3C7);

  // Semantic
  static const Color success = Color(0xFF10B981); // emerald-500
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color error = Color(0xFFEF4444); // red-500
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF97316); // orange-500
  static const Color warningContainer = Color(0xFFFFEDD5);
  static const Color info = Color(0xFF0EA5E9); // sky-500
  static const Color infoContainer = Color(0xFFE0F2FE);

  // Subject palette
  static const Color mathColor = Color(0xFF4F46E5); // indigo
  static const Color scienceColor = Color(0xFF10B981); // emerald
  static const Color englishColor = Color(0xFFEC4899); // pink
  static const Color historyColor = Color(0xFFF97316); // orange
  static const Color artColor = Color(0xFF8B5CF6); // violet
  static const Color peColor = Color(0xFF0EA5E9); // sky

  // Light surface
  static const Color bgLight = Color(0xFFF5F5FF); // subtle indigo tint
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color card2Light = Color(0xFFF8F8FF);
  static const Color borderLight = Color(0xFFE8E8F4);
  static const Color textPrimLight = Color(0xFF0F0F1A);
  static const Color textSecLight = Color(0xFF6B6B8A);
  static const Color textHintLight = Color(0xFFABABCC);

  // Dark surface
  static const Color bgDark = Color(0xFF0C0C1A);
  static const Color surfaceDark = Color(0xFF12121F);
  static const Color cardDark = Color(0xFF1A1A2E);
  static const cardDark2 = Color(0xFF1A1A38);
  static const Color card2Dark = Color(0xFF1F1F35);
  static const Color borderDark = Color(0xFF2A2A45);
  static const Color textPrimDark = Color(0xFFEEEEFF);
  static const Color textSecDark = Color(0xFF8888AA);
  static const Color textHintDark = Color(0xFF4A4A6A);

  // Aliases — old naming convention used in legacy screens
  static const Color primaryLighter = primaryLight;
  static const Color accent = secondary;
  static const Color rose = Color(0xFFE91E63);
  static const Color blue = Color(0xFF1565C0);
  static const Color textSecondaryLight = textSecLight;
  static const Color textSecondaryDark = textSecDark;

  //UNIQUE TO PAYMENT
  // Text dark
  static const textPrimaryDark = Color(0xFFF1F0FF);
  static const textMutedDark = Color(0xFF6B7280);

  // Text light
  static const Color textPrimaryLight = Color(0xFF1A1040);
  static const Color textMutedLight = Color(0xFF9CA3AF);

  static const Color darkBg = Color(0xFF0C0C1A);
  static const Color darkCard = Color(0xFF1A1A2E);
  static const Color darkSurface = Color(0xFF14142B);
  static const Color darkBorder = Color(0xFF2A2A4A);

  static const Color lightBg = Color(0xFFF5F5FF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE8E4FF);

  static const Color cardChannel = Color(0xFF4F46E5);
  static const Color bankChannel = Color(0xFF059669);
  static const Color ussdChannel = Color(0xFFD97706);
  static const Color momoChannel = Color(0xFF0EA5E9);
  static const Color qrChannel = Color(0xFF7C3AED);
  static const Color transferChannel = Color(0xFFE91E63);
  static const Color applePayChannel = Color(0xFF1C1C1E);
  static const Color eftChannel = Color(0xFF0F766E);
}

// ──────────────────────────────────────────────────────────────────────────────
// Typography helpers
// ──────────────────────────────────────────────────────────────────────────────
class AppTextStyles {
  static TextTheme build({required bool dark}) {
    final prim = dark ? AppColors.textPrimDark : AppColors.textPrimLight;

    return TextTheme(
      displayLarge: GoogleFonts.winkySans(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: prim,
        letterSpacing: -1.0,
      ),
      displayMedium: GoogleFonts.winkySans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: prim,
        letterSpacing: -0.8,
      ),
      displaySmall: GoogleFonts.winkySans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: prim,
        letterSpacing: -0.5,
      ),
      headlineLarge: GoogleFonts.winkySans(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: prim,
        letterSpacing: -0.4,
      ),
      headlineMedium: GoogleFonts.winkySans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: prim,
      ),
      headlineSmall: GoogleFonts.winkySans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: prim,
      ),
      titleLarge: GoogleFonts.winkySans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: prim,
      ),
      titleMedium: GoogleFonts.winkySans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: prim,
      ),
      titleSmall: GoogleFonts.winkySans(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: prim,
      ),
      bodyLarge: GoogleFonts.winkySans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: prim,
        height: 1.55,
      ),
      bodyMedium: GoogleFonts.winkySans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: prim,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.winkySans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: prim,
        height: 1.45,
      ),
      labelLarge: GoogleFonts.winkySans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: prim,
      ),
      labelMedium: GoogleFonts.winkySans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: prim,
        letterSpacing: 0.3,
      ),
      labelSmall: GoogleFonts.winkySans(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: prim,
        letterSpacing: 0.4,
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// AppTheme
// ──────────────────────────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get lightTheme => _build(Brightness.light);

  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final surf = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final tPrim = isDark ? AppColors.textPrimDark : AppColors.textPrimLight;
    final tSec = isDark ? AppColors.textSecDark : AppColors.textSecLight;
    final primColor = isDark ? AppColors.primaryLight : AppColors.primary;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primColor,
      onPrimary: isDark ? Colors.black : Colors.white,
      primaryContainer: isDark
          ? AppColors.primaryDark
          : AppColors.primaryContainer,
      onPrimaryContainer: isDark
          ? AppColors.primaryLight
          : AppColors.primaryDark,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: isDark
          ? const Color(0xFF2D1B6B)
          : AppColors.secondaryContainer,
      onSecondaryContainer: isDark
          ? AppColors.secondaryLight
          : AppColors.secondary,
      tertiary: AppColors.amber,
      onTertiary: Colors.white,
      tertiaryContainer: isDark
          ? const Color(0xFF4A2E00)
          : AppColors.amberContainer,
      onTertiaryContainer: isDark ? AppColors.amberLight : AppColors.warning,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: isDark
          ? const Color(0xFF4A0E0E)
          : AppColors.errorContainer,
      onErrorContainer: isDark ? const Color(0xFFFFB3B3) : AppColors.error,
      surface: surf,
      onSurface: tPrim,
      surfaceContainerHighest: card,
      onSurfaceVariant: tSec,
      outline: border,
      shadow: isDark ? const Color(0x66000000) : const Color(0x1A4F46E5),
      inverseSurface: isDark ? AppColors.bgLight : AppColors.bgDark,
      onInverseSurface: isDark
          ? AppColors.textPrimLight
          : AppColors.textPrimDark,
      inversePrimary: isDark ? AppColors.primaryDark : AppColors.primaryLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      textTheme: AppTextStyles.build(dark: isDark),

      extensions: [
        SkeletonizerConfigData(
          enableSwitchAnimation: true,
          switchAnimationConfig: SwitchAnimationConfig(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.linear,
            switchOutCurve: Curves.linear,
            transitionBuilder: AnimatedSwitcher.defaultTransitionBuilder,
            layoutBuilder: AnimatedSwitcher.defaultLayoutBuilder,
            reverseDuration: const Duration(milliseconds: 300),
          ),
          effect: ShimmerEffect(
            baseColor: isDark ? AppColors.card2Dark : const Color(0xFFEEEEF8),
            highlightColor: isDark
                ? AppColors.borderDark
                : const Color(0xFFFFFFFF),
            duration: const Duration(milliseconds: 1500),
          ),
          containersColor: isDark
              ? AppColors.card2Dark
              : const Color(0xFFEEEEF8),
        ),
      ],

      appBarTheme: AppBarThemeData(
        backgroundColor: surf,
        foregroundColor: tPrim,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.winkySans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: tPrim,
        ),
        iconTheme: IconThemeData(color: tPrim, size: 22),
        actionsIconTheme: IconThemeData(color: tSec, size: 22),
      ),

      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primColor,
          foregroundColor: isDark ? Colors.black : Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.winkySans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primColor,
          side: BorderSide(color: primColor, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.winkySans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primColor,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.winkySans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: GoogleFonts.winkySans(
          fontSize: 14,
          color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
        ),
        labelStyle: GoogleFonts.winkySans(fontSize: 14, color: tSec),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surf,
        indicatorColor: primColor.withValues(alpha: 0.15),
        elevation: 0,
        height: 62,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 22,
            color: s.contains(WidgetState.selected) ? primColor : tSec,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => GoogleFonts.winkySans(
            fontSize: 11,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
            color: s.contains(WidgetState.selected) ? primColor : tSec,
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.card2Dark : AppColors.card2Light,
        selectedColor: primColor,
        disabledColor: border,
        labelStyle: GoogleFonts.winkySans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        side: BorderSide(color: border),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primColor,
        linearTrackColor: isDark
            ? AppColors.borderDark
            : AppColors.primaryContainer,
        circularTrackColor: isDark
            ? AppColors.borderDark
            : AppColors.primaryContainer,
        linearMinHeight: 6,
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: primColor,
        inactiveTrackColor: isDark
            ? AppColors.borderDark
            : AppColors.primaryContainer,
        thumbColor: primColor,
        overlayColor: primColor.withValues(alpha: 0.12),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primColor : tSec,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? primColor.withValues(alpha: 0.35)
              : isDark
              ? AppColors.borderDark
              : const Color(0xFFDDDDEE),
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primColor : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(
          isDark ? Colors.black : Colors.white,
        ),
        side: BorderSide(color: border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: primColor,
        unselectedLabelColor: tSec,
        indicatorColor: primColor,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: GoogleFonts.winkySans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.winkySans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        dividerColor: border,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primColor,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: primColor,
        tileColor: card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minLeadingWidth: 20,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.card2Dark : AppColors.primaryDark,
        contentTextStyle: GoogleFonts.winkySans(
          color: Colors.white,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: card,
        elevation: 8,
        shadowColor: isDark ? const Color(0x66000000) : const Color(0x224F46E5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.winkySans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: tPrim,
        ),
        contentTextStyle: GoogleFonts.winkySans(fontSize: 13, color: tSec),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        modalBackgroundColor: card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        elevation: 8,
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.card2Dark : AppColors.primaryDark,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: GoogleFonts.winkySans(fontSize: 12, color: Colors.white),
      ),

      badgeTheme: BadgeThemeData(
        backgroundColor: AppColors.error,
        textColor: Colors.white,
        textStyle: GoogleFonts.winkySans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surf,
        selectedItemColor: primColor,
        unselectedItemColor: tSec,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.winkySans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.winkySans(
          fontSize: 11,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
