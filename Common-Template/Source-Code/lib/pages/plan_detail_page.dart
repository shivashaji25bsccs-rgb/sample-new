import 'package:flutter/material.dart';
import '../models/pet_model.dart';
import '../models/policy_plan.dart';
import '../models/saved_policy_model.dart';
import '../services/insurance_service.dart';
import '../services/pet_storage_service.dart';
import '../services/saved_plan_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';

/// Detailed view of a single PawCover insurance plan with plain-language explanations.
class PlanDetailPage extends StatelessWidget {
  const PlanDetailPage({super.key, required this.plan});

  final PolicyPlan plan;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: plan.name,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoCard(
            backgroundColor: AppColors.primaryLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.providerName, style: AppTypography.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(plan.name, style: AppTypography.headlineMedium),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Text(
                      '${Formatters.currency(plan.monthlyPrice)}/mo',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      'or ${Formatters.wholeCurrency(plan.annualPrice)}/year',
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Covered species: ${plan.coveredSpecies.join(', ')}',
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Coverage Limits & Payouts',
                    style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                _DetailRow(
                  label: 'Annual Claim Limit',
                  value: Formatters.wholeCurrency(plan.annualLimit),
                ),
                _DetailRow(
                  label: 'Reimbursement',
                  value: '${plan.reimbursementPercent}%',
                ),
                _DetailRow(
                  label: 'Deductible',
                  value: Formatters.wholeCurrency(plan.deductible),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Covered Treatments & Benefits',
                    style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                for (final benefit in plan.additionalBenefits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text('• $benefit', style: AppTypography.bodyMedium),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Waiting Periods', style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(plan.waitingPeriods, style: AppTypography.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Exclusions', style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                for (final item in plan.exclusions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text('• $item', style: AppTypography.bodyMedium),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InfoCard(
            backgroundColor: AppColors.surfaceVariant,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Insurance Terms Explained Simply',
                    style: AppTypography.titleMedium),
                SizedBox(height: AppSpacing.xs),
                _TermNote(
                  term: 'Deductible',
                  meaning:
                      'The amount you pay out of pocket each year before the insurer starts reimbursing eligible vet bills.',
                ),
                _TermNote(
                  term: 'Reimbursement %',
                  meaning:
                      'The percentage of an eligible vet bill the insurer pays back after your deductible is met.',
                ),
                _TermNote(
                  term: 'Waiting Period',
                  meaning:
                      'The time after a policy starts before coverage for specific accidents or illnesses becomes active.',
                ),
                _TermNote(
                  term: 'Annual Claim Limit',
                  meaning:
                      'The maximum total amount the insurer will pay for eligible claims in one policy year.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InfoCard(
            backgroundColor: AppColors.secondaryLight,
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.secondary),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${InsuranceService.illustrativeDisclaimer} '
                    'Always verify actual policy terms, pricing, and exclusions directly with the insurance provider before purchasing.',
                    style: AppTypography.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Save Sample Plan for a Pet',
            onPressed: () async {
              final pets = await const PetStorageService().loadPets();
              if (!context.mounted) return;
              if (pets.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Add a pet in My Pets before saving a plan.'),
                  ),
                );
                return;
              }
              final chosen = await showDialog<PetModel>(
                context: context,
                builder: (ctx) => SimpleDialog(
                  title: const Text('Assign Sample Plan to Pet'),
                  children: [
                    for (final pet in pets)
                      SimpleDialogOption(
                        onPressed: () => Navigator.of(ctx).pop(pet),
                        child: Text('${pet.name} (${pet.species})'),
                      ),
                  ],
                ),
              );
              if (chosen == null) return;
              final policy = SavedPolicyModel(
                id: 'saved-${plan.id}-${chosen.id}',
                planId: plan.id,
                petId: chosen.id,
                petName: chosen.name,
                providerName: plan.providerName,
                planName: plan.name,
                monthlyPrice: plan.monthlyPrice,
                annualLimit: plan.annualLimit,
                reimbursementPercent: plan.reimbursementPercent,
                deductible: plan.deductible,
                renewalDate: DateTime.now().add(const Duration(days: 365)),
              );
              await const SavedPlanStorageService().savePolicy(policy);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Saved sample plan for ${chosen.name}.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TermNote extends StatelessWidget {
  const _TermNote({required this.term, required this.meaning});

  final String term;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: RichText(
        text: TextSpan(
          style: AppTypography.bodyMedium,
          children: [
            TextSpan(
              text: '$term: ',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            TextSpan(text: meaning),
          ],
        ),
      ),
    );
  }
}
