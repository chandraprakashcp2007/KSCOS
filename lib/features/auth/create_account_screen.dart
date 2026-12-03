import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/services/supabase_backend_configuration.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/backend_setup_notice.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_text_field.dart';

class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  ConsumerState<CreateAccountScreen> createState() =>
      _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (_password.text != _confirm.text) {
      _showMessage('Passwords do not match.');
      return;
    }
    setState(() => _loading = true);
    try {
      await ref
          .read(supabaseAuthServiceProvider)
          .signUpStudent(
            fullName: _name.text,
            email: _email.text,
            password: _password.text,
          );
      if (!mounted) return;
      if (mounted) {
        context.go(
          AppRoutes.emailVerificationPending,
          extra: SupabaseAuthService.normalizeEmail(_email.text),
        );
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage(SupabaseAuthService.signUpErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passwordIssue = SupabaseAuthService.validatePassword(_password.text);
    final backendStatus = ref.watch(supabaseBackendStatusProvider);
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        title: const Text('Create student account'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Your campus, personalized.',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.goldChampagne,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create one secure account to keep your profile and history with you across devices.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                if (!backendStatus.isReady) ...[
                  BackendSetupNotice(message: backendStatus.message),
                  const SizedBox(height: 16),
                ],
                LuxeCard(
                  backgroundColor: AppColors.charcoalCard,
                  borderRadius: 22,
                  child: Column(
                    children: [
                      LuxeTextField(
                        controller: _name,
                        labelText: 'Full name',
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 14),
                      LuxeTextField(
                        controller: _email,
                        labelText: 'KIOT college email',
                        hintText: 'e.g. student@kiot.ac.in',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 6),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Use your verified @kiot.ac.in address.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      LuxeTextField(
                        controller: _password,
                        labelText: 'Password (12+ characters)',
                        prefixIcon: Icons.lock_outline,
                        obscureText: _hidePassword,
                        onChanged: (_) => setState(() {}),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          passwordIssue ?? 'Strong password requirements met.',
                          style: TextStyle(
                            color: passwordIssue == null
                                ? AppColors.vegGreen
                                : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      LuxeTextField(
                        controller: _confirm,
                        labelText: 'Confirm password',
                        prefixIcon: Icons.verified_user_outlined,
                        obscureText: true,
                      ),
                      const SizedBox(height: 20),
                      LuxeButton(
                        label: 'CREATE ACCOUNT',
                        isLoading: _loading,
                        onPressed: _createAccount,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your account becomes active after you verify your KIOT email. '
                        'Your role and permanent KSCOS ID are assigned by KSCOS.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 11,
                        ),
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
