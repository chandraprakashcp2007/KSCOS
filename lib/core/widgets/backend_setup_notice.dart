import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class BackendSetupNotice extends StatelessWidget {
  const BackendSetupNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('backend-setup-notice'),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.charcoalCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.45)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.cloud_off_outlined, color: AppColors.goldChampagne),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Backend connection required',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                message,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'In Android Studio: Run → Edit Configurations → Flutter → Additional run args. Add --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co and --dart-define=SUPABASE_ANON_KEY=<public-key>. Use only the dashboard anon/publishable key; never a service-role key.',
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
