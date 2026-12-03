import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';

class EmailVerificationPendingScreen extends ConsumerStatefulWidget {
  const EmailVerificationPendingScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<EmailVerificationPendingScreen> createState() =>
      _EmailVerificationPendingScreenState();
}

class _EmailVerificationPendingScreenState
    extends ConsumerState<EmailVerificationPendingScreen> {
  bool _sending = false;
  String? _message;

  Future<void> _resend() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _message = null;
    });
    try {
      await ref
          .read(supabaseAuthServiceProvider)
          .resendSignupVerification(widget.email);
      if (!mounted) return;
      setState(() {
        _message = 'If this address has a pending KSCOS account, a new verification email was sent.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = SupabaseAuthService.signUpErrorMessage(error);
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.obsidianCanvas,
    appBar: AppBar(
      backgroundColor: AppColors.obsidianCanvas,
      title: const Text('Verify your KIOT email'),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: LuxeCard(
              backgroundColor: AppColors.charcoalCard,
              borderRadius: 22,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.mark_email_read_outlined,
                    size: 46,
                    color: AppColors.goldChampagne,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Check your inbox',
                    textAlign: TextAlign.center,
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.goldChampagne,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'If registration was accepted, a verification link was sent to ${widget.email}. Your student profile and role are assigned by the server after verification.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _message!,
                      key: const Key('verification-feedback'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  LuxeButton(
                    label: 'RESEND VERIFICATION EMAIL',
                    isLoading: _sending,
                    onPressed: _sending ? null : _resend,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.loginStudent),
                    child: const Text('Return to student sign in'),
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
