import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/app_preferences_service.dart';
import '../../core/services/haptics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_brand_logo.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';

class OnboardingItem {
  final String title;
  final String subtitle;
  final String badgeText;
  final IconData icon;
  final String illustrationUrl;

  const OnboardingItem({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.icon,
    required this.illustrationUrl,
  });
}

/// 3-Card Cinematic Onboarding Walkthrough for KSCOS (Black & Gold Luxe)
class OnboardingScreen extends ConsumerStatefulWidget {
  final VoidCallback? onComplete;

  const OnboardingScreen({super.key, this.onComplete});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingItem> _pages = const [
    OnboardingItem(
      title: 'Campus Dining Redefined',
      subtitle: 'Order hot South & North Indian meals, crispy dosas, and parottas from Main Food Court & B Block without waiting in lines.',
      badgeText: 'INSTANT STALLS',
      icon: Icons.restaurant_menu_rounded,
      illustrationUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800&q=80',
    ),
    OnboardingItem(
      title: 'Zero-Wait Printing Wizard',
      subtitle: 'Upload assignments, lab record sheets, and project reports with custom GSM, back-to-back, and spiral binding options.',
      badgeText: 'XEROX & DIGITAL PRINT',
      icon: Icons.print_rounded,
      illustrationUrl: 'https://images.unsplash.com/photo-1568667256549-094345857637?w=800&q=80',
    ),
    OnboardingItem(
      title: 'Skip The Queue With QR Pass',
      subtitle: 'Get your encrypted pickup token or have student delivery partners bring food directly to your department block.',
      badgeText: 'SECURE QR PICKUP',
      icon: Icons.qr_code_scanner_rounded,
      illustrationUrl: 'https://images.unsplash.com/photo-1526367790999-0150786686a2?w=800&q=80',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() async {
    HapticsService.successBurst();
    await ref.read(appPreferencesServiceProvider).setOnboardingCompleted(true);
    if (!mounted) return;
    if (widget.onComplete != null) {
      widget.onComplete!();
    } else {
      context.go(AppRoutes.studentHome);
    }
  }

  void _nextPage() {
    HapticsService.lightImpact();
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Bar: Mini Brand Logo + Skip Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Hero(
                    tag: 'kscos_brand_logo_hero',
                    child: KscosBrandLogo(
                      size: 32,
                      showTagline: false,
                      showKiotBadge: false,
                    ),
                  ),
                  TextButton(
                    onPressed: _finishOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.goldChampagne,
                    ),
                    child: const Text(
                      'SKIP',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppColors.goldChampagne,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Middle PageView with Parallax / Depth Card
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                  HapticsService.selectionClick();
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final item = _pages[index];

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Machined Hero Visual Card
                        LuxeCard(
                          borderRadius: 24.0,
                          padding: const EdgeInsets.all(28.0),
                          backgroundColor: AppColors.charcoalElevated,
                          borderColor: AppColors.goldPrimary.withValues(
                            alpha: 0.35,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Glowing Icon Badge
                              Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  gradient: AppColors.goldButtonGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.goldPrimary.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 40,
                                  color: const Color(0xFF141208),
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Category Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.goldPrimary.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.4,
                                    ),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  item.badgeText,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                    color: AppColors.goldChampagne,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Title in Serif
                              Text(
                                item.title,
                                textAlign: TextAlign.center,
                                style: AppTypography.displaySerifMedium
                                    .copyWith(
                                      fontSize: 24,
                                      color: AppColors.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 12),

                              // Subtitle
                              Text(
                                item.subtitle,
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // 3. Bottom Controls: Indicator Dots & Luxe Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final isSelected = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isSelected ? 28 : 8,
                        height: 7,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.goldPrimary
                              : AppColors.surfaceBorder,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Next / Get Started Button
                  LuxeButton(
                    label: isLastPage ? 'GET STARTED' : 'CONTINUE',
                    icon: isLastPage ? Icons.arrow_forward_rounded : null,
                    onPressed: _nextPage,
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
