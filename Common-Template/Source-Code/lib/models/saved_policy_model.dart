/// Represents a saved sample plan optionally associated with a registered pet.
class SavedPolicyModel {
  const SavedPolicyModel({
    required this.id,
    required this.planId,
    required this.petId,
    required this.petName,
    required this.providerName,
    required this.planName,
    required this.monthlyPrice,
    required this.annualLimit,
    required this.reimbursementPercent,
    required this.deductible,
    required this.renewalDate,
    this.isSamplePlan = true,
  });

  final String id;
  final String planId;
  final String petId;
  final String petName;
  final String providerName;
  final String planName;
  final double monthlyPrice;
  final double annualLimit;
  final int reimbursementPercent;
  final double deductible;
  final DateTime renewalDate;
  final bool isSamplePlan;

  SavedPolicyModel copyWith({
    DateTime? renewalDate,
  }) =>
      SavedPolicyModel(
        id: id,
        planId: planId,
        petId: petId,
        petName: petName,
        providerName: providerName,
        planName: planName,
        monthlyPrice: monthlyPrice,
        annualLimit: annualLimit,
        reimbursementPercent: reimbursementPercent,
        deductible: deductible,
        renewalDate: renewalDate ?? this.renewalDate,
        isSamplePlan: isSamplePlan,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'planId': planId,
        'petId': petId,
        'petName': petName,
        'providerName': providerName,
        'planName': planName,
        'monthlyPrice': monthlyPrice,
        'annualLimit': annualLimit,
        'reimbursementPercent': reimbursementPercent,
        'deductible': deductible,
        'renewalDate': renewalDate.toIso8601String(),
        'isSamplePlan': isSamplePlan,
      };

  factory SavedPolicyModel.fromJson(Map<String, dynamic> json) =>
      SavedPolicyModel(
        id: json['id'] as String,
        planId: json['planId'] as String,
        petId: json['petId'] as String,
        petName: json['petName'] as String,
        providerName: json['providerName'] as String,
        planName: json['planName'] as String,
        monthlyPrice: (json['monthlyPrice'] as num).toDouble(),
        annualLimit: (json['annualLimit'] as num).toDouble(),
        reimbursementPercent: (json['reimbursementPercent'] as num).toInt(),
        deductible: (json['deductible'] as num).toDouble(),
        renewalDate: DateTime.parse(json['renewalDate'] as String),
        isSamplePlan: json['isSamplePlan'] as bool? ?? true,
      );
}
