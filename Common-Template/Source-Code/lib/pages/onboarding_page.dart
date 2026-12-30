import 'package:flutter/material.dart';
import '../services/onboarding_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/primary_button.dart';
import 'home_page.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

/// Three-slide onboarding flow for first-time PawCover users.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    this.onboardingService = const OnboardingService(),
  });

  final OnboardingService onboardingService;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icon: Icons.shield_outlined,
      title: 'Compare Insurance Plans',
      description:
          'Easily compare pet coverage tiers, annual limits, and monthly pricing side by side.',
    ),
    _OnboardingSlide(
      icon: Icons.folder_shared_outlined,
      title: 'Organise Pet Health Documents',
      description:
          'Keep vaccination records, vet notes, and policy documents neatly in one place.',
    ),
    _OnboardingSlide(
      icon: Icons.receipt_long_outlined,
      title: 'Track Claims Effortlessly',
      description:
          'Submit vet invoices in seconds and follow every reimbursement step in real time.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await widget.onboardingService.markCompleted();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomePage()),
    );
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(AppRadii.xl),
                            ),
                            child: Icon(
                              slide.icon,
                              size: 48,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: AppTypography.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            slide.description,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyMedium,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    width: active ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: isLast ? 'Get Started' : 'Next',
                onPressed: _nextPage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
