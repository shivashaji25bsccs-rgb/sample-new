import 'package:flutter/material.dart';
import '../models/saved_policy_model.dart';
import '../services/saved_plan_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';

/// Displays and manages saved sample plans and pet-plan associations.
class MyInsurancePage extends StatefulWidget {
  const MyInsurancePage({
    super.key,
    this.storage = const SavedPlanStorageService(),
  });

  final SavedPlanStorageService storage;

  @override
  State<MyInsurancePage> createState() => _MyInsurancePageState();
}

class _MyInsurancePageState extends State<MyInsurancePage> {
  List<SavedPolicyModel> _policies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final policies = await widget.storage.loadPolicies();
    if (!mounted) return;
    setState(() {
      _policies = policies;
      _loading = false;
    });
  }

  Future<void> _editRenewalDate(SavedPolicyModel policy) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: policy.renewalDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;
    final updated = await widget.storage.savePolicy(
      policy.copyWith(renewalDate: picked),
    );
    if (!mounted) return;
    setState(() => _policies = updated);
  }

  Future<void> _remove(SavedPolicyModel policy) async {
    final updated = await widget.storage.removePolicy(policy.id);
    if (!mounted) return;
    setState(() => _policies = updated);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'My Insurance',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoCard(
            backgroundColor: AppColors.secondaryLight,
            child: const Text(
              'Saved sample plans are for personal comparison only and are NOT active purchased insurance policies.',
              style: AppTypography.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_policies.isEmpty)
            InfoCard(
              child: const Text(
                'No saved insurance plans linked to a pet yet. Open a plan in Compare Plans to save and assign it.',
                style: AppTypography.bodyMedium,
              ),
            )
          else
            for (final policy in _policies) ...[
              InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            policy.planName,
                            style: AppTypography.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: const Text(
                            'Sample Plan',
                            style: AppTypography.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    Text(policy.providerName, style: AppTypography.bodyMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Pet: ${policy.petName}',
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Premium: ${Formatters.currency(policy.monthlyPrice)}/mo • '
                      'Limit: ${Formatters.wholeCurrency(policy.annualLimit)}/yr',
                      style: AppTypography.bodyMedium,
                    ),
                    Text(
                      'Reimbursement: ${policy.reimbursementPercent}% • '
                      'Deductible: ${Formatters.wholeCurrency(policy.deductible)}',
                      style: AppTypography.bodyMedium,
                    ),
                    Text(
                      'Renewal Date: ${policy.renewalDate.day.toString().padLeft(2, '0')}/'
                      '${policy.renewalDate.month.toString().padLeft(2, '0')}/'
                      '${policy.renewalDate.year}',
                      style: AppTypography.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => _editRenewalDate(policy),
                          child: const Text('Edit Renewal'),
                        ),
                        TextButton(
                          onPressed: () => _remove(policy),
                          child: const Text(
                            'Remove',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }
}
