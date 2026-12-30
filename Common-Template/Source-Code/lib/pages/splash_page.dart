import 'package:flutter/material.dart';
import '../services/onboarding_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'home_page.dart';
import 'onboarding_page.dart';

/// Initial splash screen displaying PawCover branding and routing by onboarding state.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.onboardingService = const OnboardingService(),
  });

  final OnboardingService onboardingService;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final completed = await widget.onboardingService.isCompleted();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => completed ? const HomePage() : const OnboardingPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // PawCover logo badge
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                  ),
                  child: const Icon(
                    Icons.pets,
                    size: 48,
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(AppTheme.appName, style: AppTypography.displayLarge),
                const SizedBox(height: AppSpacing.lg),
                // Friendly dog & cat illustration badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryLight,
                    borderRadius: AppRadii.card,
                    border: Border.fromBorderSide(AppBorders.subtle),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.pets, size: 36, color: AppColors.primary),
                      SizedBox(width: AppSpacing.md),
                      Icon(Icons.favorite, size: 22, color: AppColors.secondary),
                      SizedBox(width: AppSpacing.md),
                      Icon(Icons.cruelty_free, size: 36, color: AppColors.secondary),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Protecting Every Paw, Every Day',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
