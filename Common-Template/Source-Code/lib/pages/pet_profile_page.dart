import 'package:flutter/material.dart';
import '../models/pet_model.dart';
import '../models/policy_plan.dart';
import '../services/pet_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';
import 'pet_form_page.dart';

/// Detailed profile screen for a single pet with health, document, and policy sections.
class PetProfilePage extends StatefulWidget {
  const PetProfilePage({
    super.key,
    required this.pet,
    this.associatedPlan,
    this.storage = const PetStorageService(),
  });

  final PetModel pet;
  final PolicyPlan? associatedPlan;
  final PetStorageService storage;

  @override
  State<PetProfilePage> createState() => _PetProfilePageState();
}

class _PetProfilePageState extends State<PetProfilePage> {
  late PetModel _pet;

  @override
  void initState() {
    super.initState();
    _pet = widget.pet;
  }

  Future<void> _editPet() async {
    final updated = await Navigator.of(context).push<PetModel>(
      MaterialPageRoute<PetModel>(
        builder: (_) => PetFormPage(existingPet: _pet),
      ),
    );
    if (updated == null) return;

    await widget.storage.updatePet(updated);
    if (!mounted) return;
    setState(() => _pet = updated);
  }

  @override
  Widget build(BuildContext context) {
    final dob = '${_pet.dateOfBirth.day.toString().padLeft(2, '0')}/'
        '${_pet.dateOfBirth.month.toString().padLeft(2, '0')}/'
        '${_pet.dateOfBirth.year}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_pet);
        }
      },
      child: AppScaffold(
        title: _pet.name,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoCard(
              backgroundColor: AppColors.primaryLight,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.surface,
                    child: Icon(
                      _pet.species == 'Cat' ? Icons.cruelty_free : Icons.pets,
                      size: 32,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_pet.name, style: AppTypography.headlineMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${_pet.species} • ${_pet.breed}',
                          style: AppTypography.bodyMedium,
                        ),
                        Text(
                          '${Formatters.petAge(_pet.ageYears)} • ${_pet.gender} • ${_pet.weightKg.toStringAsFixed(1)} kg',
                          style: AppTypography.bodyMedium,
                        ),
                        Text('Born: $dob', style: AppTypography.bodyMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                    tooltip: 'Edit ${_pet.name}',
                    onPressed: _editPet,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Insurance & Associated Plans',
              icon: Icons.shield_outlined,
              content: widget.associatedPlan == null
                  ? 'No insurance plan linked to ${_pet.name} yet. Compare Plans to attach coverage.'
                  : '${widget.associatedPlan!.name} • ${Formatters.currency(widget.associatedPlan!.monthlyPrice)}/mo',
            ),
            const SizedBox(height: AppSpacing.sm),
            _SectionCard(
              title: 'Vaccination Records',
              icon: Icons.vaccines_outlined,
              content:
                  'No vaccination records added for ${_pet.name} yet.',
            ),
            const SizedBox(height: AppSpacing.sm),
            _SectionCard(
              title: 'Medical History',
              icon: Icons.medical_information_outlined,
              content:
                  'No medical history entries recorded for ${_pet.name} yet.',
            ),
            const SizedBox(height: AppSpacing.sm),
            _SectionCard(
              title: 'Health Documents',
              icon: Icons.folder_shared_outlined,
              content:
                  'No health documents uploaded for ${_pet.name} yet.',
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.content,
  });

  final String title;
  final IconData icon;
  final String content;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: AppTypography.titleMedium)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(content, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}
