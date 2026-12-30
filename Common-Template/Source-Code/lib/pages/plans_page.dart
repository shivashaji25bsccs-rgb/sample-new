import 'package:flutter/material.dart';
import '../models/policy_plan.dart';
import '../services/insurance_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/info_card.dart';
import 'compare_matrix_page.dart';
import 'my_insurance_page.dart';
import 'plan_detail_page.dart';

enum _PlanSort {
  premiumLowToHigh,
  premiumHighToLow,
  coverageHighToLow,
}

/// Interactive Compare Plans screen with species filter, search, and sorting.
class PlansPage extends StatefulWidget {
  const PlansPage({super.key, this.service = const InsuranceService()});

  final InsuranceService service;

  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _selectedIds = [];
  String _speciesFilter = 'All';
  _PlanSort _sort = _PlanSort.premiumLowToHigh;
  String _query = '';

  void _toggleCompare(PolicyPlan plan) {
    setState(() {
      if (_selectedIds.contains(plan.id)) {
        _selectedIds.remove(plan.id);
      } else if (_selectedIds.length < 3) {
        _selectedIds.add(plan.id);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You can compare up to 3 plans at a time.'),
          ),
        );
      }
    });
  }

  Future<void> _openComparison(List<PolicyPlan> allPlans) async {
    final selected =
        allPlans.where((p) => _selectedIds.contains(p.id)).toList();
    final updated = await Navigator.of(context).push<List<PolicyPlan>>(
      MaterialPageRoute<List<PolicyPlan>>(
        builder: (_) => CompareMatrixPage(initialPlans: selected),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _selectedIds
          ..clear()
          ..addAll(updated.map((p) => p.id));
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PolicyPlan> _filteredAndSorted(List<PolicyPlan> plans) {
    final q = _query.trim().toLowerCase();
    final filtered = plans.where((plan) {
      final matchesSpecies =
          _speciesFilter == 'All' || plan.coveredSpecies.contains(_speciesFilter);
      final matchesQuery = q.isEmpty ||
          plan.name.toLowerCase().contains(q) ||
          plan.providerName.toLowerCase().contains(q) ||
          plan.additionalBenefits.any((b) => b.toLowerCase().contains(q));
      return matchesSpecies && matchesQuery;
    }).toList();

    switch (_sort) {
      case _PlanSort.premiumLowToHigh:
        filtered.sort((a, b) => a.monthlyPrice.compareTo(b.monthlyPrice));
      case _PlanSort.premiumHighToLow:
        filtered.sort((a, b) => b.monthlyPrice.compareTo(a.monthlyPrice));
      case _PlanSort.coverageHighToLow:
        filtered.sort((a, b) => b.annualLimit.compareTo(a.annualLimit));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final allPlans = widget.service.getAvailablePlans();
    final plans = _filteredAndSorted(allPlans);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Compare Plans', style: AppTypography.headlineMedium),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MyInsurancePage(),
                ),
              ),
              icon: const Icon(Icons.bookmark_outline, size: 18),
              label: const Text('My Insurance'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        InfoCard(
          backgroundColor: AppColors.secondaryLight,
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: AppColors.secondary),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  InsuranceService.illustrativeDisclaimer,
                  style: AppTypography.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search provider, plan, or benefit...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final species in ['All', 'Dog', 'Cat'])
              ChoiceChip(
                label: Text(species),
                selected: _speciesFilter == species,
                selectedColor: AppColors.primaryLight,
                onSelected: (_) => setState(() => _speciesFilter = species),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<_PlanSort>(
          initialValue: _sort,
          decoration: const InputDecoration(
            labelText: 'Sort by',
            prefixIcon: Icon(Icons.sort),
          ),
          items: const [
            DropdownMenuItem(
              value: _PlanSort.premiumLowToHigh,
              child: Text('Monthly Premium: Low to High'),
            ),
            DropdownMenuItem(
              value: _PlanSort.premiumHighToLow,
              child: Text('Monthly Premium: High to Low'),
            ),
            DropdownMenuItem(
              value: _PlanSort.coverageHighToLow,
              child: Text('Annual Limit: High to Low'),
            ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _sort = value);
          },
        ),
        const SizedBox(height: AppSpacing.md),
        if (_selectedIds.isNotEmpty) ...[
          InfoCard(
            backgroundColor: AppColors.primaryLight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_selectedIds.length}/3 selected to compare',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _openComparison(allPlans),
                  child: const Text('Compare'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (plans.isEmpty)
          InfoCard(
            child: const Text(
              'No demo plans match your current search or filter.',
              style: AppTypography.bodyMedium,
            ),
          )
        else
          for (final plan in plans) ...[
            InkWell(
              borderRadius: AppRadii.card,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlanDetailPage(plan: plan),
                ),
              ),
              child: _PlanComparisonCard(
                plan: plan,
                isSelected: _selectedIds.contains(plan.id),
                onToggleCompare: () => _toggleCompare(plan),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _PlanComparisonCard extends StatelessWidget {
  const _PlanComparisonCard({
    required this.plan,
    required this.isSelected,
    required this.onToggleCompare,
  });

  final PolicyPlan plan;
  final bool isSelected;
  final VoidCallback onToggleCompare;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.name, style: AppTypography.titleMedium),
                    Text(plan.providerName, style: AppTypography.bodyMedium),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${Formatters.currency(plan.monthlyPrice)}/mo',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'Demo data',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _MetricBadge(
                label: 'Annual Limit',
                value: Formatters.wholeCurrency(plan.annualLimit),
              ),
              _MetricBadge(
                label: 'Reimbursement',
                value: '${plan.reimbursementPercent}%',
              ),
              _MetricBadge(
                label: 'Deductible',
                value: Formatters.wholeCurrency(plan.deductible),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Waiting period: ${plan.waitingPeriods}',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onToggleCompare,
              icon: Icon(
                isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                size: 18,
                color: AppColors.primary,
              ),
              label: Text(isSelected ? 'Selected' : 'Add to Compare'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.fromBorderSide(AppBorders.subtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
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
