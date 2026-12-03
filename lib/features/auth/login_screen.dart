import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/services/supabase_backend_configuration.dart';
import '../../core/services/demo_auth_configuration.dart';
import '../../core/services/student_demo_service.dart';
import '../../shared/repositories/catalog_cache.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/backend_setup_notice.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/kscos_brand_logo.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_text_field.dart';
import '../../shared/models/user_role.dart';
import '../../shared/providers/campus_providers.dart';

/// Role-Specific Authentication Login Screen for KSCOS
class RoleLoginScreen extends ConsumerStatefulWidget {
  final UserRole targetRole;

  const RoleLoginScreen({super.key, required this.targetRole});

  @override
  ConsumerState<RoleLoginScreen> createState() => _RoleLoginScreenState();
}

class _RoleLoginScreenState extends ConsumerState<RoleLoginScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _demoError;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _idController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter your campus email and password.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    HapticsService.lightImpact();

    try {
      final wasDemo = ref
          .read(supabaseAuthServiceProvider)
          .currentSession
          .isDemo;
      if (wasDemo) {
        ref.read(cartProvider.notifier).clearCart();
      }
      final session = await ref
          .read(supabaseAuthServiceProvider)
          .signIn(
            email: email,
            password: password,
            requestedRole: widget.targetRole,
          );

      if (!mounted) return;
      if (wasDemo) {
        ref.read(studentDemoOrdersProvider.notifier).reset();
        ref.invalidate(cartPersistenceProvider);
        ref.invalidate(cartProvider);
        ref.invalidate(cachedShopsProvider);
        for (final shopId in const [
          'shop_main_food_court',
          'shop_b_block_food_court',
          'shop_xerox_centre',
          'shop_juice_shop',
          'shop_stationery_shop',
        ]) {
          ref.invalidate(cachedShopMenuItemsProvider(shopId));
        }
      }
      ref.read(userRoleProvider.notifier).setRole(session.role);
      HapticsService.successBurst();

      final redirectRoute = switch (session.role) {
        UserRole.student => AppRoutes.studentHome,
        UserRole.shopOwner || UserRole.shopEmployee => AppRoutes.ownerDashboard,
        UserRole.deliveryPartner => AppRoutes.deliveryHome,
        UserRole.admin => AppRoutes.adminDashboard,
      };
      context.go(redirectRoute);
    } catch (error) {
      if (!mounted) return;
      final message = SupabaseAuthService.signInErrorMessage(error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleStudentDemoEntry() async {
    if (!DemoAuthConfiguration.enabled) {
      setState(() {
        _demoError = 'Demo test access is disabled in this build.';
      });
      return;
    }
    final email = _idController.text.trim();
    final emailIssue = SupabaseAuthService.validateEmail(email);
    if (emailIssue != null) {
      setState(() => _demoError = emailIssue);
      return;
    }

    setState(() {
      _isLoading = true;
      _demoError = null;
    });
    try {
      await ref.read(supabaseAuthServiceProvider).startDemoStudent(email);
      ref.invalidate(cartPersistenceProvider);
      ref.invalidate(cartProvider);
      ref.read(cartProvider.notifier).clearCart();
      ref.invalidate(cachedShopsProvider);
      for (final shopId in const [
        'shop_main_food_court',
        'shop_b_block_food_court',
        'shop_xerox_centre',
        'shop_juice_shop',
        'shop_stationery_shop',
      ]) {
        ref.invalidate(cachedShopMenuItemsProvider(shopId));
      }
      ref.read(studentDemoOrdersProvider.notifier).reset();
      ref.read(userRoleProvider.notifier).setRole(UserRole.student);
      HapticsService.successBurst();
      if (!mounted) return;
      context.go(AppRoutes.studentHome);
    } catch (_) {
      if (mounted) {
        setState(
          () => _demoError = 'Student Demo could not start. Please retry the local demo session.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPasswordResetDialog() {
    final resetEmailCtrl = TextEditingController(text: _idController.text);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.charcoalElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.surfaceBorder),
        ),
        title: Text(
          'Reset Password',
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your verified KIOT college email to receive a password recovery link.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 12),
            LuxeTextField(
              controller: resetEmailCtrl,
              labelText: 'KIOT college email',
              prefixIcon: Icons.email_rounded,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          LuxeButton(
            label: 'SEND RESET LINK',
            height: 38,
            width: 140,
            onPressed: () async {
              final email = resetEmailCtrl.text.trim();
              if (email.isEmpty) return;
              final messenger = ScaffoldMessenger.of(context);
              try {
                await ref
                    .read(supabaseAuthServiceProvider)
                    .sendPasswordRecovery(email);
                if (!mounted || !ctx.mounted) return;
                Navigator.pop(ctx);
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'If that account exists, a recovery email was sent.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (_) {
                if (!mounted) return;
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Password recovery is currently unavailable.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } finally {
                resetEmailCtrl.dispose();
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backendStatus = ref.watch(supabaseBackendStatusProvider);
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
          onPressed: () => context.go(AppRoutes.roleSelection),
        ),
        title: Text(
          '${widget.targetRole.displayName.toUpperCase()} LOGIN',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              const KscosBrandLogo(
                size: 70,
                showTagline: true,
                showKiotBadge: true,
              ),
              const SizedBox(height: 24),
              if (!backendStatus.isReady &&
                  !(widget.targetRole == UserRole.student &&
                      DemoAuthConfiguration.enabled)) ...[
                BackendSetupNotice(message: backendStatus.message),
                const SizedBox(height: 16),
              ],

              LuxeCard(
                backgroundColor: AppColors.charcoalCard,
                borderRadius: 22,
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${widget.targetRole.displayName} Sign In',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        KscosBadge(
                          label: widget.targetRole.name.toUpperCase(),
                          textColor: AppColors.goldChampagne,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Email / ID Field
                    LuxeTextField(
                      controller: _idController,
                      labelText: 'KIOT college email',
                      hintText: 'e.g. student@kiot.ac.in',
                      prefixIcon: Icons.person_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        DemoAuthConfiguration.enabled
                            ? 'Demo checks the KIOT address format only; live sign-in requires email verification.'
                            : 'Verified @kiot.ac.in accounts only.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Password Field
                    LuxeTextField(
                      controller: _passwordController,
                      labelText: 'Password',
                      prefixIcon: Icons.lock_rounded,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Forgot Password Link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _showPasswordResetDialog,
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.goldChampagne,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Login Button
                    LuxeButton(
                      label: 'AUTHENTICATE & ENTER',
                      isLoading: _isLoading,
                      icon: Icons.login_rounded,
                      onPressed: _handleLogin,
                    ),
                    if (widget.targetRole == UserRole.student) ...[
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: () =>
                              context.push(AppRoutes.createAccount),
                          child: const Text('New to KSCOS? Create an account'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.targetRole == UserRole.student) ...[
                const SizedBox(height: 16),
                LuxeCard(
                  backgroundColor: AppColors.charcoalCard,
                  borderColor: AppColors.goldPrimary.withValues(alpha: 0.45),
                  borderRadius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'STUDENT TEST ACCESS',
                              style: TextStyle(
                                color: AppColors.goldChampagne,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const KscosBadge(label: 'DEMO MODE'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DemoAuthConfiguration.enabled
                            ? 'Uses local sample data only. Email verification is skipped; no account or order is sent to the campus service.'
                            : 'Unavailable in this build. Enable KSCOS_DEMO_AUTH=true for a debug build. Release builds always disable demo access.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      if (DemoAuthConfiguration.enabled) ...[
                        const SizedBox(height: 12),
                        LuxeButton(
                          label: 'EXPLORE STUDENT DEMO',
                          isLoading: _isLoading,
                          icon: Icons.science_outlined,
                          onPressed: _isLoading
                              ? null
                              : _handleStudentDemoEntry,
                        ),
                      ],
                      if (_demoError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _demoError!,
                          style: const TextStyle(color: AppColors.nonVegRed),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Switch Login Portals Rail
              Text(
                'SWITCH LOGIN PORTAL',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: UserRole.values.map((r) {
                  final isCurrent = r == widget.targetRole;
                  return ChoiceChip(
                    selected: isCurrent,
                    label: Text(r.displayName),
                    selectedColor: AppColors.goldPrimary,
                    backgroundColor: AppColors.charcoalCard,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      color: isCurrent
                          ? const Color(0xFF141208)
                          : AppColors.goldChampagne,
                      fontWeight: isCurrent
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (!isCurrent) {
                        HapticsService.selectionClick();
                        context.go(r.loginRoutePath);
                      }
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
