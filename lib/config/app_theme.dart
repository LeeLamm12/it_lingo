import 'package:material_ui/material_ui.dart';

import 'const.dart';

/// Chủ đề Material 3 sáng và tối tập trung một chỗ cho toàn bộ ITLingo.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      primaryContainer: AppColors.softBackground,
      onPrimaryContainer: AppColors.primary,
      secondaryContainer: AppColors.softBackground,
      onSecondaryContainer: AppColors.primary,
      surface: Colors.white,
      onSurface: AppColors.textDark,
      outlineVariant: AppColors.borderLight,
      error: AppColors.error,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.scaffoldLight,
      cardColor: Colors.white,
      cardElevation: 2,
      cardShadowColor: AppColors.primary.withValues(alpha: 0.12),
      borderColor: AppColors.borderLight,
      inputFillColor: Colors.white,
      appBarTitleColor: AppColors.primary,
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primaryDark,
      onPrimary: const Color(0xFF0A2036),
      secondary: AppColors.secondary,
      onSecondary: const Color(0xFF081B30),
      primaryContainer: AppColors.primaryContainerDark,
      onPrimaryContainer: const Color(0xFFDCEBFF),
      secondaryContainer: const Color(0xFF1F3854),
      onSecondaryContainer: const Color(0xFFDCEBFF),
      surface: AppColors.cardDark,
      onSurface: AppColors.textLight,
      outlineVariant: AppColors.borderDark,
      error: const Color(0xFFEF7A72),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.scaffoldDark,
      cardColor: AppColors.cardDark,
      cardElevation: 0,
      cardShadowColor: Colors.transparent,
      borderColor: AppColors.borderDark,
      inputFillColor: AppColors.cardDark,
      appBarTitleColor: AppColors.primaryDark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required Color cardColor,
    required double cardElevation,
    required Color cardShadowColor,
    required Color borderColor,
    required Color inputFillColor,
    required Color appBarTitleColor,
  }) {
    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppConst.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: appBarTitleColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppConst.fontFamily,
          color: appBarTitleColor,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: cardElevation,
        shadowColor: cardShadowColor,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: borderColor),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: BorderSide(color: borderColor),
        selectedColor: colorScheme.primaryContainer,
        backgroundColor: cardColor,
        checkmarkColor: colorScheme.onPrimaryContainer,
        labelStyle: TextStyle(
          fontFamily: AppConst.fontFamily,
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          minimumSize: const Size(0, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: AppConst.fontFamily,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: AppConst.fontFamily,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 3,
        shape: const CircleBorder(),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: cardColor,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withValues(alpha: 0.62),
        type: BottomNavigationBarType.fixed,
        elevation: 6,
        selectedLabelStyle: const TextStyle(
          fontFamily: AppConst.fontFamily,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: AppConst.fontFamily,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: roundedShape,
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
      ),
    );
  }
}
