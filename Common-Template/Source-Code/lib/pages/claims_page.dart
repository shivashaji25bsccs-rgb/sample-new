import 'package:flutter/material.dart';
import '../models/claim_model.dart';
import '../services/claim_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';
import 'claim_detail_page.dart';
import 'create_claim_page.dart';
import 'documents_page.dart';

/// Claims dashboard displaying all saved claims with status filtering and detail timeline.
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
  String _statusFilter = 'All';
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

  List<ClaimModel> get _filteredClaims {
    if (_statusFilter == 'All') return _claims;
    return _claims.where((c) => c.status == _statusFilter).toList();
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
    final filtered = _filteredClaims;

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
        InfoCard(
          backgroundColor: AppColors.secondaryLight,
          child: const Text(
            'Statuses are manually recorded locally unless connected to an insurer integration.',
            style: AppTypography.bodyMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final status in ['All', ...ClaimModel.statuses])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text(status),
                    selected: _statusFilter == status,
                    selectedColor: AppColors.primaryLight,
                    onSelected: (_) => setState(() => _statusFilter = status),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (filtered.isEmpty)
          InfoCard(
            child: const Text(
              'No claims match the selected status filter.',
              style: AppTypography.bodyMedium,
            ),
          )
        else
          for (final claim in filtered) ...[
            InkWell(
              borderRadius: AppRadii.card,
              onTap: () async {
                await Navigator.of(context).push<ClaimModel>(
                  MaterialPageRoute<ClaimModel>(
                    builder: (_) => ClaimDetailPage(
                      claim: claim,
                      storage: widget.storage,
                    ),
                  ),
                );
                await _load();
              },
              child: InfoCard(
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
                      'Ref: ${claim.referenceNumber} • ${claim.planName}',
                      style: AppTypography.bodyMedium,
                    ),
                    Text(
                      'Submitted: ${claim.createdAt.day.toString().padLeft(2, '0')}/'
                      '${claim.createdAt.month.toString().padLeft(2, '0')}/'
                      '${claim.createdAt.year} • Status: ${claim.status}',
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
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
