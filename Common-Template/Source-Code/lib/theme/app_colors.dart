import 'package:flutter/material.dart';

/// Reusable colour tokens for PawCover.
/// Palette: fresh green, crisp white, and soft blue with accessible contrast.
class AppColors {
  AppColors._();

  // Brand Primary (Fresh Green)
  static const Color primary = Color(0xFF1B8A5A);
  static const Color primaryDark = Color(0xFF146C46);
  static const Color primaryLight = Color(0xFFE6F5EE);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Brand Secondary (Soft Blue)
  static const Color secondary = Color(0xFF2B7A9B);
  static const Color secondaryLight = Color(0xFFEAF4F8);
  static const Color onSecondary = Color(0xFFFFFFFF);

  // Surfaces & Backgrounds (Crisp White & Soft Tints)
  static const Color background = Color(0xFFF8FBFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F6F4);

  // Text & Iconography (High-contrast neutrals)
  static const Color textPrimary = Color(0xFF132A22);
  static const Color textSecondary = Color(0xFF4A635A);
  static const Color textMuted = Color(0xFF6E857C);

  // Borders & Dividers
  static const Color border = Color(0xFFD5E3DD);
  static const Color borderFocus = Color(0xFF1B8A5A);

  // Semantic Status
  static const Color success = Color(0xFF1B8A5A);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF2B7A9B);
}
