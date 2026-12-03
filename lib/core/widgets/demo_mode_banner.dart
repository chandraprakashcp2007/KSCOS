import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class DemoModeBanner extends StatelessWidget {
  const DemoModeBanner({
    super.key,
    this.message =
        'Local demo data only · Nothing is sent to the campus service.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.goldPrimary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.science_outlined,
            size: 18,
            color: AppColors.goldChampagne,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'DEMO MODE · $message',
              style: const TextStyle(
                color: AppColors.goldChampagne,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
