import 'package:flutter/material.dart';
import '../models/pet_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/primary_button.dart';

/// Form page to register a new pet or edit an existing PawCover pet profile.
class PetFormPage extends StatefulWidget {
  const PetFormPage({super.key, this.existingPet});

  final PetModel? existingPet;

  @override
  State<PetFormPage> createState() => _PetFormPageState();
}

class _PetFormPageState extends State<PetFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late final TextEditingController _weightController;
  late final TextEditingController _photoController;

  late String _species;
  late String _gender;
  DateTime? _dateOfBirth;
  String? _dobError;

  bool get _isEditing => widget.existingPet != null;

  @override
  void initState() {
    super.initState();
    final pet = widget.existingPet;
    _nameController = TextEditingController(text: pet?.name ?? '');
    _breedController = TextEditingController(text: pet?.breed ?? '');
    _weightController = TextEditingController(
      text: pet != null ? pet.weightKg.toString() : '',
    );
    _photoController = TextEditingController(text: pet?.photoPath ?? '');
    _species = pet?.species ?? 'Dog';
    _gender = pet?.gender ?? 'Male';
    _dateOfBirth = pet?.dateOfBirth;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _photoController.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(now.year - 30),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dateOfBirth = picked;
        _dobError = null;
      });
    }
  }

  void _save() {
    final validForm = _formKey.currentState?.validate() ?? false;
    if (_dateOfBirth == null) {
      setState(() => _dobError = 'Please select your pet\'s date of birth.');
      return;
    }
    if (!validForm) return;

    final pet = PetModel(
      id: widget.existingPet?.id ??
          'pet-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      species: _species,
      breed: _breedController.text.trim(),
      dateOfBirth: _dateOfBirth!,
      gender: _gender,
      weightKg: double.parse(_weightController.text.trim()),
      photoPath: _photoController.text.trim().isEmpty
          ? null
          : _photoController.text.trim(),
    );

    Navigator.of(context).pop(pet);
  }

  @override
  Widget build(BuildContext context) {
    final dobLabel = _dateOfBirth == null
        ? 'Select date of birth'
        : '${_dateOfBirth!.day.toString().padLeft(2, '0')}/'
            '${_dateOfBirth!.month.toString().padLeft(2, '0')}/'
            '${_dateOfBirth!.year}';

    return AppScaffold(
      title: _isEditing ? 'Edit Pet' : 'Add Pet',
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Pet Name'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter your pet\'s name.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _species,
              decoration: const InputDecoration(labelText: 'Species'),
              items: const [
                DropdownMenuItem(value: 'Dog', child: Text('Dog')),
                DropdownMenuItem(value: 'Cat', child: Text('Cat')),
              ],
              onChanged: (v) => setState(() => _species = v ?? 'Dog'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _breedController,
              decoration: const InputDecoration(labelText: 'Breed'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter the breed.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              onTap: _pickDateOfBirth,
              borderRadius: AppRadii.input,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Date of Birth',
                  errorText: _dobError,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                child: Text(dobLabel, style: AppTypography.bodyLarge),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _gender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: const [
                DropdownMenuItem(value: 'Male', child: Text('Male')),
                DropdownMenuItem(value: 'Female', child: Text('Female')),
              ],
              onChanged: (v) => setState(() => _gender = v ?? 'Male'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              validator: (v) {
                final parsed = double.tryParse(v?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid weight greater than 0.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _photoController,
              decoration: const InputDecoration(
                labelText: 'Profile Photo Path or URL (Optional)',
                prefixIcon: Icon(Icons.photo_camera_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: _isEditing ? 'Save Changes' : 'Register Pet',
              onPressed: _save,
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
