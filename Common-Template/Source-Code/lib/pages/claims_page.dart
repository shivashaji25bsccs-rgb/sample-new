import 'package:flutter/material.dart';
import '../models/claim_model.dart';
import '../services/claim_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';
import 'create_claim_page.dart';
import 'documents_page.dart';

/// Displays locally saved PawCover claims and shortcuts to create claims or manage documents.
class ClaimsPage extends StatefulWidget {
  const ClaimsPage({
    super.key,
    this.storage = const ClaimStorageService(),
  });

  final ClaimStorageService storage;

  @override
  State<ClaimsPage> createState() => _ClaimsPageState();
}

class _ClaimsPageState extends State<ClaimsPage> {
  List<ClaimModel> _claims = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final claims = await widget.storage.loadClaims();
    if (!mounted) return;
    setState(() {
      _claims = claims;
      _loading = false;
    });
  }

  Future<void> _createClaim() async {
    final created = await Navigator.of(context).push<ClaimModel>(
      MaterialPageRoute<ClaimModel>(builder: (_) => const CreateClaimPage()),
    );
    if (created == null) return;
    final updated = await widget.storage.addClaim(created);
    if (!mounted) return;
    setState(() => _claims = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Claims', style: AppTypography.headlineMedium),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const DocumentsPage()),
              ),
              icon: const Icon(Icons.folder_outlined, size: 18),
              label: const Text('Documents'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Track reimbursements and save vet claim records locally.',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_claims.isEmpty)
          InfoCard(
            backgroundColor: AppColors.secondaryLight,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No active claims', style: AppTypography.titleMedium),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'When you create a claim, its details will appear here.',
                  style: AppTypography.bodyMedium,
                ),
              ],
            ),
          )
        else
          for (final claim in _claims) ...[
            InfoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(claim.petName, style: AppTypography.titleMedium),
                      Text(
                        Formatters.currency(claim.claimedAmount),
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${claim.vetClinic} • Ref: ${claim.referenceNumber}',
                    style: AppTypography.bodyMedium,
                  ),
                  Text(
                    'Status: ${claim.status} • Plan: ${claim.planName}',
                    style: AppTypography.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: 'Start a New Claim',
          onPressed: _createClaim,
        ),
      ],
    );
  }
}
