import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/services/haptics_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../core/services/student_demo_service.dart';
import '../../core/router/app_router.dart';
import '../../shared/models/order.dart';
import '../../shared/models/order_workflow.dart';
import '../../shared/providers/campus_providers.dart';
import '../../shared/repositories/supabase_campus_repository.dart';
import '../../shared/repositories/delivery_assignment_repository.dart';
import 'reorder_workflow.dart';
import 'student_counter_center_sheet.dart';

/// Live Order Tracking Screen & QR Pass Display for KSCOS
class OrderTrackingScreen extends ConsumerStatefulWidget {
  const OrderTrackingScreen({super.key, this.orderId});

  final String? orderId;

  @override
  ConsumerState<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  int _selectedOrderIndex = 0;
  Timer? _ordersRefreshTimer;
  List<Order>? _serverOrders;
  Map<String, DeliveryAssignment> _deliveryAssignments = const {};
  Object? _refreshError;
  bool _loading = true;
  final TextEditingController _historySearchController =
      TextEditingController();
  String _historyRange = 'All';

  @override
  void initState() {
    super.initState();
    _refreshOrders();
    _ordersRefreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _refreshOrders(),
    );
  }

  @override
  void dispose() {
    _ordersRefreshTimer?.cancel();
    _historySearchController.dispose();
    super.dispose();
  }

  Future<void> _refreshOrders() async {
    if (ref.read(supabaseAuthServiceProvider).currentSession.isDemo) {
      if (mounted) {
        setState(() {
          _serverOrders = const [];
          _deliveryAssignments = const {};
          _refreshError = null;
          _loading = false;
        });
      }
      return;
    }
    final repository = ref.read(supabaseCampusRepositoryProvider);
    if (!repository.isSupabaseInitialized) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final orders = await repository.fetchOrdersForStudent();
      final deliveryRepository = ref.read(deliveryAssignmentRepositoryProvider);
      final deliveryOrders = orders.where((order) => order.isDelivery);
      final deliveryResults = deliveryRepository == null
          ? const <DeliveryAssignment?>[]
          : await Future.wait(
              deliveryOrders.map(
                (order) => deliveryRepository.findForStudentOrder(
                  studentId: order.studentId,
                  orderId: order.id,
                ),
              ),
            );
      if (!mounted) return;
      setState(() {
        _serverOrders = orders;
        _deliveryAssignments = {
          for (final assignment
              in deliveryResults.whereType<DeliveryAssignment>())
            assignment.orderId: assignment,
        };
        _refreshError = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _refreshError = error;
        _loading = false;
      });
    }
  }

  Future<void> _openCounterCenter() async {
    if (ref.read(supabaseAuthServiceProvider).currentSession.isDemo) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const StudentCounterCenterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(supabaseAuthServiceProvider).currentSession;
    final localOrders = session.isDemo
        ? ref.watch(studentDemoOrdersProvider)
        : ref.watch(ordersProvider);
    final backendConfigured =
        !session.isDemo &&
        ref.watch(supabaseCampusRepositoryProvider).isSupabaseInitialized;
    final requestedId = widget.orderId;
    final signedInUserId = session.userId;
    final mergedOrders = <String, Order>{
      if (!session.isDemo)
        for (final order in _serverOrders ?? const <Order>[]) order.id: order,
    };
    for (final order in localOrders.where(
      (order) => order.studentId == signedInUserId,
    )) {
      mergedOrders.putIfAbsent(order.id, () => order);
    }
    final allOrders = mergedOrders.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final searchQuery = _historySearchController.text.trim().toLowerCase();
    final rangeStart = switch (_historyRange) {
      'Today' => DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      ),
      '7 days' => DateTime.now().subtract(const Duration(days: 7)),
      '30 days' => DateTime.now().subtract(const Duration(days: 30)),
      _ => null,
    };
    final orders = requestedId != null
        ? allOrders.where((order) => order.id == requestedId).toList()
        : allOrders
              .where((order) {
                if (rangeStart != null &&
                    order.createdAt.isBefore(rangeStart)) {
                  return false;
                }
                if (searchQuery.isEmpty) return true;
                return order.id.toLowerCase().contains(searchQuery) ||
                    order.shopName.toLowerCase().contains(searchQuery) ||
                    order.items.any(
                      (item) =>
                          item.item.name.toLowerCase().contains(searchQuery),
                    );
              })
              .toList(growable: false);

    if (orders.isEmpty) {
      if (_loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        appBar: AppBar(
          backgroundColor: AppColors.obsidianCanvas,
          title: Text(
            'CAMPUS ORDERS & QR PASS',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.goldChampagne,
              letterSpacing: 1.2,
            ),
          ),
          actions: [
            if (!session.isDemo)
              IconButton(
                tooltip: 'Counter purchase history and identity QR',
                onPressed: _openCounterCenter,
                icon: const Icon(
                  Icons.point_of_sale_rounded,
                  color: AppColors.goldPrimary,
                ),
              ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                size: 64,
                color: AppColors.goldChampagne,
              ),
              if (session.isDemo) const DemoModeBanner(),
              const SizedBox(height: 16),
              Text(
                requestedId != null
                    ? 'Order unavailable'
                    : searchQuery.isNotEmpty
                    ? 'No matching orders'
                    : _refreshError != null
                    ? 'Order history could not be refreshed'
                    : 'No Campus Orders Yet',
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                requestedId != null
                    ? 'This order is unavailable for this account.'
                    : searchQuery.isNotEmpty
                    ? 'Try a different search or date range.'
                    : _refreshError != null
                    ? 'Check your connection and retry. Orders are never simulated.'
                    : session.isDemo
                    ? 'Demo orders created on this device will appear here. They are not sent to a shop.'
                    : backendConfigured
                    ? 'Orders placed with your account will appear here.'
                    : 'Order history is unavailable until the campus backend is configured.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              if (_refreshError != null) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _loading ? null : _refreshOrders,
                  child: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final activeOrder = orders[_selectedOrderIndex.clamp(0, orders.length - 1)];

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
          onPressed: () {
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          },
        ),
        title: Text(
          widget.orderId == null ? 'ORDERS & QR PICKUP PASS' : 'ORDER DETAILS',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          if (widget.orderId == null && !session.isDemo)
            IconButton(
              tooltip: 'Counter purchase history and identity QR',
              onPressed: _openCounterCenter,
              icon: const Icon(
                Icons.point_of_sale_rounded,
                color: AppColors.goldPrimary,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshOrders,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              if (session.isDemo) const DemoModeBanner(),
              if (_refreshError != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cloud_off_outlined),
                    title: const Text('Showing last confirmed order data'),
                    subtitle: const Text(
                      'Refresh failed. The screen will retry automatically.',
                    ),
                    trailing: IconButton(
                      tooltip: 'Retry now',
                      onPressed: _loading ? null : _refreshOrders,
                      icon: const Icon(Icons.refresh),
                    ),
                  ),
                ),
              if (widget.orderId == null) ...[
                TextField(
                  controller: _historySearchController,
                  onChanged: (_) => setState(() => _selectedOrderIndex = 0),
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search orders, shops, or items',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.goldChampagne,
                    ),
                    filled: true,
                    fillColor: AppColors.charcoalCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['All', 'Today', '7 days', '30 days'].map((range) {
                    final selected = _historyRange == range;
                    return ChoiceChip(
                      label: Text(range),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        _historyRange = range;
                        _selectedOrderIndex = 0;
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
              ],
              // Order Selector Pill Rail (if multiple orders exist)
              if (orders.length > 1)
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: orders.length,
                    itemBuilder: (context, idx) {
                      final isSelected = idx == _selectedOrderIndex;
                      final ord = orders[idx];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: isSelected,
                          label: Text(ord.id),
                          selectedColor: AppColors.goldPrimary,
                          backgroundColor: AppColors.charcoalCard,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? const Color(0xFF141208)
                                : AppColors.goldChampagne,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (val) {
                            HapticsService.selectionClick();
                            setState(() => _selectedOrderIndex = idx);
                          },
                        ),
                      );
                    },
                  ),
                ),
              if (orders.length > 1) const SizedBox(height: 12),

              _buildOrderReferenceCard(activeOrder),
              if (activeOrder.status == OrderStatus.readyForPickup) ...[
                const SizedBox(height: 16),
                _buildPickupPass(activeOrder),
              ],
              if (activeOrder.status == OrderStatus.pendingAcceptance &&
                  backendConfigured) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _cancelOrder(activeOrder),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel order request'),
                ),
              ],
              const SizedBox(height: 16),

              // 2. Live Order Timeline Progress
              _buildLiveOrderTimelineCard(activeOrder),
              if (activeOrder.isDelivery) ...[
                const SizedBox(height: 16),
                _buildDeliveryTrackingCard(
                  activeOrder,
                  _deliveryAssignments[activeOrder.id],
                ),
              ],
              const SizedBox(height: 16),

              // 3. Order Items Summary
              _buildOrderItemsCard(activeOrder),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderReferenceCard(Order order) {
    return LuxeCard(
      backgroundColor: AppColors.charcoalElevated,
      borderColor: AppColors.goldPrimary.withValues(alpha: 0.35),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ORDER REFERENCE',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.goldChampagne,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '#${order.id}',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.shopName,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Text(
            'Created ${order.createdAt.toLocal()}',
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            order.paymentMethod == 'demo_simulation'
                ? 'Payment: DEMO SIMULATION · not paid'
                : 'Payment: ${order.paymentStatus.toUpperCase()} · ${switch (order.paymentMethod) {
                    'cash_at_pickup' => 'Cash at pickup',
                    'cash_at_counter' => 'Cash at counter',
                    'online' => 'Online',
                    _ => 'Payment method unavailable',
                  }}',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (order.refundStatus != RefundStatus.notApplicable) ...[
            const SizedBox(height: 4),
            Text(
              'Refund status recorded: ${order.refundStatus.name.toUpperCase()} · ₹${order.refundAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.goldChampagne,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (order.refundStatus == RefundStatus.processed &&
                order.paymentMethod == 'online') ...[
              const SizedBox(height: 3),
              const Text(
                'This record does not independently confirm payment-provider settlement.',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 11),
              ),
            ],
          ],
          const SizedBox(height: 4),
          Text(
            'Current status: ${order.status.displayTitle}',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (order.statusUpdatedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Updated ${order.statusUpdatedAt!.toLocal()}',
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            order.paymentMethod == 'demo_simulation'
                ? 'This sample order is local to this device. No shop or payment service was contacted.'
                : 'Order completion and pickup verification must be confirmed by the shop.',
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildPickupPass(Order order) {
    final expiry = order.pickupExpiresAt;
    final valid = order.hasUsablePickupPassAt(DateTime.now());
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 18,
      child: Column(
        children: [
          Text(
            'PICKUP PASS',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.goldChampagne,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          if (valid)
            QrImageView(
              data: order.pickupToken,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: const Color(0xFFFFFFFF),
              errorCorrectionLevel: QrErrorCorrectLevel.Q,
            )
          else
            const Icon(
              Icons.qr_code_2_rounded,
              size: 72,
              color: AppColors.textTertiary,
            ),
          const SizedBox(height: 10),
          Text(
            valid
                ? 'Show this pass to staff at ${order.shopName}. It can be redeemed once.'
                : order.pickupRedeemedAt != null
                ? 'This pickup pass has already been redeemed.'
                : order.paymentStatus != 'paid'
                ? 'Pay at the shop counter when the order is ready. Staff will activate your pickup pass after confirming cash.'
                : 'A valid pass is not available. Refresh order status or contact the shop.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          if (valid) ...[
            const SizedBox(height: 6),
            Text(
              'Expires ${expiry!.toLocal()}',
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _cancelOrder(Order order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: const Text(
          'You can cancel only while the shop has not responded.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep order'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(supabaseCampusRepositoryProvider)
          .cancelStudentOrder(order.id);
      await _refreshOrders();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Order request cancelled.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not cancel order: $error')));
    }
  }

  Widget _buildDeliveryTrackingCard(
    Order order,
    DeliveryAssignment? assignment,
  ) => LuxeCard(
    backgroundColor: AppColors.charcoalCard,
    borderRadius: 18,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CAMPUS DELIVERY',
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Destination: ${order.deliveryLocation ?? 'Not provided by the service'}',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          assignment == null
              ? 'The shop has not assigned a delivery partner yet.'
              : 'Assignment status: ${assignment.status.label}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        if (assignment?.partnerId != null) ...[
          const SizedBox(height: 4),
          Text(
            'Partner reference: ${assignment!.partnerId}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
        if (assignment != null && assignment.history.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'Delivery history',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.goldChampagne,
            ),
          ),
          const SizedBox(height: 4),
          ...assignment.history.map((event) {
            final occurredAt = event.occurredAt.toLocal();
            final time =
                '${occurredAt.day}/${occurredAt.month}/${occurredAt.year} '
                '${occurredAt.hour.toString().padLeft(2, '0')}:'
                '${occurredAt.minute.toString().padLeft(2, '0')}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                '${event.action.replaceAll('_', ' ')} • $time',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 8),
        const Text(
          'Location updates are not available. Delivery completion requires the student handoff code.',
          style: TextStyle(
            color: AppColors.textTertiary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    ),
  );

  Widget _buildLiveOrderTimelineCard(Order order) {
    final progress = order.status.stepIndex;
    final isDemo = order.paymentMethod == 'demo_simulation';
    final terminalStatus = {
      OrderStatus.rejected,
      OrderStatus.expired,
      OrderStatus.cancelled,
      OrderStatus.failed,
    }.contains(order.status);
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDemo ? 'DEMO ORDER SIMULATION' : 'ORDER STATUS',
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 1.2,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isDemo
                ? 'Local sample status: ${order.status.displayTitle}'
                : 'Latest confirmed status: ${order.status.displayTitle}',
            style: const TextStyle(
              color: AppColors.goldChampagne,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!isDemo && order.statusUpdatedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Updated ${order.statusUpdatedAt!.toLocal()}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (isDemo)
            const Text(
              'No shop was notified and this order will not receive server updates.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
          if (terminalStatus)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                switch (order.status) {
                  OrderStatus.rejected => 'The shop rejected this request. Contact the shop or choose another.',
                  OrderStatus.expired =>
                    'The shop did not respond before the deadline.',
                  OrderStatus.cancelled => 'This order was cancelled.',
                  OrderStatus.failed => 'This order could not be completed.',
                  _ => '',
                },
                style: const TextStyle(color: AppColors.nonVegRed, height: 1.4),
              ),
            ),
          _buildTimelineStep(
            title: isDemo ? 'Demo order saved' : 'Order Placed',
            subtitle: isDemo
                ? 'Saved locally on this device'
                : 'Submitted to ${order.shopName}',
            isDone: true,
            isCurrent: false,
          ),
          _buildTimelineStep(
            title: isDemo
                ? 'No shop confirmation'
                : 'Waiting for Shop Confirmation',
            subtitle: isDemo
                ? 'This sample will not progress or reach a shop'
                : 'The shop must accept the request',
            isDone: progress > 0,
            isCurrent: order.status == OrderStatus.pendingAcceptance,
          ),
          _buildTimelineStep(
            title: 'Accepted',
            subtitle: 'Shop confirmed the order',
            isDone: progress >= 1,
            isCurrent: order.status == OrderStatus.accepted,
          ),
          _buildTimelineStep(
            title: 'Preparing',
            subtitle: 'Preparation is confirmed by the shop',
            isDone: progress >= 2,
            isCurrent: order.status == OrderStatus.preparing,
          ),
          _buildTimelineStep(
            title: order.isDelivery
                ? 'Delivery in progress'
                : 'Ready for Pickup',
            subtitle: order.isDelivery
                ? 'Delivery status depends on an assigned partner'
                : 'The shop marks this when the order is ready',
            isDone: progress >= 3,
            isCurrent:
                order.status == OrderStatus.readyForPickup ||
                order.status == OrderStatus.outForDelivery,
          ),
          _buildTimelineStep(
            title: 'Completed',
            subtitle: 'Completion is recorded by the authorized workflow',
            isDone: order.status == OrderStatus.completed,
            isCurrent: false,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isCurrent,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isDone
                    ? AppColors.goldPrimary
                    : AppColors.charcoalElevated,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCurrent
                      ? AppColors.goldChampagne
                      : (isDone
                            ? AppColors.goldPrimary
                            : AppColors.surfaceBorder),
                  width: isCurrent ? 2 : 1,
                ),
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 12, color: Color(0xFF141208))
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: isDone
                    ? AppColors.goldPrimary.withValues(alpha: 0.6)
                    : AppColors.surfaceBorder,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isCurrent || isDone
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: isCurrent || isDone
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItemsCard(Order order) {
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ORDER #${order.id}',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '₹${order.totalAmount.toStringAsFixed(0)}',
                style: AppTypography.priceMedium,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: AppColors.surfaceBorder, height: 1),
          const SizedBox(height: 8),

          ...order.items.map((ci) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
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
          const SizedBox(height: 12),
          if (order.status == OrderStatus.completed) ...[
            const SizedBox(height: 8),
            LuxeButton(
              label: 'REORDER ITEMS',
              height: 36,
              onPressed: () => _handleReorder(order),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handleReorder(Order order) async {
    if (ref.read(supabaseAuthServiceProvider).currentSession.isDemo ||
        order.status != OrderStatus.completed) {
      return;
    }
    final repository = ref.read(supabaseCampusRepositoryProvider);
    if (!repository.isSupabaseInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Reorder review needs a current campus catalog connection.',
          ),
        ),
      );
      return;
    }
    try {
      final catalog = await repository.fetchMenuItemsForShop(order.shopId);
      if (catalog.any((item) => item.shopId != order.shopId)) {
        throw const FormatException(
          'The catalog response included another shop.',
        );
      }
      final plan = ReorderReviewPlan.fromOrder(order, catalog);
      if (!mounted) return;
      await context.push(AppRoutes.reorderReview, extra: plan);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not validate this reorder: $error')),
      );
    }
  }
}
