import 'dart:io';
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

/// Veterinary document management screen with format validation,
/// real file verification, preview for images, and persistent storage.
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
          (doc.fileName ?? '').toLowerCase().contains(q) ||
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
          content: Text('Add a pet in My Pets before uploading documents.'),
        ),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final pathCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String category = HealthDocumentModel.categories.first;
    String petId = pets.first.id;
    String petName = pets.first.name;
    String? errorMessage;

    final created = await showDialog<HealthDocumentModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Health Document'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  controller: pathCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Local File Path (PDF, JPG, PNG, WEBP)',
                    prefixIcon: Icon(Icons.attach_file),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Notes (Optional)'),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                final path = pathCtrl.text.trim();
                if (title.isEmpty) {
                  setDialogState(() => errorMessage = 'Enter a document title.');
                  return;
                }
                if (path.isEmpty) {
                  setDialogState(() => errorMessage =
                      'Provide a valid local file path. Simulated uploads are not supported.');
                  return;
                }
                final file = File(path);
                if (!await file.exists()) {
                  setDialogState(() => errorMessage =
                      'File not found on device. Select an existing file.');
                  return;
                }
                final name = path.split(Platform.pathSeparator).last;
                final dotIdx = name.lastIndexOf('.');
                final ext = dotIdx >= 0 ? name.substring(dotIdx + 1) : '';
                if (!HealthDocumentModel.isSupportedExtension(ext)) {
                  setDialogState(() => errorMessage =
                      'Unsupported format. Allowed: PDF, JPG, JPEG, PNG, WEBP.');
                  return;
                }
                final size = await file.length();
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop(
                  HealthDocumentModel(
                    id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
                    title: title,
                    category: category,
                    petId: petId,
                    petName: petName,
                    date: DateTime.now(),
                    notes: notesCtrl.text.trim(),
                    filePath: path,
                    fileName: name,
                    fileExtension: ext.toLowerCase(),
                    fileSizeBytes: size,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (created != null) {
      final updated = await widget.storage.addDocument(created);
      if (mounted) setState(() => _docs = updated);
    }

    titleCtrl.dispose();
    pathCtrl.dispose();
    notesCtrl.dispose();
  }

  void _previewDocument(HealthDocumentModel doc) {
    final path = doc.filePath;
    if (path == null || !File(path).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File is no longer available on device.')),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(doc.fileName ?? doc.title),
        content: doc.isImage
            ? Image.file(File(path), fit: BoxFit.contain)
            : Text(
                'PDF preview requires a native PDF viewer plugin.\n\n'
                'File: ${doc.fileName}\nSize: ${doc.formattedSize}',
                style: AppTypography.bodyMedium,
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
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
          InfoCard(
            backgroundColor: AppColors.secondaryLight,
            child: const Text(
              'Note: This project uses Flutter (not Capacitor). Supported formats: PDF, JPG, JPEG, PNG, WEBP. '
              'Native Android file-picker integration requires adding file_picker to pubspec.yaml once Flutter is available.',
              style: AppTypography.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search documents by title, file, pet, or notes...',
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
              child: const Text(
                'No health documents uploaded yet. Add a PDF or image file below.',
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
                      child: Icon(
                        doc.isImage
                            ? Icons.image_outlined
                            : Icons.picture_as_pdf_outlined,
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
                          if (doc.fileName != null)
                            Text(
                              '${doc.fileName} (${(doc.fileExtension ?? '').toUpperCase()}, ${doc.formattedSize})',
                              style: AppTypography.bodyMedium,
                            ),
                          Text(
                            'Uploaded: ${doc.date.day.toString().padLeft(2, '0')}/'
                            '${doc.date.month.toString().padLeft(2, '0')}/'
                            '${doc.date.year}',
                            style: AppTypography.bodyMedium,
                          ),
                          if (doc.notes.isNotEmpty)
                            Text(doc.notes, style: AppTypography.bodyMedium),
                        ],
                      ),
                    ),
                    if (doc.filePath != null)
                      IconButton(
                        icon: const Icon(Icons.visibility_outlined),
                        tooltip: 'Preview ${doc.title}',
                        onPressed: () => _previewDocument(doc),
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
