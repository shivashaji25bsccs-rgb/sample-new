import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Reusable spacing, radius, and border tokens for PawCover.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class AppRadii {
  AppRadii._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double pill = 999.0;

  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius button = BorderRadius.circular(md);
  static final BorderRadius input = BorderRadius.circular(md);
}

class AppBorders {
  AppBorders._();

  static const BorderSide subtle = BorderSide(
    color: AppColors.border,
    width: 1.0,
  );

  static const BorderSide focused = BorderSide(
    color: AppColors.borderFocus,
    width: 1.5,
  );
}
