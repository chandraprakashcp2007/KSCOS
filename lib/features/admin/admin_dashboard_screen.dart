import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../shared/models/shop.dart';
import '../../shared/models/user_role.dart';
import '../../shared/repositories/catalog_cache.dart';
import '../../shared/repositories/admin_repository.dart';

/// Central Campus Administration & System Analytics Control Center
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authenticatedUserSessionProvider);
    if (!session.isAuthenticated || session.role != UserRole.admin) {
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        appBar: AppBar(title: const Text('Admin access required')),
        body: const Center(
          child: Text(
            'Sign in with an administrator account to access this area.',
          ),
        ),
      );
    }
    final shopsAsync = ref.watch(cachedShopsProvider);
    final shopSnapshot = shopsAsync.asData?.value;
    final isLiveShopCatalog =
        shopSnapshot != null && shopSnapshot.source != CatalogSource.fixture;
    final shops = isLiveShopCatalog ? shopSnapshot.items : const <Shop>[];
    final adminOperationsAvailable = ref.watch(adminRepositoryProvider) != null;
    final summaryAsync = ref.watch(adminSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
          onPressed: () => context.go(AppRoutes.roleSelection),
        ),
        title: Text(
          'CENTRAL CAMPUS ADMIN',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Manage owner and delivery partner access',
            onPressed: () => context.push(AppRoutes.adminIdentityManagement),
            icon: const Icon(
              Icons.manage_accounts_outlined,
              color: AppColors.goldChampagne,
            ),
          ),
          IconButton(
            tooltip: 'Open KSCOS assistant',
            onPressed: () => context.push(AppRoutes.aiAssistant),
            icon: const Icon(
              Icons.assistant_rounded,
              color: AppColors.goldChampagne,
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: KscosBadge(
                label: 'ADMIN DASHBOARD',
                textColor: AppColors.goldChampagne,
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.goldPrimary,
          labelColor: AppColors.goldChampagne,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'OVERVIEW & SHOPS'),
            Tab(text: 'FEES & COUPONS'),
            Tab(text: 'AUDIT & LOGS'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.goldPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.goldPrimary),
                ),
                child: const Text(
                  'ROLE-PROTECTED CENTRAL CAMPUS MANAGEMENT SYSTEM',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
                ),
              ),
            ),
            // Top System Analytics Banner
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      'NET AFTER RECORDED REFUNDS',
                      summaryAsync.when(
                        data: (s) =>
                            '₹${s.netAfterRecordedRefunds.toStringAsFixed(0)}',
                        loading: () => 'Loading…',
                        error: (_, _) => 'Unavailable',
                      ),
                      Icons.payments_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricTile(
                      'ACTIVE STALLS',
                      summaryAsync.when(
                        data: (s) => '${s.activeStallsCount}',
                        loading: () => 'Loading…',
                        error: (err, stack) =>
                            '${shops.where((s) => s.isOpen).length}',
                      ),
                      Icons.storefront_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricTile(
                      'DELIVERIES',
                      summaryAsync.when(
                        data: (s) => '${s.totalDeliveriesCount}',
                        loading: () => 'Loading…',
                        error: (_, _) => 'Unavailable',
                      ),
                      Icons.pedal_bike_rounded,
                    ),
                  ),
                ],
              ),
            ),

            // Tab Views Body
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Shops Oversight & Registration
                  _buildShopsOversightTab(
                    shops,
                    catalogAsync: shopsAsync,
                    summaryAsync: summaryAsync,
                    canManage: isLiveShopCatalog && adminOperationsAvailable,
                  ),

                  // Tab 2: Fees & Coupons Configuration
                  _buildFeesAndCouponsTab(),

                  // Tab 3: Audit Logs & Complaints
                  _buildAuditLogsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon) {
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.goldChampagne, size: 18),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.priceSmall.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopsOversightTab(
    List<Shop> shops, {
    required AsyncValue<CatalogSnapshot<Shop>> catalogAsync,
    required AsyncValue<AdminOperationalSummary> summaryAsync,
    required bool canManage,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STALLS OVERSIGHT (${shops.length})',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              LuxeButton(
                label: canManage
                    ? 'REGISTRATION STATUS'
                    : 'REGISTRATION OFFLINE',
                height: 32,
                width: 158,
                onPressed: canManage ? _showRegisterShopSheet : null,
              ),
            ],
          ),
        ),
        _buildOperationalExceptions(summaryAsync),
        Expanded(
          child: catalogAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Live shop catalog is unavailable.'),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => ref.invalidate(cachedShopsProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (snapshot) {
              if (snapshot.source == CatalogSource.fixture) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Sample shop records cannot be used for administration.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (shops.isEmpty) {
                return const Center(
                  child: Text('No registered shops were returned.'),
                );
              }
              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: shops.length,
                itemBuilder: (context, index) {
                  final shop = shops[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LuxeCard(
                      backgroundColor: AppColors.charcoalCard,
                      borderRadius: 16,
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.goldPrimary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.goldChampagne,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shop.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${shop.location} • ${shop.timing}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Row(
                            children: [
                              const Text(
                                'Active:',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Switch(
                                value: shop.isOpen,
                                activeThumbColor: AppColors.goldPrimary,
                                onChanged: canManage
                                    ? (val) async {
                                        HapticsService.lightImpact();
                                        try {
                                          final repo = ref.read(
                                            adminRepositoryProvider,
                                          );
                                          if (repo == null) {
                                            throw StateError(
                                              'Admin shop service is unavailable.',
                                            );
                                          }
                                          await repo.toggleShopOpenStatus(
                                            shopId: shop.id,
                                            isOpen: val,
                                          );
                                          ref.invalidate(cachedShopsProvider);
                                          ref.invalidate(adminSummaryProvider);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${shop.name} is now ${val ? "open" : "closed"}.',
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (error) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Could not update stall status: $error',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOperationalExceptions(
    AsyncValue<AdminOperationalSummary> summaryAsync,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: summaryAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.charcoalCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Operational exceptions are unavailable. No zero values are assumed.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
            TextButton(
              onPressed: () => ref.invalidate(adminSummaryProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (summary) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 760 ? 4 : 2;
          final cardWidth =
              (constraints.maxWidth - 8 * (columns - 1)) / columns;
          final metrics = <(String, String, IconData)>[
            (
              'PENDING PAYMENTS',
              '${summary.pendingPaymentsCount}',
              Icons.hourglass_top_rounded,
            ),
            (
              'FAILED PAYMENTS',
              '${summary.failedPaymentsCount}',
              Icons.report_gmailerrorred_rounded,
            ),
            (
              'PENDING REFUNDS',
              '${summary.pendingRefundRequestsCount}',
              Icons.currency_exchange_rounded,
            ),
            (
              'OPEN XEROX JOBS',
              '${summary.openXeroxJobsCount}',
              Icons.print_rounded,
            ),
            (
              'ACTIVE DELIVERIES',
              '${summary.activeDeliveryAssignmentsCount}',
              Icons.delivery_dining_rounded,
            ),
            (
              'LOW STOCK',
              '${summary.lowStockProductsCount}',
              Icons.inventory_2_outlined,
            ),
            (
              'OUT OF STOCK',
              '${summary.outOfStockProductsCount}',
              Icons.production_quantity_limits_rounded,
            ),
            (
              'TRACKED PRODUCTS',
              '${summary.trackedInventoryProductsCount}',
              Icons.category_outlined,
            ),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LIVE OPERATIONAL EXCEPTIONS',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.goldChampagne,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final metric in metrics)
                    SizedBox(
                      width: cardWidth,
                      child: _buildMetricTile(metric.$1, metric.$2, metric.$3),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _buildFeesAndCouponsTab() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _adminCapabilityCard(
          title: 'Delivery fee settings',
          message: 'Server-backed fee configuration is not connected. This screen cannot change checkout pricing.',
        ),
        const SizedBox(height: 12),
        _adminCapabilityCard(
          title: 'Campus coupons',
          message: 'Coupon management has no server operation. No local-only coupons are presented as active.',
          action: TextButton(
            onPressed: _showCreateCouponSheet,
            child: const Text('Check service status'),
          ),
        ),
      ],
    );
  }

  Widget _buildAuditLogsTab() {
    final auditAsync = ref.watch(adminAuditEventsProvider);
    return auditAsync.when(
      data: (events) {
        if (events.isEmpty) {
          return const Center(
            child: Text('No server-recorded audit events were returned.'),
          );
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LuxeCard(
                backgroundColor: AppColors.charcoalCard,
                borderRadius: 14,
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppColors.goldChampagne,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            event.createdAt
                                .toLocal()
                                .toString()
                                .split('.')
                                .first,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('Could not load server audit logs: $error')),
    );
  }

  void _showRegisterShopSheet() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Stall registration is unavailable until its server workflow is configured.',
        ),
      ),
    );
  }

  void _showCreateCouponSheet() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Coupon management is unavailable until its server workflow is configured.',
        ),
      ),
    );
  }

  Widget _adminCapabilityCard({
    required String title,
    required String message,
    Widget? action,
  }) => LuxeCard(
    backgroundColor: AppColors.charcoalCard,
    borderRadius: 16,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: AppColors.goldChampagne,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: AppTypography.titleMedium)),
            const KscosBadge(label: 'NOT CONNECTED'),
          ],
        ),
        const SizedBox(height: 10),
        Text(message, style: const TextStyle(color: AppColors.textSecondary)),
        if (action != null) ...[const SizedBox(height: 8), action],
      ],
    ),
  );
}
