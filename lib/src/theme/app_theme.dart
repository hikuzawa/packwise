import 'package:flutter/material.dart';

/// PackWise「スマート・トラベルギア＆搭乗券」デザインシステムのカラートークン。
abstract final class AppColors {
  static const Color oceanBlue = Color(0xFF0E6BA8);
  static const Color oceanBlueSoft = Color(0xFFE8F3FA);
  static const Color oceanBlueDeep = Color(0xFF094F7D);

  static const Color warmSand = Color(0xFFF7F6F2);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFEAE7DF);
  static const Color subtleSurface = Color(0xFFF1EFE9);

  static const Color textPrimary = Color(0xFF1A222C);
  static const Color textSecondary = Color(0xFF637080);

  static const Color travelMint = Color(0xFF1A936F);
  static const Color travelMintSoft = Color(0xFFE7F6F0);

  static const Color coralRed = Color(0xFFE05A47);
  static const Color coralRedSoft = Color(0xFFFDECE9);

  static const Color jalanOrange = Color(0xFFF26B21);
  static const Color jalanOrangeSoft = Color(0xFFFFF1E8);

  static const Color amazonAmber = Color(0xFFB45309);
  static const Color amazonAmberSoft = Color(0xFFFEF3C7);
}

/// 等幅数字（tabular numerals）のテキストスタイルヘルパー。
TextStyle tabularStyle(TextStyle base) {
  return base.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// PackWise 用 Material 3 ライトテーマ。
abstract final class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.oceanBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.oceanBlue,
      onPrimary: Colors.white,
      primaryContainer: AppColors.oceanBlueSoft,
      onPrimaryContainer: AppColors.oceanBlueDeep,
      secondary: AppColors.travelMint,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.travelMintSoft,
      onSecondaryContainer: AppColors.travelMint,
      error: AppColors.coralRed,
      onError: Colors.white,
      errorContainer: AppColors.coralRedSoft,
      onErrorContainer: AppColors.coralRed,
      surface: AppColors.cardWhite,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.cardBorder,
      outlineVariant: AppColors.cardBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmSand,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.warmSand,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.warmSand,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.oceanBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.coralRed),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.oceanBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.oceanBlue,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.cardWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) => Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.travelMint;
          }
          return AppColors.cardBorder;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
