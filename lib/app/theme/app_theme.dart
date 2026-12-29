import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      secondary: AppColors.lightLink,
      onSecondary: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,
      onSurfaceVariant: AppColors.lightTextSecondary,
      outline: AppColors.lightBorder,
      secondaryContainer: AppColors.lightSecondaryButton,
      onSecondaryContainer: AppColors.lightTextPrimary,
      surfaceContainerHighest: AppColors.lightDisabledBackground,
      error: AppColors.lightError,
    ),
    background: AppColors.lightBackground,
    disabledColor: AppColors.lightDisabledText,
  );

  static final ThemeData dark = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      secondary: AppColors.primary,
      onSecondary: AppColors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.border,
      secondaryContainer: AppColors.surface,
      onSecondaryContainer: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.border,
      error: AppColors.error,
    ),
    background: AppColors.darkBackground,
    disabledColor: AppColors.textMuted,
  );

  static ThemeData _build(
    ColorScheme colors, {
    required Color background,
    required Color disabledColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      disabledColor: disabledColor,
      fontFamily: 'Manrope',
      dividerColor: colors.outline,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.secondaryContainer,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: colors.onSecondaryContainer,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radius4),
        ),
      ),
      textTheme:
          TextTheme(
                displayLarge: AppTextStyles.displayLarge,
                displayMedium: AppTextStyles.displayMedium,
                headlineLarge: AppTextStyles.headlineLarge,
                headlineMedium: AppTextStyles.headlineMedium,
                titleLarge: AppTextStyles.titleLarge,
                titleMedium: AppTextStyles.titleMedium,
                bodyLarge: AppTextStyles.bodyLarge,
                labelLarge: AppTextStyles.labelLarge,
                labelMedium: AppTextStyles.labelMedium,
                labelSmall: AppTextStyles.labelSmall,
              )
              .apply(
                bodyColor: colors.onSurface,
                displayColor: colors.onSurface,
              )
              .copyWith(
                bodyMedium: AppTextStyles.bodyMedium.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                bodySmall: AppTextStyles.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
    );
  }
}
