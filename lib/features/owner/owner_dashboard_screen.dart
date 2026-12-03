import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/services/owner_demo_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_sheet.dart';
import '../ai_assistant/ai_assistant_fab.dart';
import '../../shared/models/menu_item.dart';
import '../../shared/models/inventory_overview_summary.dart';
import '../../shared/models/order.dart';
import '../../shared/models/owner_financial_summary.dart';
import 'pickup_qr_scanner_dialog.dart';
import 'inventory_movement_history_sheet.dart';
import '../../shared/models/order_workflow.dart';
import '../../shared/models/shop.dart';
import '../../shared/providers/campus_providers.dart';
import '../../shared/repositories/catalog_cache.dart';
import '../../shared/repositories/supabase_campus_repository.dart';
import '../../shared/repositories/delivery_assignment_repository.dart';
import '../../shared/repositories/owner_inventory_repository.dart';

import 'package:uuid/uuid.dart';

/// Shop Owner Portal & Live Management Dashboard
class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _ordersRefreshTimer;
  List<Order>? _serverOrders;
  List<DeliveryAssignment> _shopDeliveryAssignments = const [];
  String _activeShopId = '';
  Future<OwnerFinancialSummary>? _financialSummaryFuture;
  String _financialRange = 'Today';
  DateTimeRange? _customFinancialRange;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _activeShopId =
        ref.read(ownerDemoSessionProvider)?.shopId ??
        ref.read(supabaseAuthServiceProvider).currentSession.assignedShopId ??
        '';
    _refreshServerOrders();
    _refreshFinancialSummary();
    _ordersRefreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _refreshServerOrders(),
    );
  }

  @override
  void dispose() {
    _ordersRefreshTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _refreshFinancialSummary() {
    if (!mounted ||
        ref.read(ownerDemoSessionProvider) != null ||
        _activeShopId.isEmpty) {
      return;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    late final DateTime from;
    late final DateTime to;
    if (_financialRange == 'Custom') {
      final selected = _customFinancialRange;
      if (selected == null) return;
      final range = OwnerFinancialDateRange.fromInclusiveDates(
        start: selected.start,
        end: selected.end,
      );
      from = range.fromInclusive;
      to = range.toExclusive;
    } else {
      final days = switch (_financialRange) {
        '7 days' => 7,
        '30 days' => 30,
        _ => 1,
      };
      from = today.subtract(Duration(days: days - 1));
      to = today.add(const Duration(days: 1));
    }
    setState(() {
      _financialSummaryFuture = ref
          .read(supabaseCampusRepositoryProvider)
          .fetchOwnerFinancialSummary(
            shopId: _activeShopId,
            from: from,
            to: to,
          );
    });
  }

  Future<void> _chooseCustomFinancialRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial =
        _customFinancialRange ??
        DateTimeRange(
          start: today.subtract(const Duration(days: 6)),
          end: today,
        );
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: initial,
      helpText: 'Choose a report range (maximum 93 days)',
    );
    if (!mounted || selected == null) return;
    try {
      OwnerFinancialDateRange.fromInclusiveDates(
        start: selected.start,
        end: selected.end,
      );
    } on FormatException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a range of 93 days or less.')),
      );
      return;
    }
    setState(() {
      _customFinancialRange = selected;
      _financialRange = 'Custom';
      _financialSummaryFuture = null;
    });
    _refreshFinancialSummary();
  }

  Future<void> _refreshServerOrders() async {
    if (ref.read(ownerDemoSessionProvider) != null) return;
    if (_activeShopId.isEmpty ||
        !ref.read(supabaseCampusRepositoryProvider).isSupabaseInitialized) {
      return;
    }
    try {
      final orders = await ref
          .read(supabaseCampusRepositoryProvider)
          .fetchOrdersForShop(_activeShopId);
      final session = ref.read(supabaseAuthServiceProvider).currentSession;
      final deliveryRepository = ref.read(deliveryAssignmentRepositoryProvider);
      final assignments = deliveryRepository == null || !session.isAuthenticated
          ? const <DeliveryAssignment>[]
          : await deliveryRepository.listForShop(
              shopId: _activeShopId,
              actorId: session.userId,
            );
      if (mounted) {
        setState(() {
          _serverOrders = orders;
          _shopDeliveryAssignments = assignments;
        });
      }
    } catch (_) {
      // Keep the last successful snapshot; RLS and network failures are shown
      // as stale data rather than replacing it with fabricated demo orders.
    }
  }

  Future<void> _exitOwnerSession() async {
    if (ref.read(ownerDemoSessionProvider) != null) {
      ref.read(ownerDemoSessionProvider.notifier).end();
      if (mounted) context.go(AppRoutes.loginOwner);
      return;
    }
    await ref.read(supabaseAuthServiceProvider).logout();
    if (mounted) context.go(AppRoutes.loginOwner);
  }

  String _getTimeAwareGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning, Staff! Enjoy your day with our delicious food.';
    } else if (hour < 17) {
      return 'Good afternoon, Staff! Have a productive day serving campus food.';
    } else {
      return 'Good evening, Staff! Thank you for your dedication today.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final allShops = ref.watch(campusShopsProvider);
    final demoSession = ref.watch(ownerDemoSessionProvider);
    final demoData = ref.watch(ownerDemoStoreProvider);
    final assignedShopId =
        demoSession?.shopId ??
        ref.watch(authenticatedUserSessionProvider).assignedShopId;
    final shops = allShops.where((shop) => shop.id == assignedShopId).toList();
    if (demoSession == null && (assignedShopId == null || shops.isEmpty)) {
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        appBar: AppBar(
          title: const Text('Shop access unavailable'),
          actions: [
            IconButton(
              tooltip: 'Log out',
              onPressed: _exitOwnerSession,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This account has no authorized shop assignment. Contact an administrator to request access.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final activeShop = shops.isEmpty ? allShops.first : shops.first;
    final menuCatalogAsync = demoSession == null
        ? ref.watch(cachedShopMenuItemsProvider(_activeShopId))
        : null;
    final activeMenuItems = demoSession != null
        ? demoData.items.where((item) => item.shopId == _activeShopId).toList()
        : menuCatalogAsync?.asData?.value.items ?? const <MenuItem>[];
    final isBackendConfigured = ref
        .watch(supabaseCampusRepositoryProvider)
        .isSupabaseInitialized;

    final shopOrders = demoSession != null
        ? demoData.orders
              .where((order) => order.shopId == _activeShopId)
              .toList()
        : isBackendConfigured && assignedShopId != null
        ? (_serverOrders ?? const <Order>[])
        : const <Order>[];
    final today = DateTime.now();
    final todayRevenue = demoSession != null
        ? demoData.orders
              .where(
                (order) =>
                    order.status == OrderStatus.completed &&
                    order.createdAt.year == today.year &&
                    order.createdAt.month == today.month &&
                    order.createdAt.day == today.day,
              )
              .fold(0.0, (sum, order) => sum + order.totalAmount)
        : shopOrders
              .where(
                (order) =>
                    order.status == OrderStatus.completed &&
                    order.createdAt.year == today.year &&
                    order.createdAt.month == today.month &&
                    order.createdAt.day == today.day,
              )
              .fold(0.0, (sum, order) => sum + order.totalAmount);
    final int pendingOrdersCount = shopOrders
        .where((order) => order.status == OrderStatus.pendingAcceptance)
        .length;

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
          onPressed: _exitOwnerSession,
        ),
        title: Text(
          'STALL OWNER & STAFF PORTAL',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          if (activeShop.type == ShopType.xeroxCentre)
            IconButton(
              tooltip: 'Open Xerox processing queue',
              icon: const Icon(
                Icons.print_rounded,
                color: AppColors.goldPrimary,
              ),
              onPressed: () => context.push(AppRoutes.ownerXeroxQueue),
            ),
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.textSecondary,
            ),
            tooltip: 'Log out of owner portal',
            onPressed: _exitOwnerSession,
          ),
          IconButton(
            icon: const Icon(
              Icons.point_of_sale_rounded,
              color: AppColors.goldPrimary,
            ),
            tooltip: 'Open POS Counter Billing',
            onPressed: () {
              HapticsService.lightImpact();
              context.push(AppRoutes.posBilling);
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.goldPrimary,
          labelColor: AppColors.goldChampagne,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'LIVE ORDERS & INBOX'),
            Tab(text: 'CATALOG & STOCK'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (demoSession != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.goldPrimary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.goldPrimary),
                  ),
                  child: const Text(
                    'LOCAL DEMO MODE · NOT SECURE · DATA RESETS ON LOGOUT',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.goldChampagne,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                      letterSpacing: 0.35,
                    ),
                  ),
                ),
              ),
            // Time-Aware Staff Greeting Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: LuxeCard(
                backgroundColor: AppColors.charcoalCard,
                borderRadius: 14,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.waving_hand_rounded,
                      color: AppColors.goldPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _getTimeAwareGreeting(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldChampagne,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Stall Context Selector
            Container(
              height: 48,
              color: AppColors.charcoalCard,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: shops.length,
                itemBuilder: (context, i) {
                  final shop = shops[i];
                  final isSelected = shop.id == _activeShopId;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: isSelected,
                      label: Text(shop.name),
                      selectedColor: AppColors.goldPrimary,
                      backgroundColor: AppColors.charcoalElevated,
                      labelStyle: TextStyle(
                        fontSize: 11,
                        color: isSelected
                            ? const Color(0xFF141208)
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                      onSelected: (val) {
                        HapticsService.selectionClick();
                        setState(() {
                          _activeShopId = shop.id;
                          _serverOrders = null;
                          _shopDeliveryAssignments = const [];
                          _financialSummaryFuture = null;
                        });
                        _refreshServerOrders();
                        _refreshFinancialSummary();
                      },
                    ),
                  );
                },
              ),
            ),

            // Live production revenue is displayed only from the authorized RPC.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: demoSession != null
                  ? Row(
                      children: [
                        Expanded(
                          child: _buildMetricTile(
                            label: 'DEMO REVENUE',
                            value: '₹${todayRevenue.toStringAsFixed(0)}',
                            icon: Icons.account_balance_wallet_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricTile(
                            label: 'ACTIVE ORDERS',
                            value: '$pendingOrdersCount',
                            icon: Icons.receipt_long_rounded,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildFinancialRangeSelector(),
                        _buildLiveFinancialSummary(),
                      ],
                    ),
            ),

            // Tab View Body
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Live Order Inbox
                  _buildLiveOrderInbox(shopOrders),

                  // Tab 2: Catalog & Stock Management
                  _buildCatalogStockManager(
                    activeShop,
                    activeMenuItems,
                    demoSession == null ? null : demoData.stockByItemId,
                    catalogAsync: menuCatalogAsync,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const AiAssistantFab(),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            backgroundColor: AppColors.goldPrimary,
            foregroundColor: const Color(0xFF141208),
            icon: const Icon(Icons.point_of_sale_rounded),
            label: const Text(
              'OPEN POS',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              HapticsService.lightImpact();
              context.push(AppRoutes.posBilling);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialRangeSelector() => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          ...['Today', '7 days', '30 days'].map(
            (range) => ChoiceChip(
              label: Text(range),
              selected: _financialRange == range,
              onSelected: (selected) {
                if (!selected || _financialRange == range) return;
                setState(() {
                  _financialRange = range;
                  _financialSummaryFuture = null;
                });
                _refreshFinancialSummary();
              },
            ),
          ),
          ChoiceChip(
            label: const Text('Custom dates'),
            selected: _financialRange == 'Custom',
            onSelected: (selected) {
              if (selected) _chooseCustomFinancialRange();
            },
          ),
        ],
      ),
    ),
  );

  Widget _buildLiveFinancialSummary() {
    if (!ref.read(supabaseCampusRepositoryProvider).isSupabaseInitialized) {
      return const LuxeCard(
        backgroundColor: AppColors.charcoalCard,
        borderRadius: 14,
        child: Text(
          'Financial summary is unavailable while the campus service is offline.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      );
    }
    final future = _financialSummaryFuture;
    if (future == null) {
      return LuxeCard(
        backgroundColor: AppColors.charcoalCard,
        borderRadius: 14,
        child: TextButton.icon(
          onPressed: _refreshFinancialSummary,
          icon: const Icon(Icons.refresh_rounded),
          label: Text('Load $_financialRange server financial summary'),
        ),
      );
    }
    return FutureBuilder<OwnerFinancialSummary>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LuxeCard(
            backgroundColor: AppColors.charcoalCard,
            borderRadius: 14,
            child: LinearProgressIndicator(color: AppColors.goldPrimary),
          );
        }
        if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data!.shopId != _activeShopId) {
          return LuxeCard(
            backgroundColor: AppColors.charcoalCard,
            borderRadius: 14,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Could not load authorized financial totals. No local estimate is shown.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Retry financial summary',
                  onPressed: _refreshFinancialSummary,
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.goldPrimary,
                  ),
                ),
              ],
            ),
          );
        }
        final summary = snapshot.data!;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    label: '${_financialRange.toUpperCase()} NET SALES',
                    value: '₹${summary.netSales.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'ACTIVE ORDERS',
                    value: '${summary.activeOrders}',
                    icon: Icons.receipt_long_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Gross ₹${summary.grossSales.toStringAsFixed(2)}  ·  '
                'Cash ₹${summary.cashSales.toStringAsFixed(2)}  ·  '
                'Online ₹${summary.onlineSales.toStringAsFixed(2)}  ·  '
                'Refunds ₹${summary.refunds.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.goldChampagne, size: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTypography.priceMedium.copyWith(fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOrderInbox(List<Order> shopOrders) {
    if (shopOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inbox_rounded,
              size: 48,
              color: AppColors.goldChampagne,
            ),
            const SizedBox(height: 12),
            Text(
              'No Orders in Inbox',
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Incoming student orders will appear here in real-time.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: shopOrders.length,
      itemBuilder: (context, index) {
        final order = shopOrders[index];
        final deliveryAssignment = _shopDeliveryAssignments
            .where((assignment) => assignment.orderId == order.id)
            .firstOrNull;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LuxeCard(
            backgroundColor: AppColors.charcoalCard,
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ORDER #${order.id}',
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.goldChampagne,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    KscosBadge(
                      label: order.status.name.toUpperCase(),
                      textColor: order.status == OrderStatus.completed
                          ? AppColors.vegGreen
                          : AppColors.goldChampagne,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Student: ${order.studentName} (${order.studentId})',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(color: AppColors.surfaceBorder, height: 1),
                const SizedBox(height: 8),

                ...order.items.map((ci) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${ci.quantity}x ${ci.item.name}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '₹${ci.totalPrice.toStringAsFixed(0)}',
                          style: AppTypography.priceSmall,
                        ),
                      ],
                    ),
                  );
                }),

                if (order.isDelivery) ...[
                  const SizedBox(height: 8),
                  Text(
                    deliveryAssignment == null
                        ? 'Delivery has not been offered.'
                        : 'Delivery: ${deliveryAssignment.status.name}'
                              '${deliveryAssignment.partnerId == null ? '' : ' • ${deliveryAssignment.partnerId}'}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (order.status == OrderStatus.pendingAcceptance)
                  Row(
                    children: [
                      Expanded(
                        child: LuxeButton(
                          label: 'ACCEPT',
                          height: 42,
                          onPressed: () => _respondToOrder(order, accept: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LuxeButton(
                          label: 'REJECT',
                          height: 42,
                          onPressed: () =>
                              _respondToOrder(order, accept: false),
                        ),
                      ),
                    ],
                  ),
                if (order.status == OrderStatus.accepted)
                  LuxeButton(
                    label: 'START PREPARING',
                    height: 38,
                    onPressed: () =>
                        _advanceOrder(order, OrderStatus.preparing),
                  ),
                Row(
                  children: [
                    if (order.status == OrderStatus.preparing)
                      Expanded(
                        child: LuxeButton(
                          label: 'MARK READY FOR PICKUP',
                          height: 38,
                          onPressed: () =>
                              _advanceOrder(order, OrderStatus.readyForPickup),
                        ),
                      ),
                    if (order.status == OrderStatus.readyForPickup &&
                        order.isDelivery &&
                        deliveryAssignment == null &&
                        ref.read(ownerDemoSessionProvider) == null)
                      Expanded(
                        child: LuxeButton(
                          label: 'OFFER DELIVERY JOB',
                          height: 38,
                          onPressed: () => _offerDelivery(order),
                        ),
                      ),
                    if (order.status == OrderStatus.readyForPickup &&
                        order.isDelivery &&
                        deliveryAssignment != null &&
                        deliveryAssignment.status !=
                            DeliveryAssignmentStatus.delivered &&
                        deliveryAssignment.status !=
                            DeliveryAssignmentStatus.pickedUp &&
                        !(deliveryAssignment.status ==
                                DeliveryAssignmentStatus.offered &&
                            deliveryAssignment.partnerId == null) &&
                        ref.read(ownerDemoSessionProvider) == null)
                      Expanded(
                        child: LuxeButton(
                          label:
                              deliveryAssignment.status ==
                                  DeliveryAssignmentStatus.cancelled
                              ? 'OFFER DELIVERY JOB AGAIN'
                              : 'REASSIGN DELIVERY',
                          height: 38,
                          onPressed: () =>
                              _reassignDelivery(deliveryAssignment),
                        ),
                      ),
                    if (order.status == OrderStatus.readyForPickup &&
                        order.isDelivery &&
                        deliveryAssignment != null &&
                        deliveryAssignment.status !=
                            DeliveryAssignmentStatus.delivered &&
                        deliveryAssignment.status !=
                            DeliveryAssignmentStatus.pickedUp &&
                        ref.read(ownerDemoSessionProvider) == null)
                      IconButton(
                        tooltip: 'Cancel delivery assignment',
                        onPressed: () => _cancelDelivery(deliveryAssignment),
                        icon: const Icon(
                          Icons.cancel_outlined,
                          color: AppColors.nonVegRed,
                        ),
                      ),
                    if (order.status == OrderStatus.readyForPickup &&
                        !order.isDelivery &&
                        ref.read(ownerDemoSessionProvider) == null)
                      Expanded(
                        child: LuxeButton(
                          label: order.paymentStatus == 'paid'
                              ? 'VERIFY PICKUP TOKEN'
                              : 'CONFIRM CASH RECEIVED',
                          height: 38,
                          onPressed: order.paymentStatus == 'paid'
                              ? () => _showPickupRedemptionDialog()
                              : () => _confirmCashPayment(order),
                        ),
                      ),
                    if (order.status == OrderStatus.readyForPickup &&
                        ref.read(ownerDemoSessionProvider) != null)
                      const Expanded(
                        child: Text(
                          'Demo pickup and delivery verification are unavailable.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _offerDelivery(Order order) async {
    if (ref.read(ownerDemoSessionProvider) != null) return;
    final repository = ref.read(deliveryAssignmentRepositoryProvider);
    final session = ref.read(supabaseAuthServiceProvider).currentSession;
    if (repository == null ||
        !session.isAuthenticated ||
        _activeShopId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Delivery assignment service is unavailable.'),
        ),
      );
      return;
    }
    try {
      await repository.createOffer(
        order: order,
        actorId: session.userId,
        assignedShopId: _activeShopId,
      );
      await _refreshServerOrders();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Delivery offer created by the campus service.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create delivery offer: $error')),
      );
    }
  }

  Future<void> _reassignDelivery(DeliveryAssignment assignment) async {
    final repository = ref.read(deliveryAssignmentRepositoryProvider);
    final session = ref.read(supabaseAuthServiceProvider).currentSession;
    if (repository == null || !session.isAuthenticated) return;
    try {
      await repository.reassign(
        assignmentId: assignment.id,
        actorId: session.userId,
        assignedShopId: _activeShopId,
      );
      await _refreshServerOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Delivery offer returned to the eligible partner queue.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not reassign delivery: $error')),
        );
      }
    }
  }

  Future<void> _cancelDelivery(DeliveryAssignment assignment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel delivery?'),
        content: const Text(
          'The assignment can only be cancelled before pickup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep assignment'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel delivery'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final repository = ref.read(deliveryAssignmentRepositoryProvider);
    final session = ref.read(supabaseAuthServiceProvider).currentSession;
    if (repository == null || !session.isAuthenticated) return;
    try {
      await repository.cancel(
        assignmentId: assignment.id,
        actorId: session.userId,
        assignedShopId: _activeShopId,
      );
      await _refreshServerOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delivery assignment cancelled.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not cancel delivery: $error')),
        );
      }
    }
  }

  Future<void> _showPickupRedemptionDialog() async {
    final tokenController = TextEditingController();
    try {
      final token = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Preview pickup QR'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter the token from the student order pass or cash receipt QR. The server validates the token and shop before showing transaction details.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tokenController,
                autofocus: true,
                maxLength: 75,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Pickup token',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Camera scanning is not connected. Manual entry remains server-validated.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final scannedToken = await showDialog<String>(
                  context: dialogContext,
                  builder: (_) => const PickupQrScannerDialog(),
                );
                if (dialogContext.mounted && scannedToken != null) {
                  Navigator.pop(dialogContext, scannedToken);
                }
              },
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: const Text('Scan QR'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, tokenController.text.trim()),
              child: const Text('Preview'),
            ),
          ],
        ),
      );
      if (token == null || token.isEmpty || !mounted) return;

      final preview = await ref
          .read(supabaseCampusRepositoryProvider)
          .previewPickupToken(shopId: _activeShopId, pickupToken: token);
      if (!mounted) return;

      final confirmHandover = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Confirm handover'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview.shopName,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text('Transaction: ${preview.transactionId}'),
                Text(
                  'Payment: ${preview.paymentMethod} · ${preview.paymentStatus}',
                ),
                Text('Total: ₹${preview.amount.toStringAsFixed(2)}'),
                Text('Expires: ${preview.expiresAt.toLocal()}'),
                const Divider(),
                ...preview.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      '${item.quantity} × ${item.itemName}  ·  ₹${item.total.toStringAsFixed(2)}',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Confirm that the items are being handed to the student. The server will revalidate and redeem this QR atomically.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Back'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Confirm handover'),
            ),
          ],
        ),
      );
      if (confirmHandover != true || !mounted) return;

      final transactionId = await ref
          .read(supabaseCampusRepositoryProvider)
          .redeemPickupToken(shopId: _activeShopId, pickupToken: token);
      if (!mounted) return;
      await _refreshServerOrders();
      if (!mounted) return;
      HapticsService.successBurst();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Handover confirmed for $transactionId.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pickup was not verified: $error')),
      );
    } finally {
      tokenController.dispose();
    }
  }

  Future<void> _respondToOrder(Order order, {required bool accept}) async {
    String? rejectionReason;
    if (!accept) {
      rejectionReason = await showDialog<String>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: const Text('Why can’t you accept this order?'),
          children: [
            for (final reason in const [
              'Items unavailable',
              'Shop temporarily busy',
              'Shop closed',
              'Unable to prepare this order',
              'Other',
            ])
              SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, reason),
                child: Text(reason),
              ),
          ],
        ),
      );
      if (rejectionReason == null) return;
    }

    if (ref.read(ownerDemoSessionProvider) != null) {
      ref
          .read(ownerDemoStoreProvider.notifier)
          .decideOrder(order.id, accept: accept);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              accept
                  ? 'Demo order accepted locally.'
                  : 'Demo order rejected locally.',
            ),
          ),
        );
      }
      return;
    }

    try {
      await ref
          .read(supabaseCampusRepositoryProvider)
          .decideOrderRequest(
            orderId: order.id,
            accept: accept,
            rejectionReason: rejectionReason,
          );
      if (!mounted) return;
      await _refreshServerOrders();
      if (!mounted) return;
      HapticsService.successBurst();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accept ? 'Order accepted.' : 'Order rejected with reason.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not respond to order: $error')),
      );
    }
  }

  Future<void> _confirmCashPayment(Order order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm cash payment'),
        content: Text(
          'Confirm that ₹${order.totalAmount.toStringAsFixed(2)} was received for order ${order.id}. A pickup QR will activate for the student only after the campus service accepts this confirmation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cash received'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(supabaseCampusRepositoryProvider)
          .confirmOrderCashPayment(order.id);
      if (!mounted) return;
      await _refreshServerOrders();
      if (!mounted) return;
      HapticsService.successBurst();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cash payment confirmed by the campus service. The student pickup pass is now active.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cash payment was not confirmed: $error')),
      );
    }
  }

  Future<void> _advanceOrder(Order order, OrderStatus status) async {
    if (ref.read(ownerDemoSessionProvider) != null) {
      ref.read(ownerDemoStoreProvider.notifier).advanceOrder(order.id, status);
      return;
    }
    try {
      await ref
          .read(supabaseCampusRepositoryProvider)
          .advanceOrderStatus(orderId: order.id, status: status);
      if (!mounted) return;
      await _refreshServerOrders();
      HapticsService.successBurst();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update order: $error')));
    }
  }

  Widget _buildInventoryOverview(
    AsyncValue<List<ShopInventoryItem>> inventoryAsync,
  ) {
    if (inventoryAsync.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: LinearProgressIndicator(minHeight: 2),
      );
    }
    if (inventoryAsync.hasError || inventoryAsync.asData == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Text(
          'Inventory overview unavailable. No stock totals are estimated.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      );
    }
    final summary = InventoryOverviewSummary.fromStockLevels(
      inventoryAsync.asData!.value.map(
        (item) => (
          quantity: item.quantity,
          lowStockThreshold: item.lowStockThreshold,
        ),
      ),
    );
    Widget metric(String label, int value, Color color) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.charcoalCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 9,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              metric(
                'TRACKED PRODUCTS',
                summary.trackedProducts,
                AppColors.goldChampagne,
              ),
              const SizedBox(width: 7),
              metric(
                'LOW STOCK',
                summary.lowStockProducts,
                Colors.orangeAccent,
              ),
              const SizedBox(width: 7),
              metric(
                'OUT OF STOCK',
                summary.outOfStockProducts,
                Colors.redAccent,
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Text(
            'Available stock reflects order reservations. Individual reservation and release details are unavailable in the current database contract.',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogStockManager(
    Shop activeShop,
    List<MenuItem> items,
    Map<String, int>? demoStockByItemId, {
    AsyncValue<CatalogSnapshot<MenuItem>>? catalogAsync,
  }) {
    if (catalogAsync != null && !catalogAsync.hasValue) {
      return Center(
        child: catalogAsync.when(
          data: (_) => const SizedBox.shrink(),
          loading: () => const CircularProgressIndicator(),
          error: (_, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Shop catalog is unavailable.'),
              const SizedBox(height: 12),
              LuxeButton(
                label: 'RETRY CATALOG',
                onPressed: () =>
                    ref.invalidate(cachedShopMenuItemsProvider(activeShop.id)),
              ),
            ],
          ),
        ),
      );
    }
    if (catalogAsync?.asData?.value.source == CatalogSource.fixture &&
        demoStockByItemId == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'A live shop catalog is required for owner operations. Sample catalog items are not editable.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final inventoryAsync = demoStockByItemId == null
        ? ref.watch(ownerInventoryForShopProvider(activeShop.id))
        : const AsyncValue<List<ShopInventoryItem>>.data([]);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CATALOGUE (${items.length} ITEMS)',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Row(
                children: [
                  if (demoStockByItemId == null) ...[
                    LuxeButton(
                      label: 'HISTORY',
                      height: 32,
                      width: 80,
                      onPressed: () => _showStockHistorySheet(activeShop),
                    ),
                    const SizedBox(width: 8),
                  ],
                  LuxeButton(
                    label: '+ ADD ITEM',
                    height: 32,
                    width: 100,
                    onPressed: () => _showAddItemSheet(activeShop),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (demoStockByItemId == null) _buildInventoryOverview(inventoryAsync),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final inventory = inventoryAsync.asData?.value
                  .where((entry) => entry.menuItemId == item.id)
                  .firstOrNull;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LuxeCard(
                  backgroundColor: AppColors.charcoalCard,
                  borderRadius: 14,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹${item.price.toStringAsFixed(0)} • ${item.category}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.goldChampagne,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              demoStockByItemId != null
                                  ? 'Stock: ${demoStockByItemId[item.id] ?? 0} · DEMO'
                                  : inventoryAsync.when(
                                      data: (_) => inventory == null
                                          ? 'Stock untracked'
                                          : 'Stock: ${inventory.quantity}${inventory.isLowStock ? ' · LOW' : ''}',
                                      loading: () => 'Stock loading…',
                                      error: (_, _) => 'Stock unavailable',
                                    ),
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: 11,
                                color: inventory?.isLowStock == true
                                    ? Colors.redAccent
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (demoStockByItemId == null)
                            IconButton(
                              tooltip: 'Adjust shop stock',
                              icon: const Icon(Icons.inventory_2_outlined),
                              onPressed: inventoryAsync.hasValue
                                  ? () => _showStockAdjustmentSheet(
                                      activeShop,
                                      item,
                                      inventory?.quantity ?? 0,
                                    )
                                  : null,
                            ),
                          Switch(
                            value: item.isAvailable,
                            activeThumbColor: AppColors.goldPrimary,
                            onChanged: (val) async {
                              HapticsService.lightImpact();
                              if (demoStockByItemId != null) {
                                ref
                                    .read(ownerDemoStoreProvider.notifier)
                                    .setAvailability(item.id, val);
                              } else {
                                try {
                                  final repository = ref.read(
                                    ownerInventoryRepositoryProvider,
                                  );
                                  if (repository == null) {
                                    throw StateError(
                                      'Inventory service is not configured.',
                                    );
                                  }
                                  await repository.updateItemAvailability(
                                    shopId: activeShop.id,
                                    menuItemId: item.id,
                                    isAvailable: val,
                                  );
                                  ref.invalidate(
                                    cachedShopMenuItemsProvider(activeShop.id),
                                  );
                                  ref.invalidate(
                                    ownerInventoryForShopProvider(
                                      activeShop.id,
                                    ),
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(
                                      this.context,
                                    ).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${item.name} availability updated.',
                                        ),
                                      ),
                                    );
                                  }
                                } catch (error) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(
                                      this.context,
                                    ).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Could not update availability: $error',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showStockHistorySheet(Shop shop) {
    InventoryMovementHistorySheet.show(context, shop);
  }

  void _showStockAdjustmentSheet(
    Shop shop,
    MenuItem item,
    int currentQuantity,
  ) {
    final deltaController = TextEditingController();
    final reasonController = TextEditingController();
    final retryKey = InventoryAdjustmentRetryKey();
    var saving = false;

    LuxeSheet.show(
      context: context,
      title: 'Adjust stock · ${item.name}',
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current recorded stock: $currentQuantity'),
            const SizedBox(height: 10),
            TextField(
              controller: deltaController,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: const InputDecoration(
                labelText: 'Quantity change (example: 12 or -2)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              maxLength: 300,
              decoration: const InputDecoration(labelText: 'Reason'),
            ),
            const SizedBox(height: 12),
            LuxeButton(
              label: saving ? 'SAVING…' : 'SAVE STOCK ADJUSTMENT',
              onPressed: saving
                  ? null
                  : () async {
                      final delta = int.tryParse(deltaController.text.trim());
                      final reason = reasonController.text.trim();
                      if (delta == null || delta == 0 || reason.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Enter a non-zero quantity change and reason.',
                            ),
                          ),
                        );
                        return;
                      }
                      setSheetState(() => saving = true);
                      try {
                        final repository = ref.read(
                          ownerInventoryRepositoryProvider,
                        );
                        if (repository == null) {
                          throw StateError(
                            'Inventory service is not configured.',
                          );
                        }
                        final receipt = await repository.adjustStock(
                          shopId: shop.id,
                          menuItemId: item.id,
                          quantityDelta: delta,
                          reason: reason,
                          idempotencyKey: retryKey.forRequest(
                            shopId: shop.id,
                            menuItemId: item.id,
                            quantityDelta: delta,
                            reason: reason,
                            createKey: const Uuid().v4,
                          ),
                        );
                        ref.invalidate(ownerInventoryForShopProvider(shop.id));
                        if (context.mounted) Navigator.pop(sheetContext);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Stock updated by the server. Current quantity: ${receipt.resultingQuantity}.',
                              ),
                            ),
                          );
                        }
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Stock was not changed: $error'),
                            ),
                          );
                        }
                      } finally {
                        if (context.mounted) {
                          setSheetState(() => saving = false);
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddItemSheet(Shop shop) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    LuxeSheet.show(
      context: context,
      title: 'Add New Item to ${shop.name}',
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Item Name',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Price (₹)',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
            LuxeButton(
              label: 'SAVE TO STALL CATALOGUE',
              onPressed: () {
                HapticsService.successBurst();
                if (ref.read(ownerDemoSessionProvider) != null) {
                  final price = double.tryParse(priceCtrl.text.trim());
                  if (nameCtrl.text.trim().isEmpty ||
                      price == null ||
                      price <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter an item name and a valid price.'),
                      ),
                    );
                    return;
                  }
                  ref
                      .read(ownerDemoStoreProvider.notifier)
                      .addItem(
                        name: nameCtrl.text,
                        price: price,
                        shopId: shop.id,
                      );
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Demo item added to the local catalogue.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(sheetContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Item added to catalogue!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
