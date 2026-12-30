import 'package:flutter/material.dart';
import '../models/pet_model.dart';
import '../models/policy_plan.dart';
import '../services/insurance_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/info_card.dart';

/// PawCover home dashboard with welcome banner, summaries, quick actions,
/// recent claim activity, and helpful reminders.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.onComparePlans,
    required this.onAddPet,
    required this.onUploadVetBill,
    required this.onTrackClaim,
    this.userName = 'Alex',
    this.pets,
    this.activePlan,
    this.service = const InsuranceService(),
  });

  final VoidCallback onComparePlans;
  final VoidCallback onAddPet;
  final VoidCallback onUploadVetBill;
  final VoidCallback onTrackClaim;
  final String userName;
  final List<PetModel>? pets;
  final PolicyPlan? activePlan;
  final InsuranceService service;

  @override
  Widget build(BuildContext context) {
    final petList = pets ?? service.getSamplePets();
    final hasPets = petList.isNotEmpty;
    final hasPlan = activePlan != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _WelcomeBanner(userName: userName),
        const SizedBox(height: AppSpacing.md),
        const Text('Quick Actions', style: AppTypography.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        _QuickActionsGrid(
          onComparePlans: onComparePlans,
          onAddPet: onAddPet,
          onUploadVetBill: onUploadVetBill,
          onTrackClaim: onTrackClaim,
        ),
        const SizedBox(height: AppSpacing.md),
        _PetSummaryCard(
          pets: petList,
          hasPets: hasPets,
          onAddPet: onAddPet,
        ),
        const SizedBox(height: AppSpacing.sm),
        _InsuranceOverviewCard(
          activePlan: activePlan,
          hasPlan: hasPlan,
          onComparePlans: onComparePlans,
        ),
        const SizedBox(height: AppSpacing.sm),
        _RecentClaimsCard(onUploadVetBill: onUploadVetBill),
        const SizedBox(height: AppSpacing.sm),
        const _HelpfulRemindersCard(),
      ],
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      backgroundColor: AppColors.primaryLight,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, $userName',
                  style: AppTypography.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Protecting Every Paw, Every Day.',
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.card,
              border: Border.fromBorderSide(AppBorders.subtle),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.pets, size: 28, color: AppColors.primary),
                SizedBox(width: AppSpacing.xs),
                Icon(Icons.cruelty_free, size: 28, color: AppColors.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.onComparePlans,
    required this.onAddPet,
    required this.onUploadVetBill,
    required this.onTrackClaim,
  });

  final VoidCallback onComparePlans;
  final VoidCallback onAddPet;
  final VoidCallback onUploadVetBill;
  final VoidCallback onTrackClaim;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem(
        icon: Icons.shield_outlined,
        label: 'Compare Plans',
        onTap: onComparePlans,
      ),
      _ActionItem(
        icon: Icons.add_circle_outline,
        label: 'Add Pet',
        onTap: onAddPet,
      ),
      _ActionItem(
        icon: Icons.upload_file_outlined,
        label: 'Upload Vet Bill',
        onTap: onUploadVetBill,
      ),
      _ActionItem(
        icon: Icons.track_changes_outlined,
        label: 'Track Claim',
        onTap: onTrackClaim,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final action in actions)
              SizedBox(
                width: itemWidth,
                child: InkWell(
                  borderRadius: AppRadii.card,
                  onTap: action.onTap,
                  child: InfoCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                          child: Icon(
                            action.icon,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            action.label,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ActionItem {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _PetSummaryCard extends StatelessWidget {
  const _PetSummaryCard({
    required this.pets,
    required this.hasPets,
    required this.onAddPet,
  });

  final List<PetModel> pets;
  final bool hasPets;
  final VoidCallback onAddPet;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      backgroundColor: AppColors.secondaryLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pet Summary', style: AppTypography.titleMedium),
              TextButton(onPressed: onAddPet, child: const Text('Add Pet')),
            ],
          ),
          if (!hasPets)
            const Text(
              'No pets added yet. Add your dog or cat to personalise coverage.',
              style: AppTypography.bodyMedium,
            )
          else
            for (final pet in pets)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  '${pet.name} • ${pet.species} • ${Formatters.petAge(pet.ageYears)}',
                  style: AppTypography.bodyMedium,
                ),
              ),
        ],
      ),
    );
  }
}

class _InsuranceOverviewCard extends StatelessWidget {
  const _InsuranceOverviewCard({
    required this.activePlan,
    required this.hasPlan,
    required this.onComparePlans,
  });

  final PolicyPlan? activePlan;
  final bool hasPlan;
  final VoidCallback onComparePlans;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Insurance Overview', style: AppTypography.titleMedium),
              TextButton(
                onPressed: onComparePlans,
                child: const Text('Compare'),
              ),
            ],
          ),
          if (!hasPlan)
            const Text(
              'No active policy yet. Compare PawCover plans to find the right fit.',
              style: AppTypography.bodyMedium,
            )
          else
            Text(
              '${activePlan!.name} • ${Formatters.currency(activePlan!.monthlyPrice)}/mo',
              style: AppTypography.bodyMedium,
            ),
        ],
      ),
    );
  }
}

class _RecentClaimsCard extends StatelessWidget {
  const _RecentClaimsCard({required this.onUploadVetBill});

  final VoidCallback onUploadVetBill;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Claim Activity', style: AppTypography.titleMedium),
              TextButton(
                onPressed: onUploadVetBill,
                child: const Text('Upload Bill'),
              ),
            ],
          ),
          const Text(
            'No claims submitted yet. Upload a vet bill to start tracking.',
            style: AppTypography.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _HelpfulRemindersCard extends StatelessWidget {
  const _HelpfulRemindersCard();

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      backgroundColor: AppColors.surfaceVariant,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Helpful Reminders', style: AppTypography.titleMedium),
          SizedBox(height: AppSpacing.xs),
          Text(
            '• Keep vaccination certificates handy for faster claim approval.',
            style: AppTypography.bodyMedium,
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            '• Schedule an annual wellness check-up to keep your pet healthy.',
            style: AppTypography.bodyMedium,
          ),
        ],
      ),
    );
  }
}
