import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/account_profile_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/services/student_demo_service.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../shared/providers/campus_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _profiles = AccountProfileService();
  late Future<Map<String, dynamic>> _profile;
  bool _uploadingAvatar = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _profile = ref.read(supabaseAuthServiceProvider).currentSession.isDemo
        ? Future.value(<String, dynamic>{})
        : _profiles.loadMyProfile();
  }

  Future<void> _refresh() async {
    setState(() => _profile = _profiles.loadMyProfile());
  }

  Future<void> _chooseAvatar() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (image == null) return;
      final extension = image.name.split('.').last.toLowerCase();
      final mimeType = switch (extension) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => '',
      };
      setState(() => _uploadingAvatar = true);
      await _profiles.uploadMyAvatar(
        bytes: await image.readAsBytes(),
        extension: extension,
        contentType: mimeType,
      );
      await _refresh();
      if (mounted) _message('Profile photo updated.');
    } catch (error) {
      if (mounted) _message('Photo could not be uploaded: $error');
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  Future<void> _edit(Map<String, dynamic> profile) async {
    final name = TextEditingController(text: profile['full_name'] as String?);
    final phone = TextEditingController(
      text: profile['phone_number'] as String?,
    );
    final department = TextEditingController(
      text: profile['department'] as String?,
    );
    final year = TextEditingController(
      text: profile['academic_year'] as String?,
    );
    final address = TextEditingController(
      text: profile['delivery_address'] as String?,
    );
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit your profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(name, 'Full name'),
              _field(phone, 'Phone number', type: TextInputType.phone),
              _field(department, 'Department'),
              _field(year, 'Academic year'),
              _field(address, 'Saved delivery/contact address', lines: 2),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (save == true && mounted) {
      final nameIssue = AccountProfileService.validateFullName(name.text);
      final phoneIssue = AccountProfileService.validatePhoneNumber(phone.text);
      if (nameIssue != null || phoneIssue != null) {
        _message(nameIssue ?? phoneIssue!);
      } else {
        setState(() => _saving = true);
        try {
          await _profiles.updateMyProfile(
            fullName: name.text,
            phoneNumber: phone.text,
            department: department.text,
            academicYear: year.text,
            deliveryAddress: address.text,
          );
          await _refresh();
          if (mounted) _message('Profile saved.');
        } catch (error) {
          if (mounted) _message('Profile could not be saved: $error');
        } finally {
          if (mounted) setState(() => _saving = false);
        }
      }
    }
    name.dispose();
    phone.dispose();
    department.dispose();
    year.dispose();
    address.dispose();
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You can sign back in with your email and password.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      final wasDemo = ref
          .read(supabaseAuthServiceProvider)
          .currentSession
          .isDemo;
      if (wasDemo) {
        ref.read(cartProvider.notifier).clearCart();
        ref.read(studentDemoOrdersProvider.notifier).reset();
      }
      await ref.read(supabaseAuthServiceProvider).logout();
      if (wasDemo) {
        ref.invalidate(cartPersistenceProvider);
        ref.invalidate(cartProvider);
      }
      if (mounted) context.go(AppRoutes.roleSelection);
    } catch (error) {
      if (mounted) _message('Could not sign out: $error');
    }
  }

  Future<void> _changePassword() async {
    final password = TextEditingController();
    final confirmation = TextEditingController();
    final change = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New password (12+ characters)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmation,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm new password',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Update'),
          ),
        ],
      ),
    );
    if (change == true && mounted) {
      final issue = SupabaseAuthService.validatePassword(password.text);
      if (issue != null) {
        _message(issue);
      } else if (password.text != confirmation.text) {
        _message('Passwords do not match.');
      } else {
        try {
          await ref
              .read(supabaseAuthServiceProvider)
              .updatePassword(password.text);
          if (mounted) _message('Password updated.');
        } catch (error) {
          if (mounted) _message('Password could not be updated: $error');
        }
      }
    }
    password.dispose();
    confirmation.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType type = TextInputType.text,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: type,
        maxLines: lines,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _buildDemoProfile(AuthenticatedUserSession session) {
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(title: const Text('Demo student profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoModeBanner(),
          LuxeCard(
            backgroundColor: AppColors.charcoalCard,
            borderRadius: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.fullName,
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(session.email),
                const SizedBox(height: 8),
                const Text('Role: Student · Local demo identity'),
                const SizedBox(height: 8),
                const Text(
                  'This profile is stored only as a local test session. It is not a Supabase account.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LuxeButton(
            label: 'END DEMO SESSION',
            icon: Icons.logout_rounded,
            onPressed: _confirmLogout,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(supabaseAuthServiceProvider).currentSession;
    if (session.isDemo) return _buildDemoProfile(session);
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      'Profile unavailable: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final p = snapshot.data!;
          final emailVerified = p['email_verified'] == true;
          final createdAt = DateTime.tryParse(
            p['account_created_at'] as String? ?? '',
          );
          final avatarUrl = p['avatar_signed_url'] as String?;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              if (_saving || _uploadingAvatar) const LinearProgressIndicator(),
              LuxeCard(
                backgroundColor: AppColors.charcoalCard,
                borderRadius: 22,
                child: Column(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Change profile photo',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _uploadingAvatar ? null : _chooseAvatar,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircleAvatar(
                              radius: 48,
                              backgroundColor: AppColors.goldSubtleTint,
                              backgroundImage: avatarUrl == null
                                  ? null
                                  : NetworkImage(avatarUrl),
                              child: avatarUrl == null
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 50,
                                      color: AppColors.goldChampagne,
                                    )
                                  : null,
                            ),
                            if (_uploadingAvatar)
                              const CircleAvatar(
                                radius: 48,
                                backgroundColor: Color(0x99000000),
                                child: CircularProgressIndicator(),
                              ),
                            if (!_uploadingAvatar)
                              const Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  radius: 15,
                                  child: Icon(
                                    Icons.camera_alt_outlined,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      p['full_name'] as String? ?? 'Campus user',
                      style: AppTypography.titleLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p['kscos_id'] as String? ?? 'ID pending',
                      style: const TextStyle(
                        color: AppColors.goldChampagne,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _detail(
                      Icons.email_outlined,
                      p['email'] as String? ?? '',
                      emailVerified ? 'Verified email' : 'Email not verified',
                    ),
                    _detail(
                      Icons.phone_outlined,
                      p['phone_number'] as String? ?? 'Add phone number',
                      'Contact',
                    ),
                    _detail(
                      Icons.school_outlined,
                      p['department'] as String? ?? 'Add department',
                      p['academic_year'] as String? ?? 'Academic year',
                    ),
                    _detail(
                      Icons.location_on_outlined,
                      p['delivery_address'] as String? ?? 'No saved address',
                      'Saved address',
                    ),
                    _detail(
                      Icons.verified_user_outlined,
                      p['account_status'] as String? ?? 'Status unavailable',
                      'Account status',
                    ),
                    _detail(
                      Icons.calendar_today_outlined,
                      createdAt == null
                          ? 'Unavailable'
                          : createdAt.toLocal().toString().split(' ').first,
                      'Account created',
                    ),
                    const SizedBox(height: 14),
                    LuxeButton(
                      label: 'EDIT PROFILE',
                      icon: Icons.edit_outlined,
                      onPressed: _saving ? null : () => _edit(p),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.lock_reset_outlined,
                  color: AppColors.goldChampagne,
                ),
                title: const Text('Change password'),
                subtitle: const Text(
                  'Update your password or send a secure recovery link.',
                ),
                onTap: () async {
                  final action = await showModalBottomSheet<String>(
                    context: context,
                    builder: (sheetContext) => SafeArea(
                      child: Wrap(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.password),
                            title: const Text('Change password now'),
                            onTap: () => Navigator.pop(sheetContext, 'change'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.mark_email_read_outlined),
                            title: const Text('Send recovery email'),
                            onTap: () => Navigator.pop(sheetContext, 'recover'),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (action == 'change') {
                    await _changePassword();
                  } else if (action == 'recover') {
                    try {
                      await ref
                          .read(supabaseAuthServiceProvider)
                          .sendPasswordRecovery(p['email'] as String? ?? '');
                      if (mounted) {
                        _message(
                          'If the account exists, a recovery link was sent.',
                        );
                      }
                    } catch (error) {
                      if (mounted) {
                        _message('Password recovery unavailable: $error');
                      }
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.nonVegRed,
                ),
                title: const Text('Sign out'),
                onTap: _confirmLogout,
              ),
              const SizedBox(height: 12),
              const Text(
                'Your profile is visible only to your authenticated account. Your role and KSCOS ID are managed by KSCOS.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _detail(IconData icon, String value, String label) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.goldChampagne),
      title: Text(value, style: const TextStyle(color: AppColors.textPrimary)),
      subtitle: Text(label),
    );
  }
}
