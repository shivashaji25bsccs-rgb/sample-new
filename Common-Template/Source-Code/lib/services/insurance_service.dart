import '../models/pet_model.dart';
import '../models/policy_plan.dart';

/// Provides clearly labelled illustrative PawCover pet and insurance plan data.
/// Sample premiums and coverage terms are for demonstration only — not real quotes.
class InsuranceService {
  const InsuranceService();

  static const String illustrativeDisclaimer =
      'Illustrative demonstration data only — not verified real insurance offers.';

  List<PetModel> getSamplePets() {
    return [
      PetModel(
        id: 'pet-1',
        name: 'Bella',
        species: 'Dog',
        breed: 'Golden Retriever',
        dateOfBirth: DateTime(2023, 5, 14),
        gender: 'Female',
        weightKg: 27.5,
      ),
      PetModel(
        id: 'pet-2',
        name: 'Milo',
        species: 'Cat',
        breed: 'British Shorthair',
        dateOfBirth: DateTime(2024, 3, 8),
        gender: 'Male',
        weightKg: 4.8,
      ),
    ];
  }

  List<PolicyPlan> getAvailablePlans() {
    return const [
      PolicyPlan(
        id: 'essential',
        providerName: 'PawGuard Mutual (Demo)',
        name: 'Essential Care',
        coveredSpecies: ['Dog', 'Cat'],
        monthlyPrice: 19.99,
        annualPrice: 219.00,
        waitingPeriods: '2 days accident, 14 days illness',
        exclusions: ['Pre-existing conditions', 'Routine grooming & food'],
        annualLimit: 5000,
        reimbursementPercent: 70,
        deductible: 500,
        additionalBenefits: [
          'Emergency vet visits',
          '24/7 vet telehealth support',
        ],
      ),
      PolicyPlan(
        id: 'complete',
        providerName: 'HappyTail Assurance (Demo)',
        name: 'Complete PawCover',
        coveredSpecies: ['Dog', 'Cat'],
        monthlyPrice: 34.99,
        annualPrice: 389.00,
        waitingPeriods: '2 days accident, 14 days illness, 6 months cruciate',
        exclusions: ['Pre-existing conditions', 'Breeding & cosmetic procedures'],
        annualLimit: 15000,
        reimbursementPercent: 85,
        deductible: 250,
        additionalBenefits: [
          'Accidents, illnesses & diagnostics',
          'Prescription medications & surgery',
          '24/7 vet telehealth support',
        ],
      ),
      PolicyPlan(
        id: 'senior-care',
        providerName: 'ClearPaws Health (Demo)',
        name: 'Senior Companion',
        coveredSpecies: ['Dog', 'Cat'],
        monthlyPrice: 44.99,
        annualPrice: 499.00,
        waitingPeriods: '3 days accident, 21 days illness',
        exclusions: ['Pre-existing conditions', 'Experimental treatments'],
        annualLimit: 20000,
        reimbursementPercent: 90,
        deductible: 200,
        additionalBenefits: [
          'Chronic condition management',
          'Specialist referrals & imaging',
          'Rehabilitation therapy allowance',
        ],
      ),
    ];
  }
}
