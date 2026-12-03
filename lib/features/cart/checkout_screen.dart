import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../core/services/student_demo_service.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_chip.dart';
import '../../shared/models/cart_state.dart';
import '../../shared/models/order.dart';
import '../../shared/models/order_submission.dart';
import '../../shared/providers/campus_providers.dart';
import '../../shared/repositories/pending_order_queue.dart';
import '../../shared/repositories/supabase_campus_repository.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String _selectedTimeSlot = 'Instant (~10m)';
  String _appliedCoupon = '';
  bool _isSubmitting = false;
  bool _isSyncingPending = false;
  Timer? _pendingSyncTimer;
  final TextEditingController _couponController = TextEditingController();

  final List<String> _timeSlots = const [
    'Instant (~10m)',
    '12:30 PM (Lunch Break)',
    '01:15 PM (Post Lunch)',
    '04:15 PM (Evening Break)',
  ];

  @override
  void initState() {
    super.initState();
    _pendingSyncTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _syncPendingOrders();
    });
  }

  @override
  void dispose() {
    _pendingSyncTimer?.cancel();
    _couponController.dispose();
    super.dispose();
  }

  Future<Order> _submitQueuedOperation(PendingOrderOperation operation) async {
    try {
      return await ref
          .read(supabaseCampusRepositoryProvider)
          .submitOrderRequest(
            request: operation.buildRequest(),
            shopName: operation.shopName,
            studentName: operation.studentName,
          );
    } on PostgrestException catch (error) {
      if (_isPermanentOrderRejection(error)) {
        throw PendingOrderRejected(error.message);
      }
      rethrow;
    } on AuthException catch (error) {
      throw PendingOrderRejected(error.message);
    } on FormatException catch (error) {
      throw PendingOrderRejected(error.message);
    } on ArgumentError catch (error) {
      throw PendingOrderRejected(error.message ?? 'Order request is invalid.');
    }
  }

  bool _isPermanentOrderRejection(Object error) =>
      error is PostgrestException &&
      const {
        'P0001',
        '22023',
        '23503',
        '23505',
        '23514',
        '42501',
      }.contains(error.code);

  bool _isTerminalOrderError(Object error) =>
      _isPermanentOrderRejection(error) ||
      error is AuthException ||
      error is FormatException ||
      error is ArgumentError;

  Future<void> _syncPendingOrders() async {
    if (_isSyncingPending || _isSubmitting || !mounted) return;
    final session = ref.read(supabaseAuthServiceProvider).currentSession;
    if (session.isDemo) return;
    final repository = ref.read(supabaseCampusRepositoryProvider);
    final cartKey = ref.read(cartProvider).checkoutIdempotencyKey;
    if (!session.isAuthenticated || !repository.isSupabaseInitialized) return;
    setState(() => _isSyncingPending = true);
    try {
      final queue = ref.read(pendingOrderQueueProvider);
      await queue.syncDue(
        studentId: session.userId,
        submit: _submitQueuedOperation,
      );
      if (cartKey != null) {
        ref.invalidate(pendingOrderByKeyProvider(cartKey));
        final operation = await queue.find(cartKey);
        if (operation?.status == PendingOperationStatus.completed &&
            ref.read(cartProvider).checkoutIdempotencyKey == cartKey) {
          _finishQueuedOrder(cartKey, operation!);
        }
      }
    } catch (_) {
      // Keep the durable request available for a later explicit retry.
    } finally {
      if (mounted) setState(() => _isSyncingPending = false);
    }
  }

  Future<void> _retryPendingOrder(String idempotencyKey) async {
    if (_isSubmitting || !mounted) return;
    setState(() => _isSubmitting = true);
    try {
      final queue = ref.read(pendingOrderQueueProvider);
      final operation = await queue.find(idempotencyKey);
      if (operation?.status == PendingOperationStatus.failed) {
        await queue.retryFailed(idempotencyKey);
      }
      final result = await queue.retryOne(
        idempotencyKey: idempotencyKey,
        submit: _submitQueuedOperation,
        force: true,
      );
      ref.invalidate(pendingOrderByKeyProvider(idempotencyKey));
      if (result?.status == PendingOperationStatus.completed &&
          ref.read(cartProvider).checkoutIdempotencyKey == idempotencyKey) {
        _finishQueuedOrder(idempotencyKey, result!);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The server has not confirmed this order yet. Your request is saved for another safe retry.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Retry could not be saved: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _finishQueuedOrder(
    String idempotencyKey,
    PendingOrderOperation operation,
  ) {
    if (!mounted ||
        ref.read(cartProvider).checkoutIdempotencyKey != idempotencyKey) {
      return;
    }
    ref.read(cartProvider.notifier).clearCart();
    context.go(AppRoutes.orderTracking);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Server confirmed order ${operation.serverOrderId}.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.charcoalElevated,
      ),
    );
  }

  Future<void> _submitOrder(CartState cartState) async {
    if (_isSubmitting || cartState.items.isEmpty) return;
    final session = ref.read(supabaseAuthServiceProvider).currentSession;
    if (!session.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in before placing an order.')),
      );
      return;
    }

    if (session.isDemo) {
      setState(() => _isSubmitting = true);
      try {
        final order = ref
            .read(studentDemoOrdersProvider.notifier)
            .createOrder(
              cart: cartState,
              studentId: session.userId,
              studentName: session.fullName,
            );
        ref.read(cartProvider.notifier).clearCart();
        if (!mounted) return;
        context.go(AppRoutes.orderTracking);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Demo order ${order.id} saved locally. No payment or shop order was created.',
            ),
          ),
        );
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Demo checkout could not continue: $error')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }

    setState(() => _isSubmitting = true);
    OrderSubmissionRequest? request;
    try {
      request = OrderSubmissionRequest.create(
        studentId: session.userId,
        shopId: cartState.activeShopId ?? '',
        items: cartState.items,
        couponCode: _appliedCoupon.isEmpty ? null : _appliedCoupon,
        idempotencyKey: cartState.checkoutIdempotencyKey ?? '',
      );
      final order = await ref
          .read(supabaseCampusRepositoryProvider)
          .submitOrderRequest(
            request: request,
            shopName: cartState.activeShopName ?? 'Campus Shop',
            studentName: session.fullName,
          );

      if (!mounted) return;
      ref.read(ordersProvider.notifier).placeOrder(order);
      ref.read(cartProvider.notifier).clearCart();
      context.go(AppRoutes.orderTracking);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order ${order.id} was sent to the shop. Awaiting confirmation.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.charcoalElevated,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      if (request != null) {
        try {
          final operation = await ref
              .read(pendingOrderQueueProvider)
              .enqueue(
                request: request,
                studentName: session.fullName,
                shopName: cartState.activeShopName ?? 'Campus Shop',
                initialError: error.toString(),
                retryable: !_isTerminalOrderError(error),
              );
          ref.invalidate(pendingOrderByKeyProvider(operation.idempotencyKey));
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                operation.retryable
                    ? 'Not confirmed by the server. Saved locally for a safe retry; the cart is still here.'
                    : 'The server rejected this request. It is saved for review; update the cart before submitting again.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } catch (queueError) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Order is not confirmed and could not be queued: $queueError',
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order was not confirmed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _applyCouponCode() {
    if (ref.read(supabaseAuthServiceProvider).currentSession.isDemo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Coupons are not applied in demo checkout. No discount is simulated.',
          ),
        ),
      );
      return;
    }
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a coupon code to continue.')),
      );
      return;
    }

    HapticsService.lightImpact();
    setState(() => _appliedCoupon = code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Coupon "$code" will be checked by the campus service when you submit the order.',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.charcoalElevated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final session = ref.watch(supabaseAuthServiceProvider).currentSession;
    final isDemo = session.isDemo;

    if (cartState.items.isEmpty) {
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
            onPressed: () => context.pop(),
          ),
          title: Text(
            'CHECKOUT',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.goldChampagne,
              letterSpacing: 1.2,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                size: 64,
                color: AppColors.goldChampagne,
              ),
              const SizedBox(height: 16),
              Text(
                'Your Cart is Empty',
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add items from campus stalls to proceed with checkout.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              LuxeButton(
                label: 'BROWSE CAMPUS STALLS',
                width: 240,
                onPressed: () => context.go(AppRoutes.studentHome),
              ),
            ],
          ),
        ),
      );
    }

    // Coupon eligibility and discount are computed only by the order RPC.
    // Until then, the checkout estimate must not subtract an unconfirmed amount.
    final double grandTotal = cartState.grandTotal;
    final pendingKey = cartState.checkoutIdempotencyKey;
    final pendingAsync = pendingKey == null || isDemo
        ? null
        : ref.watch(pendingOrderByKeyProvider(pendingKey));
    final pendingOperation = pendingAsync?.hasValue == true
        ? pendingAsync!.requireValue
        : null;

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
          'CHECKOUT & QR PASS',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: KscosBadge(
                label: 'Single Stall Verified',
                textColor: AppColors.vegGreen,
                borderColor: AppColors.vegGreen,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  if (isDemo)
                    const DemoModeBanner(
                      message: 'Simulated checkout only · No payment or shop order is created.',
                    ),
                  if (pendingOperation != null && !isDemo) ...[
                    _pendingOperationCard(pendingOperation),
                    const SizedBox(height: 12),
                  ],
                  // 1. Stall Info Header Card
                  LuxeCard(
                    backgroundColor: AppColors.charcoalCard,
                    borderRadius: 18,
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
                            border: Border.all(
                              color: AppColors.goldPrimary.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: AppColors.goldChampagne,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cartState.activeShopName ?? 'Campus Stall',
                                style: AppTypography.titleSmall.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${cartState.totalItemCount} Items • Single-Stall Pickup Token',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Order Items Breakdown Card
                  LuxeCard(
                    backgroundColor: AppColors.charcoalCard,
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ORDER SUMMARY',
                          style: AppTypography.labelSmall.copyWith(
                            letterSpacing: 1.0,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(
                          color: AppColors.surfaceBorder,
                          height: 1,
                        ),
                        const SizedBox(height: 8),

                        ...cartState.items.map((ci) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                // Quantity Stepper inline
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.charcoalElevated,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.surfaceBorder,
                                    ),
                                  ),
                                  child: Text(
                                    '${ci.quantity}x',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goldChampagne,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ci.item.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      if (ci.selectedOption != null) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          ci.selectedOption!,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                Text(
                                  '₹${ci.totalPrice.toStringAsFixed(0)}',
                                  style: AppTypography.priceSmall.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Time Slot Picker Card
                  LuxeCard(
                    backgroundColor: AppColors.charcoalCard,
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PICKUP TIME SLOT',
                          style: AppTypography.labelSmall.copyWith(
                            letterSpacing: 1.0,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _timeSlots.map((slot) {
                            final isSelected = _selectedTimeSlot == slot;
                            return LuxeChip(
                              label: slot,
                              isSelected: isSelected,
                              onTap: () {
                                HapticsService.selectionClick();
                                setState(() => _selectedTimeSlot = slot);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Coupon Input Card
                  LuxeCard(
                    backgroundColor: AppColors.charcoalCard,
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CAMPUS COUPONS & PROMOS',
                          style: AppTypography.labelSmall.copyWith(
                            letterSpacing: 1.0,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 42,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.charcoalElevated,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.surfaceBorder,
                                  ),
                                ),
                                child: TextField(
                                  controller: _couponController,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Enter coupon (e.g. KIOT20)',
                                    hintStyle: TextStyle(
                                      color: AppColors.textTertiary,
                                      fontSize: 12,
                                    ),
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            LuxeButton(
                              label: 'APPLY',
                              height: 42,
                              width: 80,
                              onPressed: _applyCouponCode,
                            ),
                          ],
                        ),
                        if (_appliedCoupon.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 14,
                                color: AppColors.goldChampagne,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Coupon "$_appliedCoupon" will be validated by the server. Any discount is reflected only in the confirmed order total.',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Payment is not processed by the current order backend.
                  LuxeCard(
                    backgroundColor: AppColors.charcoalCard,
                    borderRadius: 18,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.goldChampagne,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'PAYMENT',
                                style: TextStyle(
                                  color: AppColors.goldChampagne,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isDemo
                                    ? 'This checkout creates a local sample order only. No real order, payment, QR pass, or coupon is processed.'
                                    : 'Cash at pickup is available for this order. The shop will confirm the amount when it is ready; staff must confirm cash before your single-use pickup QR becomes active. Online payment is not connected.',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 6. Final Bill Breakdown Card
                  LuxeCard(
                    backgroundColor: AppColors.charcoalElevated,
                    borderColor: AppColors.goldPrimary.withValues(alpha: 0.4),
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FINAL BILL DETAILS',
                          style: AppTypography.labelSmall.copyWith(
                            letterSpacing: 1.2,
                            color: AppColors.goldChampagne,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(
                          color: AppColors.surfaceBorder,
                          height: 1,
                        ),
                        const SizedBox(height: 10),

                        _buildBillRow(
                          'Subtotal',
                          '₹${cartState.subtotal.toStringAsFixed(0)}',
                        ),
                        _buildBillRow(
                          'Campus Express Handling Fee',
                          '₹${cartState.deliveryFee.toStringAsFixed(0)}',
                        ),
                        const SizedBox(height: 8),
                        const Divider(
                          color: AppColors.surfaceBorder,
                          height: 1,
                        ),
                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Grand Total Payable',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '₹${grandTotal.toStringAsFixed(0)}',
                              style: AppTypography.priceLarge.copyWith(
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Bottom Confirm & Generate QR Pass Button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: AppColors.graphiteSurface,
                border: const Border(
                  top: BorderSide(color: AppColors.surfaceBorder, width: 0.8),
                ),
              ),
              child: LuxeButton(
                label: _isSubmitting || _isSyncingPending
                    ? 'WAITING FOR SERVER…'
                    : pendingOperation?.status ==
                          PendingOperationStatus.completed
                    ? 'VIEW CONFIRMED ORDER'
                    : pendingOperation == null
                    ? isDemo
                          ? 'CREATE DEMO ORDER'
                          : 'CONFIRM ORDER • ₹${grandTotal.toStringAsFixed(0)}'
                    : 'RETRY SAVED ORDER',
                icon: Icons.qr_code_scanner_rounded,
                isLoading: _isSubmitting || _isSyncingPending,
                onPressed: _isSubmitting || _isSyncingPending
                    ? null
                    : () {
                        HapticsService.lightImpact();
                        if (pendingOperation?.status ==
                            PendingOperationStatus.completed) {
                          context.go(AppRoutes.orderTracking);
                        } else if (pendingOperation != null) {
                          _retryPendingOrder(pendingOperation.idempotencyKey);
                        } else {
                          _submitOrder(cartState);
                        }
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pendingOperationCard(PendingOrderOperation operation) {
    final (title, message, icon) = switch (operation.status) {
      PendingOperationStatus.queued => (
        'Saved locally · not confirmed',
        'The server has not accepted this order. We will retry with the same request key; your cart stays available.',
        Icons.cloud_upload_outlined,
      ),
      PendingOperationStatus.processing => (
        'Checking with the campus service',
        'This request is being reconciled using its original idempotency key.',
        Icons.sync_rounded,
      ),
      PendingOperationStatus.failed => (
        operation.retryable
            ? 'Server confirmation is still missing'
            : 'Server rejected this request',
        operation.retryable
            ? 'The request is preserved. Retry it when your connection is stable.'
            : 'The request is preserved. Review the cart and submit a corrected order.',
        Icons.error_outline_rounded,
      ),
      PendingOperationStatus.completed => (
        'Server confirmed order ${operation.serverOrderId}',
        'Confirmed total: ₹${operation.confirmedTotal?.toStringAsFixed(2) ?? '—'}',
        Icons.verified_outlined,
      ),
    };
    return LuxeCard(
      backgroundColor: AppColors.charcoalElevated,
      borderColor: operation.status == PendingOperationStatus.completed
          ? AppColors.vegGreen
          : AppColors.goldPrimary.withValues(alpha: 0.55),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.goldChampagne),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (operation.status == PendingOperationStatus.queued ||
                    (operation.status == PendingOperationStatus.failed &&
                        operation.retryable)) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _isSubmitting || _isSyncingPending
                        ? null
                        : () => _retryPendingOrder(operation.idempotencyKey),
                    icon: const Icon(Icons.sync_rounded),
                    label: const Text('Retry saved order'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(String label, String amount, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            amount,
            style: AppTypography.priceSmall.copyWith(
              fontSize: 13,
              color: isDiscount ? AppColors.vegGreen : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
