import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../services/haptics_service.dart';
import '../theme/app_colors.dart';

class LuxeNavItem {
  final IconData icon;
  final String label;
  final int? badgeCount;

  const LuxeNavItem({required this.icon, required this.label, this.badgeCount});
}

/// Elastic / Magnetic Bottom Navigation Bar for KSCOS
class LuxeNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartItemCount;

  const LuxeNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartItemCount = 0,
  });

  @override
  State<LuxeNavBar> createState() => _LuxeNavBarState();
}

class _LuxeNavBarState extends State<LuxeNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sliderController;

  final List<LuxeNavItem> _items = const [
    LuxeNavItem(icon: Icons.storefront_rounded, label: 'Stalls'),
    LuxeNavItem(icon: Icons.search_rounded, label: 'Explore'),
    LuxeNavItem(icon: Icons.shopping_bag_outlined, label: 'Cart'),
    LuxeNavItem(icon: Icons.receipt_long_rounded, label: 'Orders'),
    LuxeNavItem(icon: Icons.settings_outlined, label: 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    _sliderController = AnimationController.unbounded(
      vsync: this,
      value: widget.currentIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant LuxeNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animateTo(widget.currentIndex);
    }
  }

  @override
  void dispose() {
    _sliderController.dispose();
    super.dispose();
  }

  void _animateTo(int targetIndex) {
    const spring = SpringDescription(
      mass: 1.0,
      stiffness: 280.0,
      damping: 24.0,
    );

    final simulation = SpringSimulation(
      spring,
      _sliderController.value,
      targetIndex.toDouble(),
      0.0,
    );

    _sliderController.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.graphiteSurface,
        border: const Border(
          top: BorderSide(color: AppColors.surfaceBorder, width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top hairline inner highlight
          Container(
            height: 1.0,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0x33FFFFFF),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(
              10,
              8,
              10,
              bottomPadding > 0 ? bottomPadding : 10,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final totalWidth = constraints.maxWidth;
                final itemWidth = totalWidth / _items.length;

                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    // Sliding spring indicator pill
                    AnimatedBuilder(
                      animation: _sliderController,
                      builder: (context, child) {
                        final leftOffset = (_sliderController.value * itemWidth)
                            .clamp(0.0, totalWidth - itemWidth);

                        return Positioned(
                          left: leftOffset + 6,
                          width: itemWidth - 12,
                          top: 4,
                          bottom: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.goldPrimary.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.goldPrimary.withValues(
                                  alpha: 0.4,
                                ),
                                width: 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.goldPrimary.withValues(
                                    alpha: 0.15,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    // Nav item row
                    Row(
                      children: List.generate(_items.length, (index) {
                        final item = _items[index];
                        final isSelected = widget.currentIndex == index;
                        final isCart = index == 2;
                        final count = isCart
                            ? widget.cartItemCount
                            : (item.badgeCount ?? 0);

                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticsService.selectionClick();
                              widget.onTap(index);
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: 22,
                                        color: isSelected
                                            ? AppColors.goldChampagne
                                            : AppColors.textSecondary,
                                      ),
                                      if (count > 0)
                                        Positioned(
                                          right: -8,
                                          top: -4,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient:
                                                  AppColors.goldButtonGradient,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 16,
                                              minHeight: 16,
                                            ),
                                            child: Text(
                                              '$count',
                                              style: const TextStyle(
                                                color: Color(0xFF141208),
                                                fontSize: 9,
                                                fontWeight: FontWeight.w900,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.goldChampagne
                                          : AppColors.textSecondary,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
