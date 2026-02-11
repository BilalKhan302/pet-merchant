import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFFFF6B6B);
  static const Color secondary = Color(0xFFFEB47B);

  // Background colors
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundScaffoldLight = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color white = Colors.white;
  static const Color surfaceDark = Color(0xFF1E1E1E);

  // Text colors
  static const Color textPrimaryLight = Color(0xFF333333);
  static const Color textSecondaryLight = Color(0xFF666666);
  static const Color textPrimaryDark = Color(0xFFE0E0E0);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);

  // Icon / Accent colors
  static const Color iconColor = Color(0xFFFF6B6B);

  // Card background gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFFE0D1), Color(0xFFFFBE98)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Merchant Login Theme Colors
  static const Color merchantThemeColor = Color(0xFFFF6B6B);
  static const LinearGradient mainBgGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
