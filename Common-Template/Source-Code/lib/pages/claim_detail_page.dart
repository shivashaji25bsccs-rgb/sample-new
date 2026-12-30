import 'package:flutter/material.dart';
import '../models/claim_model.dart';
import '../services/claim_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';

/// Detailed view of a claim with a visual status timeline and manual status updates.
class ClaimDetailPage extends StatefulWidget {
  const ClaimDetailPage({
    super.key,
    required this.claim,
    this.storage = const ClaimStorageService(),
  });

  final ClaimModel claim;
  final ClaimStorageService storage;

  @override
  State<ClaimDetailPage> createState() => _ClaimDetailPageState();
}

class _ClaimDetailPageState extends State<ClaimDetailPage> {
  late ClaimModel _claim;

  @override
  void initState() {
    super.initState();
    _claim = widget.claim;
  }

  Future<void> _updateStatus(String status) async {
    final updated = _claim.copyWith(status: status);
    await widget.storage.updateClaim(updated);
    if (!mounted) return;
    setState(() => _claim = updated);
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
            InfoCard(
              backgroundColor: AppColors.secondaryLight,
              child: const Text(
                'Claim statuses are manually recorded by you. PawCover does not connect directly to insurers for automatic status updates.',
                style: AppTypography.bodyMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_claim.petName, style: AppTypography.headlineMedium),
                  Text(
                    'Ref: ${_claim.referenceNumber} • Plan: ${_claim.planName}',
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Claimed Amount: ${Formatters.currency(_claim.claimedAmount)}',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  Text('Clinic: ${_claim.vetClinic}',
                      style: AppTypography.bodyMedium),
                  Text(
                    'Description: ${_claim.description}',
                    style: AppTypography.bodyMedium,
                  ),
                  Text(
                    'Attached Documents: ${_claim.attachedDocumentIds.length}',
                    style: AppTypography.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Status Timeline',
                      style: AppTypography.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  for (int i = 0; i < ClaimModel.statuses.length; i++) ...[
                    Row(
                      children: [
                        Icon(
                          i <= currentIdx
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: i <= currentIdx
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          ClaimModel.statuses[i],
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: i == currentIdx
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i <= currentIdx
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    if (i < ClaimModel.statuses.length - 1)
                      Padding(
                        padding: const EdgeInsets.only(left: 9),
                        child: Container(
                          width: 2,
                          height: 16,
                          color: i < currentIdx
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.md),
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
          ],
        ),
      ),
    );
  }
}
