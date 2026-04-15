import 'package:flutter/material.dart';

/// Central color palette. Use through AppTheme, not directly in widgets.
class AppColors {
  AppColors._();

  // Brand
  static const Color brand = Color(0xFF2D6BFF);
  static const Color brandDark = Color(0xFF1E4FD6);
  static const Color brandLight = Color(0xFF5B8BFF);
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4B7BFF), Color(0xFF2D6BFF)],
  );

  // Category accents (consistent across themes)
  static const Color red = Color(0xFFFF5A5F);
  static const Color orange = Color(0xFFFF8A3D);
  static const Color amber = Color(0xFFFFB946);
  static const Color green = Color(0xFF35C38F);
  static const Color teal = Color(0xFF14B8A6);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color pink = Color(0xFFEC4899);

  // Light theme
  static const Color lightBg = Color(0xFFF5F6FA);
  static const Color lightSurface = Colors.white;
  static const Color lightSurfaceAlt = Color(0xFFF0F2F7);
  static const Color lightBorder = Color(0xFFE5E7EE);
  static const Color lightText = Color(0xFF0F1222);
  static const Color lightTextMuted = Color(0xFF6B7280);

  // Dark theme
  static const Color darkBg = Color(0xFF0B0D14);
  static const Color darkSurface = Color(0xFF151824);
  static const Color darkSurfaceAlt = Color(0xFF1E2231);
  static const Color darkBorder = Color(0xFF262A3B);
  static const Color darkText = Color(0xFFF3F4F8);
  static const Color darkTextMuted = Color(0xFF9CA3AF);
}
