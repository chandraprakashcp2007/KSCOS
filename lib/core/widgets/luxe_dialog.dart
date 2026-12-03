import 'package:material_ui/material_ui.dart';

import '../services/haptics_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'luxe_button.dart';

/// Machined Black & Gold Luxe Alert Dialog
class LuxeDialog extends StatelessWidget {
  final String title;
  final String message;
  final String primaryButtonLabel;
  final VoidCallback onPrimaryPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;
  final IconData? icon;

  const LuxeDialog({
    super.key,
    required this.title,
    required this.message,
    required this.primaryButtonLabel,
    required this.onPrimaryPressed,
    this.secondaryButtonLabel = 'Cancel',
    this.onSecondaryPressed,
    this.icon,
  });

  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    required String primaryButtonLabel,
    required VoidCallback onPrimaryPressed,
    String? secondaryButtonLabel = 'Cancel',
    VoidCallback? onSecondaryPressed,
    IconData? icon,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => LuxeDialog(
        title: title,
        message: message,
        primaryButtonLabel: primaryButtonLabel,
        onPrimaryPressed: () {
          onPrimaryPressed();
          Navigator.of(ctx).pop(true);
        },
        secondaryButtonLabel: secondaryButtonLabel,
        onSecondaryPressed: () {
          if (onSecondaryPressed != null) onSecondaryPressed();
          Navigator.of(ctx).pop(false);
        },
        icon: icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.charcoalElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: AppColors.goldPrimary.withValues(alpha: 0.4),
          width: 0.8,
        ),
      ),
      title: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: AppColors.goldChampagne, size: 22),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
          height: 1.4,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        if (secondaryButtonLabel != null)
          TextButton(
            onPressed: () {
              HapticsService.lightImpact();
              if (onSecondaryPressed != null) {
                onSecondaryPressed!();
              } else {
                Navigator.of(context).pop(false);
              }
            },
            child: Text(
              secondaryButtonLabel!,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        LuxeButton(
          label: primaryButtonLabel,
          height: 38,
          width: 130,
          onPressed: () {
            HapticsService.successBurst();
            onPrimaryPressed();
          },
        ),
      ],
    );
  }
}
