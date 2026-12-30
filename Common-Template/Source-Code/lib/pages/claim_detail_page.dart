import 'package:flutter/material.dart';
import '../models/claim_model.dart';
import '../models/health_document_model.dart';
import '../services/claim_storage_service.dart';
import '../services/document_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';

/// Detailed claim view with editing, attachments, missing-document reminder,
/// status timeline, change history, and delete confirmation.
class ClaimDetailPage extends StatefulWidget {
  const ClaimDetailPage({
    super.key,
    required this.claim,
    this.storage = const ClaimStorageService(),
    this.documentStorage = const DocumentStorageService(),
  });

  final ClaimModel claim;
  final ClaimStorageService storage;
  final DocumentStorageService documentStorage;

  @override
  State<ClaimDetailPage> createState() => _ClaimDetailPageState();
}

class _ClaimDetailPageState extends State<ClaimDetailPage> {
  late ClaimModel _claim;
  List<HealthDocumentModel> _petDocs = [];

  @override
  void initState() {
    super.initState();
    _claim = widget.claim;
    _loadDocs();
  }

  Future<void> _loadDocs() async {
    final allDocs = await widget.documentStorage.loadDocuments();
    if (!mounted) return;
    setState(() {
      _petDocs = allDocs.where((d) => d.petId == _claim.petId).toList();
    });
  }

  String _timestamp() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  Future<void> _saveUpdate(ClaimModel updated, String logMessage) async {
    final withLog = updated.copyWith(
      changeHistory: [...updated.changeHistory, '${_timestamp()}: $logMessage'],
    );
    await widget.storage.updateClaim(withLog);
    if (!mounted) return;
    setState(() => _claim = withLog);
  }

  Future<void> _updateStatus(String status) async {
    if (status == _claim.status) return;
    await _saveUpdate(
      _claim.copyWith(status: status),
      'Status changed to $status',
    );
  }

  Future<void> _toggleAttachment(String docId, bool attached) async {
    final ids = List<String>.from(_claim.attachedDocumentIds);
    if (attached) {
      if (!ids.contains(docId)) ids.add(docId);
    } else {
      ids.remove(docId);
    }
    await _saveUpdate(
      _claim.copyWith(attachedDocumentIds: ids),
      attached ? 'Attached a supporting document' : 'Removed a document attachment',
    );
  }

  Future<void> _editDetailsDialog() async {
    final clinicCtrl = TextEditingController(text: _claim.vetClinic);
    final amountCtrl =
        TextEditingController(text: _claim.claimedAmount.toStringAsFixed(2));
    final refCtrl = TextEditingController(text: _claim.referenceNumber);
    final descCtrl = TextEditingController(text: _claim.description);
    final notesCtrl = TextEditingController(text: _claim.notes);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Claim Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: clinicCtrl,
                decoration: const InputDecoration(labelText: 'Vet Clinic'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Claimed Amount (\$)'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: refCtrl,
                decoration:
                    const InputDecoration(labelText: 'Claim Reference'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Notes'),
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
    );

    if (saved == true) {
      final parsedAmount =
          double.tryParse(amountCtrl.text.trim()) ?? _claim.claimedAmount;
      await _saveUpdate(
        _claim.copyWith(
          vetClinic: clinicCtrl.text.trim().isEmpty
              ? _claim.vetClinic
              : clinicCtrl.text.trim(),
          claimedAmount: parsedAmount > 0 ? parsedAmount : _claim.claimedAmount,
          referenceNumber: refCtrl.text.trim().isEmpty
              ? _claim.referenceNumber
              : refCtrl.text.trim(),
          description: descCtrl.text.trim(),
          notes: notesCtrl.text.trim(),
        ),
        'Updated claim details / notes',
      );
    }

    clinicCtrl.dispose();
    amountCtrl.dispose();
    refCtrl.dispose();
    descCtrl.dispose();
    notesCtrl.dispose();
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this claim?'),
        content: const Text(
          'This removes the claim record from this device. Attached health documents are kept in Documents.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.storage.deleteClaim(_claim.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentIdx = ClaimModel.statuses.indexOf(_claim.status);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_claim);
      },
      child: AppScaffold(
        title: 'Claim ${_claim.referenceNumber}',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_claim.attachedDocumentIds.isEmpty) ...[
              InfoCard(
                backgroundColor: AppColors.secondaryLight,
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_outlined,
                        color: AppColors.warning),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Missing document reminder: Attach a vet bill or supporting document to keep this claim complete.',
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(_claim.petName,
                            style: AppTypography.headlineMedium),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: AppColors.primary),
                        tooltip: 'Edit claim details',
                        onPressed: _editDetailsDialog,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.error),
                        tooltip: 'Delete claim',
                        onPressed: _confirmDelete,
                      ),
                    ],
                  ),
                  Text(
                    'Ref: ${_claim.referenceNumber} • Plan: ${_claim.planName}',
                    style: AppTypography.bodyMedium,
                  ),
                  Text(
                    'Claimed Amount: ${Formatters.currency(_claim.claimedAmount)}',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  Text('Clinic: ${_claim.vetClinic}',
                      style: AppTypography.bodyMedium),
                  Text('Description: ${_claim.description}',
                      style: AppTypography.bodyMedium),
                  if (_claim.notes.isNotEmpty)
                    Text('Notes: ${_claim.notes}',
                        style: AppTypography.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Status Timeline',
                      style: AppTypography.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  for (int i = 0; i < ClaimModel.statuses.length; i++) ...[
                    Row(
                      children: [
                        Icon(
                          i <= currentIdx
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: i <= currentIdx
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(ClaimModel.statuses[i],
                            style: AppTypography.bodyMedium),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: ClaimModel.statuses.contains(_claim.status)
                        ? _claim.status
                        : 'Draft',
                    decoration: const InputDecoration(
                      labelText: 'Update Status Manually',
                    ),
                    items: [
                      for (final s in ClaimModel.statuses)
                        DropdownMenuItem(value: s, child: Text(s)),
                    ],
                    onChanged: (v) {
                      if (v != null) _updateStatus(v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Document Attachments',
                      style: AppTypography.titleMedium),
                  if (_petDocs.isEmpty)
                    const Text(
                      'No health documents found for this pet. Add documents in Claims → Documents.',
                      style: AppTypography.bodyMedium,
                    )
                  else
                    for (final doc in _petDocs)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(doc.title),
                        subtitle: Text(doc.category),
                        value: _claim.attachedDocumentIds.contains(doc.id),
                        onChanged: (checked) =>
                            _toggleAttachment(doc.id, checked == true),
                      ),
                ],
              ),
            ),
            if (_claim.changeHistory.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoCard(
                backgroundColor: AppColors.surfaceVariant,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Change History',
                        style: AppTypography.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    for (final entry in _claim.changeHistory)
                      Text('• $entry', style: AppTypography.bodyMedium),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
