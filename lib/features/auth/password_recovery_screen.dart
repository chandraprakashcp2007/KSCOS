import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_text_field.dart';

class PasswordRecoveryScreen extends ConsumerStatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  ConsumerState<PasswordRecoveryScreen> createState() =>
      _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState
    extends ConsumerState<PasswordRecoveryScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _updated = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    if (_password.text != _confirmation.text) {
      setState(() => _error = 'The passwords do not match.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(supabaseAuthServiceProvider)
          .updatePassword(_password.text);
      if (!mounted) return;
      setState(() => _updated = true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ArgumentError
            ? error.message.toString()
            : error is StateError
            ? error.message
            : 'The reset link may have expired. Request a new password reset email.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        title: const Text('Reset password'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(20),
              shrinkWrap: true,
              children: [
                Text(
                  _updated ? 'Password updated' : 'Choose a new password',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.goldChampagne,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _updated
                      ? 'Your password was updated for this KIOT account.'
                      : 'This page is available after opening a valid password reset link sent to your KIOT email.',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                LuxeCard(
                  backgroundColor: AppColors.charcoalCard,
                  borderRadius: 22,
                  child: _updated
                      ? Column(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 44,
                              color: AppColors.vegGreen,
                            ),
                            const SizedBox(height: 18),
                            LuxeButton(
                              label: 'CONTINUE TO KSCOS',
                              onPressed: () =>
                                  context.go(AppRoutes.studentHome),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            LuxeTextField(
                              controller: _password,
                              labelText: 'New password (12+ characters)',
                              prefixIcon: Icons.lock_outline,
                              obscureText: _obscure,
                              suffixIcon: IconButton(
                                tooltip: _obscure
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            LuxeTextField(
                              controller: _confirmation,
                              labelText: 'Confirm new password',
                              prefixIcon: Icons.verified_user_outlined,
                              obscureText: _obscure,
                            ),
                            const SizedBox(height: 10),
                            if (_error case final error?)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  error,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 12),
                            LuxeButton(
                              label: 'UPDATE PASSWORD',
                              isLoading: _loading,
                              onPressed: _savePassword,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmailVerificationReturnScreen extends StatelessWidget {
  const EmailVerificationReturnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        title: const Text('KIOT email verification'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: LuxeCard(
                backgroundColor: AppColors.charcoalCard,
                borderRadius: 22,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.mark_email_read_outlined,
                      size: 48,
                      color: AppColors.goldChampagne,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Return to KSCOS',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Continue after opening the verification link sent to your @kiot.ac.in inbox. '
                      'KSCOS checks the verified Supabase session before enabling account access.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    LuxeButton(
                      label: 'GO TO SIGN IN',
                      onPressed: () => context.go(AppRoutes.loginStudent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
