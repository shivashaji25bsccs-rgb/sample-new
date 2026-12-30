import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Reusable surface card with consistent border, radius, and padding.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.surface,
  });

  final Widget child;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadii.card,
        border: Border.fromBorderSide(AppBorders.subtle),
      ),
      child: child,
    );
  }
}
