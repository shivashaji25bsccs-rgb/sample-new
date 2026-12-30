import 'package:flutter/material.dart';
import '../models/claim_model.dart';
import '../models/health_document_model.dart';
import '../models/pet_model.dart';
import '../models/saved_policy_model.dart';
import '../services/document_storage_service.dart';
import '../services/pet_storage_service.dart';
import '../services/saved_plan_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';

/// Multi-step Create Insurance Claim form with validation and review screen.
class CreateClaimPage extends StatefulWidget {
  const CreateClaimPage({super.key});

  @override
  State<CreateClaimPage> createState() => _CreateClaimPageState();
}

class _CreateClaimPageState extends State<CreateClaimPage> {
  final _formKey = GlobalKey<FormState>();
  final _clinicController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _referenceController = TextEditingController();

  List<PetModel> _pets = [];
  List<SavedPolicyModel> _policies = [];
  List<HealthDocumentModel> _docs = [];
  bool _loading = true;
  bool _reviewMode = false;

  String? _selectedPetId;
  String? _selectedPlanName;
  DateTime _treatmentDate = DateTime.now();
  final List<String> _attachedDocIds = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _clinicController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final pets = await const PetStorageService().loadPets();
    final policies = await const SavedPlanStorageService().loadPolicies();
    final docs = await const DocumentStorageService().loadDocuments();
    if (!mounted) return;
    setState(() {
      _pets = pets;
      _policies = policies;
      _docs = docs;
      if (pets.isNotEmpty) {
        _selectedPetId = pets.first.id;
        final matching =
            policies.where((p) => p.petId == pets.first.id).toList();
        _selectedPlanName =
            matching.isNotEmpty ? matching.first.planName : 'Unassigned Plan';
      }
      _loading = false;
    });
  }

  PetModel? get _selectedPet {
    if (_selectedPetId == null) return null;
    try {
      return _pets.firstWhere((p) => p.id == _selectedPetId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _treatmentDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 2)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _treatmentDate = picked);
  }

  void _goToReview() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedPet == null) return;
    setState(() => _reviewMode = true);
  }

  void _saveClaim() {
    final pet = _selectedPet;
    if (pet == null) return;
    final claim = ClaimModel(
      id: 'clm-${DateTime.now().millisecondsSinceEpoch}',
      petId: pet.id,
      petName: pet.name,
      planName: _selectedPlanName ?? 'Unassigned Plan',
      treatmentDate: _treatmentDate,
      vetClinic: _clinicController.text.trim(),
      claimedAmount: double.parse(_amountController.text.trim()),
      description: _descriptionController.text.trim(),
      referenceNumber: _referenceController.text.trim(),
      attachedDocumentIds: List<String>.from(_attachedDocIds),
      createdAt: DateTime.now(),
    );
    Navigator.of(context).pop(claim);
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = '${_treatmentDate.day.toString().padLeft(2, '0')}/'
        '${_treatmentDate.month.toString().padLeft(2, '0')}/'
        '${_treatmentDate.year}';

    return AppScaffold(
      title: _reviewMode ? 'Review Claim' : 'Create Claim',
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pets.isEmpty
              ? InfoCard(
                  backgroundColor: AppColors.secondaryLight,
                  child: const Text(
                    'Please add a pet in My Pets before creating an insurance claim.',
                    style: AppTypography.bodyMedium,
                  ),
                )
              : _reviewMode
                  ? _buildReview(dateLabel)
                  : _buildForm(dateLabel),
    );
  }

  Widget _buildForm(String dateLabel) {
    final petDocs = _docs.where((d) => d.petId == _selectedPetId).toList();
    final petPolicies =
        _policies.where((p) => p.petId == _selectedPetId).toList();
    final planOptions = <String>{
      if (petPolicies.isNotEmpty) ...petPolicies.map((p) => p.planName),
      'Unassigned Plan',
    }.toList();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedPetId,
            decoration: const InputDecoration(labelText: 'Registered Pet'),
            items: [
              for (final pet in _pets)
                DropdownMenuItem(value: pet.id, child: Text(pet.name)),
            ],
            onChanged: (v) {
              setState(() {
                _selectedPetId = v;
                _attachedDocIds.clear();
                final match = _policies.where((p) => p.petId == v).toList();
                _selectedPlanName = match.isNotEmpty
                    ? match.first.planName
                    : 'Unassigned Plan';
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: planOptions.contains(_selectedPlanName)
                ? _selectedPlanName
                : planOptions.first,
            decoration: const InputDecoration(labelText: 'Associated Plan'),
            items: [
              for (final name in planOptions)
                DropdownMenuItem(value: name, child: Text(name)),
            ],
            onChanged: (v) => setState(() => _selectedPlanName = v),
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: _pickDate,
            borderRadius: AppRadii.input,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Treatment Date',
                suffixIcon: Icon(Icons.calendar_today_outlined),
              ),
              child: Text(dateLabel, style: AppTypography.bodyLarge),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _clinicController,
            decoration: const InputDecoration(labelText: 'Veterinary Clinic'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter the veterinary clinic name.'
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _amountController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Claimed Amount (\$)'),
            validator: (v) {
              final parsed = double.tryParse(v?.trim() ?? '');
              if (parsed == null || parsed <= 0) {
                return 'Enter a valid amount greater than 0.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _referenceController,
            decoration:
                const InputDecoration(labelText: 'Claim Reference Number'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter a claim reference number.'
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration:
                const InputDecoration(labelText: 'Treatment Description'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Describe the treatment or diagnosis.'
                : null,
          ),
          if (petDocs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Text('Attach Supporting Documents',
                style: AppTypography.titleMedium),
            for (final doc in petDocs)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(doc.title),
                subtitle: Text(doc.category),
                value: _attachedDocIds.contains(doc.id),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _attachedDocIds.add(doc.id);
                    } else {
                      _attachedDocIds.remove(doc.id);
                    }
                  });
                },
              ),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(label: 'Review Claim', onPressed: _goToReview),
        ],
      ),
    );
  }

  Widget _buildReview(String dateLabel) {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoCard(
          backgroundColor: AppColors.primaryLight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Please confirm your claim details:',
                  style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Text('Pet: ${_selectedPet?.name ?? ''}',
                  style: AppTypography.bodyMedium),
              Text('Plan: ${_selectedPlanName ?? 'Unassigned Plan'}',
                  style: AppTypography.bodyMedium),
              Text('Treatment Date: $dateLabel',
                  style: AppTypography.bodyMedium),
              Text('Clinic: ${_clinicController.text.trim()}',
                  style: AppTypography.bodyMedium),
              Text('Claimed Amount: ${Formatters.currency(amount)}',
                  style: AppTypography.bodyMedium),
              Text('Reference: ${_referenceController.text.trim()}',
                  style: AppTypography.bodyMedium),
              Text('Description: ${_descriptionController.text.trim()}',
                  style: AppTypography.bodyMedium),
              Text('Attached Documents: ${_attachedDocIds.length}',
                  style: AppTypography.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(label: 'Save Claim Locally', onPressed: _saveClaim),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _reviewMode = false),
            child: const Text('Back to Edit'),
          ),
        ),
      ],
    );
  }
}
