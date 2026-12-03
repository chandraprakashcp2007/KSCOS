import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Machined Modal Bottom Sheet for KSCOS
class LuxeSheet extends StatelessWidget {
  final Widget child;
  final String? title;
  final Widget? trailing;
  final double maxHeightFactor;
  final EdgeInsetsGeometry padding;

  const LuxeSheet({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.maxHeightFactor = 0.88,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget Function(BuildContext) builder,
    String? title,
    Widget? trailing,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      builder: (sheetContext) => LuxeSheet(
        title: title,
        trailing: trailing,
        child: builder(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.graphiteSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
        border: const Border(
          top: BorderSide(color: AppColors.surfaceBorder, width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 32,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top subtle highlight bar
            Container(
              height: 1.0,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Color(0x44FFFFFF),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Tactile drag handle
            Center(
              child: Container(
                width: 38,
                height: 4.5,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHighlight,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Optional Header Row
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title!,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: AppColors.textPrimary,
                          fontFamily: 'serif',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.surfaceBorder, height: 1),
            ],

            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: padding,
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
