import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';

class _TermItem {
  const _TermItem({
    required this.term,
    required this.definition,
    required this.example,
  });

  final String term;
  final String definition;
  final String example;
}

/// Searchable educational guide explaining common pet insurance terms simply.
class TerminologyGuidePage extends StatefulWidget {
  const TerminologyGuidePage({super.key});

  @override
  State<TerminologyGuidePage> createState() => _TerminologyGuidePageState();
}

class _TerminologyGuidePageState extends State<TerminologyGuidePage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const List<_TermItem> _terms = [
    _TermItem(
      term: 'Premium',
      definition:
          'The regular amount you pay (monthly or annually) to keep your pet insurance policy active.',
      example:
          'Paying \$25 every month to keep your dog covered for accidents and illnesses.',
    ),
    _TermItem(
      term: 'Deductible',
      definition:
          'The amount you pay out of pocket before the insurer starts reimbursing eligible vet bills.',
      example:
          'With a \$250 annual deductible and a \$600 eligible vet bill, you pay the first \$250 before reimbursement applies to the remaining \$350.',
    ),
    _TermItem(
      term: 'Reimbursement Percentage',
      definition:
          'The share of an eligible vet bill the insurer pays back after your deductible is met.',
      example:
          'At 80% reimbursement, if \$350 remains after your deductible, the insurer pays \$280 and you pay \$70.',
    ),
    _TermItem(
      term: 'Waiting Period',
      definition:
          'The time after a policy begins before coverage for specific accidents or illnesses becomes active.',
      example:
          'A 14-day illness waiting period means illnesses diagnosed in the first 14 days are not covered.',
    ),
    _TermItem(
      term: 'Exclusion',
      definition:
          'Specific conditions, treatments, or costs that an insurance policy explicitly does not cover.',
      example:
          'Routine grooming, pet food, or cosmetic procedures are commonly listed as exclusions.',
    ),
    _TermItem(
      term: 'Annual Limit',
      definition:
          'The maximum total amount an insurer will reimburse for eligible claims within a single policy year.',
      example:
          'With a \$10,000 annual limit, once your approved claims reach \$10,000 for the year, no further payouts occur until renewal.',
    ),
    _TermItem(
      term: 'Co-payment',
      definition:
          'The fixed percentage or flat amount of an eligible vet bill that you are responsible for paying alongside the insurer.',
      example:
          'If your plan reimburses 80%, your co-payment share on the remaining eligible amount is 20%.',
    ),
    _TermItem(
      term: 'Pre-existing Condition',
      definition:
          'Any injury, illness, or symptom your pet showed signs of or received treatment for before the policy started or during a waiting period.',
      example:
          'If your cat was diagnosed with diabetes before buying a policy, future diabetes treatments are usually excluded.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_TermItem> get _filteredTerms {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _terms;
    return _terms.where((t) {
      return t.term.toLowerCase().contains(q) ||
          t.definition.toLowerCase().contains(q) ||
          t.example.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredTerms;

    return AppScaffold(
      title: 'Insurance Guide',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoCard(
            backgroundColor: AppColors.secondaryLight,
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.menu_book_outlined,
                    size: 18, color: AppColors.secondary),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Educational information only. This guide does not replace your actual insurance policy documents or professional advice.',
                    style: AppTypography.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search insurance terms...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.md),
          if (items.isEmpty)
            InfoCard(
              child: const Text(
                'No matching terminology found.',
                style: AppTypography.bodyMedium,
              ),
            )
          else
            for (final item in items) ...[
              InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.term, style: AppTypography.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(item.definition, style: AppTypography.bodyMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Text(
                        'Example: ${item.example}',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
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
