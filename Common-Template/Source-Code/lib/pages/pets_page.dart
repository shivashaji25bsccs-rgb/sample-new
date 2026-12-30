import 'package:flutter/material.dart';
import '../models/pet_model.dart';
import '../services/pet_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';
import 'pet_form_page.dart';
import 'pet_profile_page.dart';

/// Displays and manages persistently stored PawCover pet profiles.
class PetsPage extends StatefulWidget {
  const PetsPage({
    super.key,
    this.storage = const PetStorageService(),
  });

  final PetStorageService storage;

  @override
  State<PetsPage> createState() => _PetsPageState();
}

class _PetsPageState extends State<PetsPage> {
  List<PetModel> _pets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _loadPets() async {
    final pets = await widget.storage.loadPets();
    if (!mounted) return;
    setState(() {
      _pets = pets;
      _loading = false;
    });
  }

  Future<void> _openForm([PetModel? existing]) async {
    final result = await Navigator.of(context).push<PetModel>(
      MaterialPageRoute<PetModel>(
        builder: (_) => PetFormPage(existingPet: existing),
      ),
    );
    if (result == null) return;

    final updated = existing == null
        ? await widget.storage.addPet(result)
        : await widget.storage.updatePet(result);
    if (!mounted) return;
    setState(() => _pets = updated);
  }

  Future<void> _confirmDelete(PetModel pet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${pet.name}?'),
        content: const Text(
          'This will remove the pet profile from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final updated = await widget.storage.deletePet(pet.id);
    if (!mounted) return;
    setState(() => _pets = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('My Pets', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Manage profiles for your insured dogs and cats.',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_pets.isEmpty)
          InfoCard(
            backgroundColor: AppColors.secondaryLight,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No pets registered yet', style: AppTypography.titleMedium),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Tap Add Pet below to create your first pet profile.',
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          )
        else
          for (final pet in _pets) ...[
            InkWell(
              borderRadius: AppRadii.card,
              onTap: () async {
                await Navigator.of(context).push<PetModel>(
                  MaterialPageRoute<PetModel>(
                    builder: (_) => PetProfilePage(
                      pet: pet,
                      storage: widget.storage,
                    ),
                  ),
                );
                await _loadPets();
              },
              child: InfoCard(
                backgroundColor: AppColors.surface,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.secondaryLight,
                      child: Icon(
                        pet.species == 'Cat' ? Icons.cruelty_free : Icons.pets,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pet.name, style: AppTypography.titleMedium),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${pet.species} • ${pet.breed} • ${Formatters.petAge(pet.ageYears)}',
                            style: AppTypography.bodyMedium,
                          ),
                          Text(
                            '${pet.gender} • ${pet.weightKg.toStringAsFixed(1)} kg',
                            style: AppTypography.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Edit ${pet.name}',
                      onPressed: () => _openForm(pet),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      tooltip: 'Delete ${pet.name}',
                      onPressed: () => _confirmDelete(pet),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: 'Add Pet',
          onPressed: () => _openForm(),
        ),
      ],
    );
  }
}
