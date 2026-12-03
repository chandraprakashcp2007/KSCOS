import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/haptics_service.dart';
import '../../core/services/owner_demo_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_sheet.dart';
import '../../shared/models/cart_item.dart';
import '../../shared/models/menu_item.dart';
import '../../shared/models/shop.dart';
import '../../shared/models/pickup_qr_token.dart';
import '../../shared/providers/campus_providers.dart';
import '../../shared/repositories/catalog_cache.dart';
import '../../shared/repositories/supabase_campus_repository.dart';
import 'counter_transaction_history_sheet.dart';
import '../owner/pickup_qr_scanner_dialog.dart';

/// In-Store POS Counter Billing & Thermal Receipt Preview for KSCOS
class PosBillingScreen extends ConsumerStatefulWidget {
  const PosBillingScreen({super.key});

  @override
  ConsumerState<PosBillingScreen> createState() => _PosBillingScreenState();
}

class _PosBillingScreenState extends ConsumerState<PosBillingScreen> {
  final List<CartItem> _posCart = [];
  final double _discountAmount = 0.0;
  final TextEditingController _studentClaimTokenCtrl = TextEditingController();
  String _counterSaleIdempotencyKey = const Uuid().v4();
  bool _isRecordingSale = false;

  @override
  void dispose() {
    _studentClaimTokenCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanStudentIdentity() async {
    final token = await showDialog<String>(
      context: context,
      builder: (_) => const PickupQrScannerDialog(allowStudentIdentity: true),
    );
    if (!mounted || token == null) return;
    if (!PickupQrToken.isStudentClaim(token)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Scan a student identity QR, not a pickup QR.'),
        ),
      );
      return;
    }
    setState(() => _studentClaimTokenCtrl.text = token);
  }

  double get _subtotal => _posCart.fold(0.0, (sum, ci) => sum + ci.totalPrice);
  double get _grandTotal => (_subtotal - _discountAmount).clamp(0.0, 99999.0);

  void _addItemToPosCart(MenuItem item) {
    if (!item.isAvailable || !item.price.isFinite || item.price < 0) {
      return;
    }
    final index = _posCart.indexWhere((ci) => ci.item.id == item.id);
    if (index >= 0 && _posCart[index].quantity >= 99) return;

    HapticsService.selectionClick();
    setState(() {
      if (index >= 0) {
        final existing = _posCart[index];
        _posCart[index] = existing.copyWith(quantity: existing.quantity + 1);
      } else {
        _posCart.add(CartItem(item: item, quantity: 1));
      }
    });
  }

  void _updateQuantity(int index, int delta) {
    final ci = _posCart[index];
    final newQty = ci.quantity + delta;
    if (newQty > 99 || (delta > 0 && !ci.item.isAvailable)) return;

    HapticsService.lightImpact();
    setState(() {
      if (newQty <= 0) {
        _posCart.removeAt(index);
      } else {
        _posCart[index] = ci.copyWith(quantity: newQty);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final shops = ref.watch(campusShopsProvider);
    final demoSession = ref.watch(ownerDemoSessionProvider);
    final assignedShopId =
        demoSession?.shopId ??
        ref.watch(authenticatedUserSessionProvider).assignedShopId;
    final matchingShops = shops
        .where((shop) => shop.id == assignedShopId)
        .toList();
    if (matchingShops.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('POS access unavailable')),
        body: const Center(
          child: Text(
            'This account has no assigned shop for counter operations.',
          ),
        ),
      );
    }
    final activeShop = matchingShops.first;
    final menuCatalogAsync = demoSession == null
        ? ref.watch(cachedShopMenuItemsProvider(activeShop.id))
        : null;
    final catalogSnapshot = menuCatalogAsync?.asData?.value;
    final menuItems = demoSession == null
        ? catalogSnapshot?.source == CatalogSource.fixture
              ? const <MenuItem>[]
              : catalogSnapshot?.items ?? const <MenuItem>[]
        : ref
              .watch(ownerDemoStoreProvider)
              .items
              .where((item) => item.shopId == activeShop.id && item.isAvailable)
              .toList();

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
          'COUNTER POS BILLING',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Counter transaction history',
            onPressed: demoSession != null
                ? null
                : () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) =>
                        CounterTransactionHistorySheet(shopId: activeShop.id),
                  ),
            icon: const Icon(
              Icons.history_rounded,
              color: AppColors.goldChampagne,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: KscosBadge(
                label: demoSession == null
                    ? '58mm / 80mm ESC/POS Sim'
                    : 'LOCAL DEMO · NOT SECURE',
                textColor: AppColors.goldChampagne,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            // Left Column: Quick Tap Catalogue Grid
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.charcoalCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: const TextField(
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          icon: Icon(
                            Icons.search_rounded,
                            color: AppColors.goldChampagne,
                            size: 18,
                          ),
                          hintText: 'Quick search POS catalogue...',
                          hintStyle: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 12,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),

                  if (demoSession == null && menuCatalogAsync != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: menuCatalogAsync.when(
                        data: (snapshot) {
                          if (snapshot.source == CatalogSource.fixture) {
                            return const Text(
                              'Sample catalog is not available for POS operations.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textSecondary),
                            );
                          }
                          if (snapshot.source == CatalogSource.cache) {
                            return const Text(
                              'Showing saved catalog data · may be stale.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textSecondary),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (_, _) => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Text(
                                'Shop catalog unavailable.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => ref.invalidate(
                                cachedShopMenuItemsProvider(activeShop.id),
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child:
                        menuCatalogAsync != null &&
                            !menuCatalogAsync.hasValue &&
                            menuCatalogAsync.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 1.3,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                            itemCount: menuItems.length,
                            itemBuilder: (context, index) {
                              final item = menuItems[index];
                              return LuxeCard(
                                backgroundColor: AppColors.charcoalCard,
                                borderRadius: 14,
                                padding: const EdgeInsets.all(10),
                                onTap: () => _addItemToPosCart(item),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '₹${item.price.toStringAsFixed(0)}',
                                          style: AppTypography.priceMedium
                                              .copyWith(fontSize: 14),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: AppColors.goldPrimary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.add,
                                            size: 14,
                                            color: Color(0xFF141208),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            // Vertical Divider
            const VerticalDivider(color: AppColors.surfaceBorder, width: 1),

            // Right Column: Active POS Counter Cart & Bill
            Expanded(
              flex: 2,
              child: Container(
                color: AppColors.graphiteSurface,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COUNTER BILL',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.goldChampagne,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: _studentClaimTokenCtrl,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Verified student link (optional)',
                        hintText: 'Scan the student’s live identity QR',
                        labelStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        isDense: true,
                        suffixIcon: IconButton(
                          tooltip: 'Scan student identity QR',
                          onPressed: _scanStudentIdentity,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Cart Items List
                    Expanded(
                      child: _posCart.isEmpty
                          ? const Center(
                              child: Text(
                                'Tap catalogue to add items',
                                style: TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: _posCart.length,
                              itemBuilder: (context, idx) {
                                final ci = _posCart[idx];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ci.item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _updateQuantity(idx, -1),
                                        child: const Icon(
                                          Icons.remove_circle_outline,
                                          size: 18,
                                          color: AppColors.goldChampagne,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        child: Text(
                                          '${ci.quantity}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _updateQuantity(idx, 1),
                                        child: const Icon(
                                          Icons.add_circle_outline,
                                          size: 18,
                                          color: AppColors.goldChampagne,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '₹${ci.totalPrice.toStringAsFixed(0)}',
                                        style: AppTypography.priceSmall
                                            .copyWith(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),

                    const Divider(color: AppColors.surfaceBorder, height: 1),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '₹${_grandTotal.toStringAsFixed(0)}',
                          style: AppTypography.priceMedium.copyWith(
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    if (demoSession == null)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Receipt preview only. POS transaction recording is not connected.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),

                    LuxeButton(
                      label: 'PRINT RECEIPT',
                      icon: Icons.print_rounded,
                      height: 40,
                      onPressed: _posCart.isEmpty
                          ? null
                          : () => _showThermalReceiptPreview(activeShop),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showThermalReceiptPreview(Shop shop) {
    final isDemo = ref.read(ownerDemoSessionProvider) != null;

    LuxeSheet.show(
      context: context,
      title: '58mm Thermal Receipt Preview',
      builder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Simulated Thermal Paper Roll
            Container(
              width: 260,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFF0),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    '============================',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    shop.name.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                  const Text(
                    'KIOT CAMPUS COUNTER POS',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    'DATE: ${DateTime.now().toString().substring(0, 16)}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    'REF: ${_studentClaimTokenCtrl.text.isEmpty ? 'WALKIN-GUEST' : 'VERIFIED STUDENT'}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9,
                      color: Colors.black54,
                    ),
                  ),
                  const Text(
                    '----------------------------',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Colors.black,
                    ),
                  ),

                  ..._posCart.map((ci) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${ci.quantity}x ${ci.item.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Text(
                            '₹${ci.totalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const Text(
                    '----------------------------',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Colors.black,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL:',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '₹${_grandTotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    '============================',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'THANK YOU • ENJOY YOUR FOOD',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xCC000000),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Architecture Note: ESC/POS bluetooth printer commands simulated above.',
              style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 16),

            LuxeButton(
              label: isDemo
                  ? 'RECORD LOCAL DEMO SALE'
                  : 'CONFIRM CASH & ISSUE QR',
              onPressed: isDemo
                  ? () {
                      final recorded = ref
                          .read(ownerDemoStoreProvider.notifier)
                          .recordCounterSale(List<CartItem>.from(_posCart));
                      if (!recorded) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Sale rejected: check item availability and stock.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      HapticsService.successBurst();
                      setState(() => _posCart.clear());
                      Navigator.pop(sheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Demo sale recorded locally; inventory and demo totals updated.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  : _isRecordingSale
                  ? null
                  : () => _recordCounterCashSale(shop, sheetContext),
            ),
          ],
        );
      },
    );
  }

  Future<void> _recordCounterCashSale(
    Shop shop,
    BuildContext sheetContext,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm cash received'),
        content: Text(
          'Confirm that ₹${_grandTotal.toStringAsFixed(2)} was physically received for this sale at ${shop.name}. '
          'The server will verify current prices and stock before creating the paid receipt.',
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
    if (confirmed != true || !mounted || _posCart.isEmpty) return;
    final studentLinked = _studentClaimTokenCtrl.text.trim().isNotEmpty;

    setState(() => _isRecordingSale = true);
    try {
      final receipt = await ref
          .read(supabaseCampusRepositoryProvider)
          .createCounterCashSale(
            shopId: shop.id,
            items: List<CartItem>.unmodifiable(_posCart),
            idempotencyKey: _counterSaleIdempotencyKey,
            studentClaimToken: _studentClaimTokenCtrl.text.isEmpty
                ? null
                : _studentClaimTokenCtrl.text,
          );
      if (!mounted) return;
      setState(() {
        _posCart.clear();
        _studentClaimTokenCtrl.clear();
        _counterSaleIdempotencyKey = const Uuid().v4();
        _isRecordingSale = false;
      });
      if (sheetContext.mounted) Navigator.pop(sheetContext);
      HapticsService.successBurst();
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Cash sale recorded'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QrImageView(
                data: receipt.qrToken,
                version: QrVersions.auto,
                size: 220,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 12),
              Text('Transaction ${receipt.transactionId}'),
              Text('Server total: ₹${receipt.amount.toStringAsFixed(2)}'),
              Text('Cash · expires ${receipt.qrExpiresAt.toLocal()}'),
              const SizedBox(height: 8),
              Text(
                studentLinked
                    ? 'This receipt is linked to the verified student account. Shop staff must redeem it once when handing over the items.'
                    : 'Show this QR to the walk-in customer as their receipt. Shop staff must redeem it once when handing over the items.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isRecordingSale = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sale was not confirmed by the campus service: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
