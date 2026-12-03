import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_brand_logo.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/creator_portfolio_link.dart';
import '../../shared/models/user_role.dart';

/// Role Selection Screen for KSCOS (4 Primary Public Personas + Protected Admin Access)
class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  UserRole _selectedRole = UserRole.student;

  final List<UserRole> _publicRoles = const [
    UserRole.student,
    UserRole.deliveryPartner,
    UserRole.shopEmployee,
    UserRole.shopOwner,
  ];

  final Map<UserRole, Map<String, dynamic>> _roleDetails = const {
    UserRole.student: {
      'title': 'Student',
      'subtitle': 'Order food from 5 stalls, Xerox wizard, Juices & Stationery with QR pickup pass.',
      'icon': Icons.school_rounded,
      'badge': 'KIOT STUDENT',
      'route': AppRoutes.studentHome,
      'loginRoute': AppRoutes.loginStudent,
    },
    UserRole.deliveryPartner: {
      'title': 'Part-Time Delivery Partner',
      'subtitle': 'Claim delivery jobs, deliver to department blocks, verify OTP & track earnings.',
      'icon': Icons.pedal_bike_rounded,
      'badge': 'EXPRESS FLEET',
      'route': AppRoutes.deliveryHome,
      'loginRoute': AppRoutes.loginDelivery,
    },
    UserRole.shopEmployee: {
      'title': 'Staff',
      'subtitle': 'Order preparation, kitchen display management, and authorized POS counter billing.',
      'icon': Icons.badge_rounded,
      'badge': 'STALL STAFF',
      'route': AppRoutes.ownerDashboard,
      'loginRoute': AppRoutes.loginEmployee,
    },
    UserRole.shopOwner: {
      'title': 'Shop Owner',
      'subtitle': 'Manage menu items, toggle stock, accept orders, and perform counter walk-in billing.',
      'icon': Icons.storefront_rounded,
      'badge': 'STALL OWNER',
      'route': AppRoutes.ownerDashboard,
      'loginRoute': AppRoutes.loginOwner,
    },
    UserRole.admin: {
      'title': 'Central Administration',
      'subtitle': 'Protected administrative access to configure shops, delivery fees, and audit logs.',
      'icon': Icons.admin_panel_settings_rounded,
      'badge': 'SYSTEM ADMIN',
      'route': AppRoutes.adminDashboard,
      'loginRoute': AppRoutes.loginAdmin,
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Brand Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const KscosBrandLogo(
                    size: 36,
                    showTagline: false,
                    showKiotBadge: false,
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticsService.lightImpact();
                      context.go(AppRoutes.loginAdmin);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.charcoalElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.goldPrimary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.admin_panel_settings_rounded,
                            size: 12,
                            color: AppColors.goldChampagne,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'ADMIN ACCESS',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: AppColors.goldChampagne,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Text(
                'Select Campus Role',
                style: AppTypography.displaySerifMedium.copyWith(
                  fontSize: 24,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Access Student, Delivery Partner, Staff, and Shop Owner portals.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),

              // 4 Primary Public Roles List
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: _publicRoles.map((role) {
                    final details = _roleDetails[role]!;
                    final isSelected = _selectedRole == role;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LuxeCard(
                        backgroundColor: isSelected
                            ? AppColors.goldPrimary.withValues(alpha: 0.16)
                            : AppColors.charcoalCard,
                        borderColor: isSelected
                            ? AppColors.goldPrimary
                            : AppColors.surfaceBorder,
                        borderRadius: 16,
                        padding: const EdgeInsets.all(12),
                        onTap: () {
                          HapticsService.selectionClick();
                          setState(() => _selectedRole = role);
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.goldPrimary.withValues(
                                        alpha: 0.2,
                                      )
                                    : AppColors.charcoalElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.goldPrimary
                                      : AppColors.surfaceBorder,
                                ),
                              ),
                              child: Icon(
                                details['icon'] as IconData,
                                color: isSelected
                                    ? AppColors.goldChampagne
                                    : AppColors.textSecondary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    details['title'] as String,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? AppColors.goldChampagne
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    details['subtitle'] as String,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: LuxeButton(
                      label: 'GO TO LOGIN',
                      variant: LuxeButtonVariant.outline,
                      height: 44,
                      onPressed: () {
                        HapticsService.lightImpact();
                        final loginRoute =
                            _roleDetails[_selectedRole]!['loginRoute']
                                as String;
                        context.go(loginRoute);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LuxeButton(
                      label: 'ENTER PORTAL',
                      icon: Icons.arrow_forward_rounded,
                      height: 44,
                      onPressed: () {
                        HapticsService.lightImpact();
                        final loginRoute =
                            _roleDetails[_selectedRole]!['loginRoute']
                                as String;
                        context.go(loginRoute);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              const Center(child: CreatorPortfolioLink(compact: true)),
            ],
          ),
        ),
      ),
    );
  }
}
