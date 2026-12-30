/// Structured insurance plan model for PawCover.
/// All sample plans are marked as illustrative demonstration data only.
class PolicyPlan {
  const PolicyPlan({
    required this.id,
    required this.providerName,
    required this.name,
    required this.coveredSpecies,
    required this.monthlyPrice,
    required this.annualPrice,
    required this.waitingPeriods,
    required this.exclusions,
    required this.annualLimit,
    required this.reimbursementPercent,
    required this.deductible,
    required this.additionalBenefits,
    this.isIllustrative = true,
  });

  final String id;
  final String providerName;
  final String name;
  final List<String> coveredSpecies;
  final double monthlyPrice;
  final double annualPrice;
  final String waitingPeriods;
  final List<String> exclusions;
  final double annualLimit;
  final int reimbursementPercent;
  final double deductible;
  final List<String> additionalBenefits;
  final bool isIllustrative;
}
