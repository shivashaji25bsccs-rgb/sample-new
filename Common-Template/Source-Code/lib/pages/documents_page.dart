import 'package:flutter/material.dart';
import '../models/health_document_model.dart';
import '../services/document_storage_service.dart';
import '../services/pet_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';

/// Veterinary document management screen with search, category filter, and local storage.
class DocumentsPage extends StatefulWidget {
  const DocumentsPage({
    super.key,
    this.storage = const DocumentStorageService(),
    this.petStorage = const PetStorageService(),
  });

  final DocumentStorageService storage;
  final PetStorageService petStorage;

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<HealthDocumentModel> _docs = [];
  String _categoryFilter = 'All';
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final docs = await widget.storage.loadDocuments();
    if (!mounted) return;
    setState(() {
      _docs = docs;
      _loading = false;
    });
  }

  List<HealthDocumentModel> get _filteredDocs {
    final q = _query.trim().toLowerCase();
    return _docs.where((doc) {
      final matchesCategory =
          _categoryFilter == 'All' || doc.category == _categoryFilter;
      final matchesQuery = q.isEmpty ||
          doc.title.toLowerCase().contains(q) ||
          doc.petName.toLowerCase().contains(q) ||
          doc.notes.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> _addDocumentDialog() async {
    final pets = await widget.petStorage.loadPets();
    if (!mounted) return;
    if (pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a pet in My Pets before adding documents.'),
        ),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String category = HealthDocumentModel.categories.first;
    String petId = pets.first.id;
    String petName = pets.first.name;
    DateTime docDate = DateTime.now();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Health Document'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Document Title'),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in HealthDocumentModel.categories)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => category = v ?? category),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: petId,
                  decoration: const InputDecoration(labelText: 'Pet'),
                  items: [
                    for (final p in pets)
                      DropdownMenuItem(value: p.id, child: Text(p.name)),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    final match = pets.firstWhere((p) => p.id == v);
                    setDialogState(() {
                      petId = match.id;
                      petName = match.name;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Notes (Optional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      final doc = HealthDocumentModel(
        id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
        title: titleCtrl.text.trim(),
        category: category,
        petId: petId,
        petName: petName,
        date: docDate,
        notes: notesCtrl.text.trim(),
      );
      final updated = await widget.storage.addDocument(doc);
      if (mounted) setState(() => _docs = updated);
    }

    titleCtrl.dispose();
    notesCtrl.dispose();
  }

  Future<void> _deleteDocument(String id) async {
    final updated = await widget.storage.deleteDocument(id);
    if (!mounted) return;
    setState(() => _docs = updated);
  }

  @override
  Widget build(BuildContext context) {
    final docs = _filteredDocs;

    return AppScaffold(
      title: 'Health Documents',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Organise vet bills, prescriptions, vaccination certificates, medical reports, and treatment records.',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search documents by title, pet, or notes...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in ['All', ...HealthDocumentModel.categories])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _categoryFilter == cat,
                      selectedColor: AppColors.primaryLight,
                      onSelected: (_) => setState(() => _categoryFilter = cat),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (docs.isEmpty)
            InfoCard(
              backgroundColor: AppColors.secondaryLight,
              child: const Text(
                'No health documents found. Add a document below to start organising your pet\'s records.',
                style: AppTypography.bodyMedium,
              ),
            )
          else
            for (final doc in docs) ...[
              InfoCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doc.title, style: AppTypography.titleMedium),
                          Text(
                            '${doc.category} • ${doc.petName}',
                            style: AppTypography.bodyMedium,
                          ),
                          Text(
                            '${doc.date.day.toString().padLeft(2, '0')}/'
                            '${doc.date.month.toString().padLeft(2, '0')}/'
                            '${doc.date.year}',
                            style: AppTypography.bodyMedium,
                          ),
                          if (doc.notes.isNotEmpty)
                            Text(doc.notes, style: AppTypography.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error),
                      tooltip: 'Delete ${doc.title}',
                      onPressed: () => _deleteDocument(doc.id),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Add Health Document',
            onPressed: _addDocumentDialog,
          ),
        ],
      ),
    );
  }
}
