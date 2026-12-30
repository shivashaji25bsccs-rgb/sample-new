import 'package:flutter/material.dart';
import '../models/policy_plan.dart';
import '../services/insurance_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';

/// Side-by-side comparison of up to three selected PawCover insurance plans.
class CompareMatrixPage extends StatefulWidget {
  const CompareMatrixPage({super.key, required this.initialPlans});

  final List<PolicyPlan> initialPlans;

  @override
  State<CompareMatrixPage> createState() => _CompareMatrixPageState();
}

class _CompareMatrixPageState extends State<CompareMatrixPage> {
  late List<PolicyPlan> _plans;

  @override
  void initState() {
    super.initState();
    _plans = List<PolicyPlan>.from(widget.initialPlans);
  }

  void _removePlan(String id) {
    setState(() => _plans.removeWhere((p) => p.id == id));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_plans);
        }
      },
      child: AppScaffold(
        title: 'Side-by-Side Comparison',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoCard(
              backgroundColor: AppColors.secondaryLight,
              child: const Text(
                '${InsuranceService.illustrativeDisclaimer} '
                'Highlighted rows show where plan terms differ.',
                style: AppTypography.bodyMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_plans.isEmpty)
              InfoCard(
                child: const Text(
                  'No plans selected for comparison. Go back to add up to 3 plans.',
                  style: AppTypography.bodyMedium,
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: const FixedColumnWidth(160),
                  border: TableBorder.all(color: AppColors.border, width: 1),
                  children: [
                    TableRow(
                      decoration: const BoxDecoration(color: AppColors.primaryLight),
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.sm),
                          child: Text('Feature', style: AppTypography.titleMedium),
                        ),
                        for (final plan in _plans)
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(plan.name, style: AppTypography.titleMedium),
                                Text(
                                  plan.providerName,
                                  style: AppTypography.bodyMedium,
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 28),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () => _removePlan(plan.id),
                                  icon: const Icon(Icons.close,
                                      size: 16, color: AppColors.error),
                                  label: const Text(
                                    'Remove',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    _comparisonRow(
                      'Monthly Premium',
                      _plans.map((p) => Formatters.currency(p.monthlyPrice)).toList(),
                    ),
                    _comparisonRow(
                      'Annual Premium',
                      _plans.map((p) => Formatters.wholeCurrency(p.annualPrice)).toList(),
                    ),
                    _comparisonRow(
                      'Annual Claim Limit',
                      _plans.map((p) => Formatters.wholeCurrency(p.annualLimit)).toList(),
                    ),
                    _comparisonRow(
                      'Reimbursement',
                      _plans.map((p) => '${p.reimbursementPercent}%').toList(),
                    ),
                    _comparisonRow(
                      'Deductible',
                      _plans.map((p) => Formatters.wholeCurrency(p.deductible)).toList(),
                    ),
                    _comparisonRow(
                      'Waiting Periods',
                      _plans.map((p) => p.waitingPeriods).toList(),
                    ),
                    _comparisonRow(
                      'Exclusions',
                      _plans.map((p) => p.exclusions.join(', ')).toList(),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  TableRow _comparisonRow(String label, List<String> values) {
    final hasDifference = values.toSet().length > 1;
    return TableRow(
      decoration: BoxDecoration(
        color: hasDifference ? AppColors.secondaryLight : AppColors.surface,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        for (final val in values)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(val, style: AppTypography.bodyMedium),
          ),
      ],
    );
  }
}
