import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF8C71F5);
  static const Color secondary = Color(0xFF1A1A1A);

  // Base
  static const Color white = Color(0xFFF7F7F7);
  static const Color text = Color(0xFFF7F7F7);

  // Light theme
  static const Color lightBackground = Color(0xFFF7F6F2);
  static const Color lightSurface = Color(0xFFFAF9F6);
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF666666);
  static const Color lightBorder = Color(0xFFA8A59E);
  static const Color lightSecondaryButton = Color(0xFFEAE8E3);
  static const Color lightDisabledBackground = Color(0xFFE4E2DD);
  static const Color lightDisabledText = Color(0xFF96948F);
  static const Color lightLink = Color(0xFF7053D6);
  static const Color lightError = Color(0xFFB3261E);

  // Dark theme and existing screen compatibility
  static const Color darkBackground = secondary;
  static const Color background = darkBackground;
  static const Color surface = Color(0xFF242424);

  // Text
  static const Color textPrimary = white;
  static const Color textSecondary = Color(0xFFB8B8B8);
  static const Color textMuted = Color(0xFF858585);

  // States
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFB74D);
  static const Color error = Color(0xFFE57373);
  static const Color info = Color(0xFF64B5F6);

  // Borders
  static const Color border = Color(0xFF353535);
}
