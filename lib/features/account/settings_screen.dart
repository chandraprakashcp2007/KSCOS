import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/app_preferences_service.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final preferences = ref.read(appPreferencesServiceProvider);

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final textScale = ref.watch(textScaleProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _heading('PROFILE & ACCOUNT'),
          _link(
            Icons.person_outline,
            'Personal profile',
            () => context.push(AppRoutes.profile),
          ),
          _link(
            Icons.lock_outline,
            'Privacy and security',
            () => context.push(AppRoutes.profile),
          ),
          const SizedBox(height: 12),
          _heading('APPEARANCE'),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('System'),
                icon: Icon(Icons.brightness_auto),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('Light'),
                icon: Icon(Icons.light_mode),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) =>
                ref.read(themeModeProvider.notifier).setMode(selection.first),
          ),
          const SizedBox(height: 12),
          _heading('LANGUAGE'),
          DropdownButtonFormField<String>(
            initialValue: preferences.selectedLanguage,
            decoration: const InputDecoration(labelText: 'Preferred language'),
            items: const [
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'ta', child: Text('Tamil')),
              DropdownMenuItem(value: 'hi', child: Text('Hindi')),
            ],
            onChanged: (value) async {
              if (value == null) return;
              await preferences.setSelectedLanguage(value);
              if (mounted) setState(() {});
            },
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Saved as your preference. Full app translation is not yet available.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          _heading('NOTIFICATIONS'),
          const ListTile(
            leading: Icon(
              Icons.notifications_active_outlined,
              color: AppColors.goldChampagne,
            ),
            title: Text('Notification delivery is not connected'),
            subtitle: Text(
              'Order and campus notification controls will appear when in-app and push delivery are configured. '
              'System notification permission alone does not enable delivery.',
            ),
          ),
          const SizedBox(height: 12),
          _heading('ACCESSIBILITY'),
          SwitchListTile(
            title: const Text('Reduce motion'),
            subtitle: const Text('Prefer shorter, less animated transitions'),
            value: reduceMotion,
            onChanged: (value) async {
              await ref.read(reduceMotionProvider.notifier).setReduced(value);
              if (mounted) setState(() {});
            },
          ),
          ListTile(
            title: const Text('Text size'),
            subtitle: Slider(
              value: textScale,
              min: 0.85,
              max: 1.4,
              divisions: 11,
              label: '${(textScale * 100).round()}%',
              onChanged: (value) async {
                await ref.read(textScaleProvider.notifier).setScale(value);
                if (mounted) setState(() {});
              },
            ),
          ),
          const SizedBox(height: 12),
          _heading('HELP & INFORMATION'),
          _link(
            Icons.help_outline,
            'Help and support',
            () => _message('Support contact details are not configured yet.'),
          ),
          _link(
            Icons.privacy_tip_outlined,
            'Privacy information',
            () => _message(
              'Profile details are accessed through your authenticated KSCOS account. '
              'The Supabase project is currently inactive, so live access policies cannot be verified.',
            ),
          ),
          _link(
            Icons.info_outline,
            'About KSCOS',
            () => context.push(AppRoutes.about),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppColors.goldChampagne),
            title: Text('App version'),
            subtitle: Text('1.0.0+1 (project default)'),
          ),
        ],
      ),
    );
  }

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
    child: Text(
      title,
      style: const TextStyle(
        color: AppColors.goldChampagne,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    ),
  );

  Widget _link(IconData icon, String title, VoidCallback onTap) => ListTile(
    leading: Icon(icon, color: AppColors.goldChampagne),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );

  void _message(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}
