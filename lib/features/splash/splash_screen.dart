import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion/motion_tier.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/kscos_brand_logo.dart';

/// Short branded KSCOS handoff from the native launch screen to the app.
class SplashScreen extends ConsumerStatefulWidget {
  final VoidCallback? onAnimationComplete;

  const SplashScreen({super.key, this.onAnimationComplete});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // Staggered Animations
  late final Animation<double> _bgGlowAnimation;
  late final Animation<double> _crownScaleAnimation;
  late final Animation<double> _crownFadeAnimation;
  late final Animation<double> _textSlideAnimation;
  late final Animation<double> _textFadeAnimation;
  late final Animation<double> _taglineSlideAnimation;
  late final Animation<double> _taglineFadeAnimation;
  late final Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();

    final motionTier = ref.read(effectiveMotionTierProvider);
    final durationMs = motionTier.isLite ? 1400 : 4000;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: durationMs),
    );

    // 1. Background Warm Champagne Glow (0.0 -> 0.35)
    _bgGlowAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );

    // 2. Crown Symbol (0.20 -> 0.55)
    _crownScaleAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.20, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _crownFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.20, 0.45, curve: Curves.easeIn),
    );

    // 3. Shimmer Sweep on Crown (0.35 -> 0.85)
    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.85, curve: Curves.easeInOut),
      ),
    );

    // 4. KSCOS Wordmark & KIOT Ribbon (0.50 -> 0.75)
    _textSlideAnimation = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _textFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.70, curve: Curves.easeIn),
    );

    // 5. "Enjoy Your Food" Tagline (0.70 -> 0.92)
    _taglineSlideAnimation = Tween<double>(begin: 14.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 0.92, curve: Curves.easeOutCubic),
      ),
    );

    _taglineFadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.70, 0.90, curve: Curves.easeIn),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) widget.onAnimationComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Ambient Background Champagne Gold Radial Glow
          AnimatedBuilder(
            animation: _bgGlowAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: _bgGlowAnimation.value * 0.45,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0.0, -0.12),
                      radius: 0.9,
                      colors: [
                        Color(0x33D4AF37),
                        Color(0x0F10141D),
                        AppColors.obsidianCanvas,
                      ],
                      stops: [0.0, 0.6, 1.0],
                    ),
                  ),
                ),
              );
            },
          ),

          // 2. Central Logo Stage Choreography
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Chef Crown Emblem with Hero Tag
                    Hero(
                      tag: 'kscos_brand_logo_hero',
                      child: Transform.scale(
                        scale: _crownScaleAnimation.value,
                        child: Opacity(
                          opacity: _crownFadeAnimation.value,
                          child: KscosBrandLogo(
                            size: 130,
                            showTagline: false,
                            showKiotBadge: false,
                            shimmerOffset: _shimmerAnimation.value,
                          ),
                        ),
                      ),
                    ),

                    // KIOT Campus Ribbon with slide & fade
                    Transform.translate(
                      offset: Offset(0, _textSlideAnimation.value),
                      child: Opacity(
                        opacity: _textFadeAnimation.value,
                        child: Column(
                          children: [
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.charcoalElevated,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.goldPrimary.withValues(
                                    alpha: 0.35,
                                  ),
                                  width: 0.8,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: AppColors.goldPrimary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'KIOT CAMPUS SUPER APP',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 2.5,
                                      color: AppColors.goldChampagne,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Tagline Reveal
                    Transform.translate(
                      offset: Offset(0, _taglineSlideAnimation.value),
                      child: Opacity(
                        opacity: _taglineFadeAnimation.value,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 28,
                                height: 1,
                                color: AppColors.goldPrimary.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'Enjoy Your Food',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.5,
                                    color: AppColors.goldChampagne,
                                    fontFamily: 'serif',
                                  ),
                                ),
                              ),
                              Container(
                                width: 28,
                                height: 1,
                                color: AppColors.goldPrimary.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // 3. Bottom Footer Note
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: _taglineFadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _taglineFadeAnimation.value * 0.7,
                    child: const Text(
                      'Unified Campus Services • Black & Gold Luxe',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
