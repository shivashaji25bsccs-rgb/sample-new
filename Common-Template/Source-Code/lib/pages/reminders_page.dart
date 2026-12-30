import 'package:flutter/material.dart';
import '../models/reminder_model.dart';
import '../services/reminder_storage_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';

/// PawCover reminders screen for vaccinations, renewals, documents, and claims.
/// Provides an in-app reminder fallback when OS notification permission is unavailable.
class RemindersPage extends StatefulWidget {
  const RemindersPage({
    super.key,
    this.storage = const ReminderStorageService(),
  });

  final ReminderStorageService storage;

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  List<ReminderModel> _reminders = [];
  String _categoryFilter = 'All';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await widget.storage.loadReminders();
    if (!mounted) return;
    setState(() {
      _reminders = list;
      _loading = false;
    });
  }

  List<ReminderModel> get _filtered {
    if (_categoryFilter == 'All') return _reminders;
    return _reminders.where((r) => r.category == _categoryFilter).toList();
  }

  Future<void> _openEditor([ReminderModel? existing]) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final petCtrl = TextEditingController(text: existing?.petName ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String category = existing?.category ?? ReminderModel.categories.first;
    DateTime dueDate =
        existing?.dueDate ?? DateTime.now().add(const Duration(days: 7));

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'New Reminder' : 'Edit Reminder'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in ReminderModel.categories)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => category = v ?? category),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: petCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Pet Name (Optional)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: dueDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                    );
                    if (picked != null) {
                      setDialogState(() => dueDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Due Date',
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      '${dueDate.day.toString().padLeft(2, '0')}/'
                      '${dueDate.month.toString().padLeft(2, '0')}/'
                      '${dueDate.year}',
                    ),
                  ),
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
      final reminder = ReminderModel(
        id: existing?.id ?? 'rem-${DateTime.now().millisecondsSinceEpoch}',
        title: titleCtrl.text.trim(),
        category: category,
        dueDate: dueDate,
        petName: petCtrl.text.trim(),
        notes: notesCtrl.text.trim(),
        isCompleted: existing?.isCompleted ?? false,
      );
      final updated = await widget.storage.upsertReminder(reminder);
      if (mounted) setState(() => _reminders = updated);
    }

    titleCtrl.dispose();
    petCtrl.dispose();
    notesCtrl.dispose();
  }

  Future<void> _toggleDone(ReminderModel r) async {
    final updated = await widget.storage.upsertReminder(
      r.copyWith(isCompleted: !r.isCompleted),
    );
    if (!mounted) return;
    setState(() => _reminders = updated);
  }

  Future<void> _delete(String id) async {
    final updated = await widget.storage.deleteReminder(id);
    if (!mounted) return;
    setState(() => _reminders = updated);
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return AppScaffold(
      title: 'Reminders',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoCard(
            backgroundColor: AppColors.secondaryLight,
            child: const Text(
              'In-app reminder fallback active. OS push/local notifications require native Android notification permissions (POST_NOTIFICATIONS) once a Flutter notification plugin is added.',
              style: AppTypography.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in ['All', ...ReminderModel.categories])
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
          else if (items.isEmpty)
            InfoCard(
              child: const Text(
                'No reminders yet. Add one below to track vaccinations, renewals, or claims.',
                style: AppTypography.bodyMedium,
              ),
            )
          else
            for (final r in items) ...[
              InfoCard(
                child: Row(
                  children: [
                    Checkbox(
                      value: r.isCompleted,
                      onChanged: (_) => _toggleDone(r),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, style: AppTypography.titleMedium),
                          Text(
                            '${r.category}'
                            '${r.petName.isNotEmpty ? ' • ${r.petName}' : ''} • '
                            'Due ${r.dueDate.day.toString().padLeft(2, '0')}/'
                            '${r.dueDate.month.toString().padLeft(2, '0')}/'
                            '${r.dueDate.year}',
                            style: AppTypography.bodyMedium,
                          ),
                          if (r.notes.isNotEmpty)
                            Text(r.notes, style: AppTypography.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Edit reminder',
                      onPressed: () => _openEditor(r),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error),
                      tooltip: 'Delete reminder',
                      onPressed: () => _delete(r.id),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Add Reminder',
            onPressed: () => _openEditor(),
          ),
        ],
      ),
    );
  }
}
