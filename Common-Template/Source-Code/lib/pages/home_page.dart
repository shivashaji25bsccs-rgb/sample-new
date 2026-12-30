import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/info_card.dart';
import '../widgets/primary_button.dart';
import 'claims_page.dart';
import 'dashboard_page.dart';
import 'pets_page.dart';
import 'plans_page.dart';
import 'profile_page.dart';

/// Main 5-section navigation shell for PawCover with Android back-button support.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const List<String> _sectionTitles = [
    AppTheme.appName,
    'Compare Plans',
    'My Pets',
    'Claims',
    'Profile',
  ];

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardPage(
        onComparePlans: () => _selectTab(1),
        onAddPet: () => _selectTab(2),
        onUploadVetBill: () => _selectTab(3),
        onTrackClaim: () => _selectTab(3),
      ),
      const PlansPage(),
      const PetsPage(),
      const ClaimsPage(),
      const ProfilePage(),
    ];

    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedIndex != 0) {
          _selectTab(0);
        }
      },
      child: AppScaffold(
        title: _sectionTitles[_selectedIndex],
        body: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primaryLight,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield, color: AppColors.primary),
              label: 'Compare Plans',
            ),
            NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets, color: AppColors.primary),
              label: 'My Pets',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: AppColors.primary),
              label: 'Claims',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.onExplorePlans});

  final VoidCallback onExplorePlans;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoCard(
          backgroundColor: AppColors.primaryLight,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppTheme.appName, style: AppTypography.displayLarge),
              SizedBox(height: AppSpacing.xs),
              Text(AppTheme.tagline, style: AppTypography.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: 'Compare Coverage Plans',
          onPressed: onExplorePlans,
        ),
      ],
    );
  }
}
