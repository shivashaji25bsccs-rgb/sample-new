import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';
import '../services/pet_storage_service.dart';
import '../services/user_settings_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/info_card.dart';
import 'reminders_page.dart';
import 'terminology_guide_page.dart';

/// User profile, notification preferences, privacy info, data management, and help.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.settingsService = const UserSettingsService(),
    this.petStorage = const PetStorageService(),
  });

  final UserSettingsService settingsService;
  final PetStorageService petStorage;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfileModel _profile = UserProfileModel.initial;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await widget.settingsService.load();
    if (!mounted) return;
    setState(() {
      _profile = loaded;
      _loading = false;
    });
  }

  Future<void> _updateProfile(UserProfileModel updated) async {
    await widget.settingsService.save(updated);
    if (!mounted) return;
    setState(() => _profile = updated);
  }

  Future<void> _editProfileDialog() async {
    final nameCtrl = TextEditingController(text: _profile.name);
    final emailCtrl = TextEditingController(text: _profile.email);
    final phoneCtrl = TextEditingController(text: _profile.phone);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await _updateProfile(
        _profile.copyWith(
          name: nameCtrl.text.trim().isEmpty
              ? _profile.name
              : nameCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          phone: phoneCtrl.text.trim(),
        ),
      );
    }

    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _confirmClearPets() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear saved pets?'),
        content: const Text(
          'This removes all locally saved pet profiles from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Clear',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.petStorage.savePets([]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved pet profiles cleared from device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Profile & Settings', style: AppTypography.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Your details and preferences are saved locally on this device.',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        InfoCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryLight,
                child: const Icon(Icons.person_outline, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_profile.name, style: AppTypography.titleMedium),
                    Text(
                      _profile.email.isEmpty ? 'No email added' : _profile.email,
                      style: AppTypography.bodyMedium,
                    ),
                    Text(
                      _profile.phone.isEmpty
                          ? 'No phone number added'
                          : _profile.phone,
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                tooltip: 'Edit Profile',
                onPressed: _editProfileDialog,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notification Preferences',
                  style: AppTypography.titleMedium),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Claim Status Updates'),
                value: _profile.claimNotifications,
                onChanged: (v) =>
                    _updateProfile(_profile.copyWith(claimNotifications: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Health & Vaccination Reminders'),
                value: _profile.reminderAlerts,
                onChanged: (v) =>
                    _updateProfile(_profile.copyWith(reminderAlerts: v)),
              ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RemindersPage(),
                  ),
                ),
                icon: const Icon(Icons.alarm_outlined, size: 18),
                label: const Text('Manage Reminders'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Saved Pets & Local Data',
                  style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'All profiles and settings are stored only on this device and are not synced to any server.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton.icon(
                onPressed: _confirmClearPets,
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                label: const Text(
                  'Clear Saved Pets',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        InfoCard(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Privacy Information', style: AppTypography.titleMedium),
              SizedBox(height: AppSpacing.xs),
              Text(
                'PawCover does not collect personal data or transmit records to external servers. Everything stays locally on your Android device.',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Help & App Info', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              const Text('Application Version: 1.0.0',
                  style: AppTypography.bodyMedium),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Need help? Use the My Pets tab to add or update pet records and Compare Plans to review coverage options.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TerminologyGuidePage(),
                  ),
                ),
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('Insurance Terminology Guide'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
