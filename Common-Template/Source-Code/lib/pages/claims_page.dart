import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';

/// Displays recent claims and quick claim submission entry.
class ClaimsPage extends StatelessWidget {
  const ClaimsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Claims', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Track reimbursements and submit new vet invoices.',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        InfoCard(
          backgroundColor: AppColors.secondaryLight,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No active claims', style: AppTypography.titleMedium),
              SizedBox(height: AppSpacing.xs),
              Text(
                'When you submit a vet receipt, its status will appear here.',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: 'Start a New Claim',
          onPressed: () {},
        ),
      ],
    );
  }
}
