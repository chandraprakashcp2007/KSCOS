import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/theme/app_colors.dart';

/// Floating AI Assistant Widget for Student Screens
class AiAssistantFab extends StatelessWidget {
  const AiAssistantFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'ai_assistant_fab',
      backgroundColor: AppColors.charcoalElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.goldPrimary, width: 1.2),
      ),
      elevation: 6,
      icon: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: AppColors.goldPrimary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.auto_awesome_rounded,
          size: 16,
          color: Color(0xFF141208),
        ),
      ),
      label: const Text(
        'AI Assistant',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: AppColors.goldChampagne,
        ),
      ),
      onPressed: () {
        HapticsService.lightImpact();
        context.push(AppRoutes.aiAssistant);
      },
    );
  }
}
