import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/kscos_brand_logo.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_nav_bar.dart';
import '../../core/widgets/luxe_sheet.dart';
import '../../core/widgets/creator_portfolio_link.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../core/widgets/menu_item_card.dart';
import '../ai_assistant/ai_assistant_fab.dart';
import 'campus_rush_widget.dart';
import 'smart_search_sheet.dart';
import '../../shared/models/cart_state.dart';
import '../../shared/models/shop.dart';
import '../../shared/providers/campus_providers.dart';
import '../../shared/repositories/catalog_cache.dart';
import '../../shared/repositories/notification_repository.dart';

class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  ConsumerState<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends ConsumerState<StudentHomeScreen> {
  int _currentNavIndex = 0;
  String _selectedShopId = 'shop_main_food_court';
  Timer? _catalogRefreshTimer;

  @override
  void initState() {
    super.initState();
    _catalogRefreshTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      ref.invalidate(cachedShopsProvider);
      ref.invalidate(cachedShopMenuItemsProvider(_selectedShopId));
    });
  }

  @override
  void dispose() {
    _catalogRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shopsResult = ref.watch(cachedShopsProvider);
    if (!shopsResult.hasValue) {
      if (shopsResult.isLoading) {
        return const Scaffold(
          backgroundColor: AppColors.obsidianCanvas,
          body: Center(child: CircularProgressIndicator()),
        );
      }
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        body: Center(
          child: FilledButton.icon(
            onPressed: () => ref.invalidate(cachedShopsProvider),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Campus catalog unavailable · retry'),
          ),
        ),
      );
    }
    final shops = shopsResult.requireValue.items;
    if (shops.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        body: Center(child: Text('No campus services are available.')),
      );
    }
    final activeShop = shops.firstWhere(
      (shop) => shop.id == _selectedShopId,
      orElse: () => shops.first,
    );
    final isDemo = ref.watch(supabaseAuthServiceProvider).currentSession.isDemo;
    final menuResult = ref.watch(cachedShopMenuItemsProvider(activeShop.id));
    if (!menuResult.hasValue) {
      if (menuResult.isLoading) {
        return const Scaffold(
          backgroundColor: AppColors.obsidianCanvas,
          body: Center(child: CircularProgressIndicator()),
        );
      }
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        body: Center(
          child: FilledButton.icon(
            onPressed: () =>
                ref.invalidate(cachedShopMenuItemsProvider(activeShop.id)),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Shop catalog unavailable · retry'),
          ),
        ),
      );
    }
    final activeMenuItems = menuResult.requireValue.items;
    final cartState = ref.watch(cartProvider);
    final unreadNotifications =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;

    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(cachedShopsProvider);
            ref.invalidate(cachedShopMenuItemsProvider(activeShop.id));
            await Future.wait([
              ref.read(cachedShopsProvider.future),
              ref.read(cachedShopMenuItemsProvider(activeShop.id).future),
            ]);
          },
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              if (isDemo) const SliverToBoxAdapter(child: DemoModeBanner()),
              // 1. Collapsing Luxe App Bar with Hero Handoff & Weather Chip
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      // Mini Crown Emblem with Hero Handoff from Splash
                      const Hero(
                        tag: 'kscos_brand_logo_hero',
                        child: KscosBrandLogo(
                          size: 38,
                          showTagline: false,
                          showKiotBadge: false,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'KSCOS',
                                  style: AppTypography.titleLarge.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2.0,
                                    color: AppColors.brandPureWhite,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const KscosBadge(
                                  label: 'KIOT CAMPUS',
                                  textColor: AppColors.goldChampagne,
                                  borderColor: Color(0x55D4AF37),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Knowledge Institute of Technology • Salem',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        tooltip: 'Saved items',
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          color: AppColors.goldChampagne,
                        ),
                        onPressed: () => context.push(AppRoutes.wishlist),
                      ),
                      IconButton(
                        tooltip: 'Profile',
                        icon: const Icon(
                          Icons.account_circle_outlined,
                          color: AppColors.goldChampagne,
                        ),
                        onPressed: () => context.push(AppRoutes.profile),
                      ),
                      const SizedBox(width: 8),

                      // Notification Button
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.charcoalElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.surfaceBorder,
                            width: 0.8,
                          ),
                        ),
                        child: IconButton(
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Icon(
                                Icons.notifications_none_rounded,
                                color: AppColors.textPrimary,
                                size: 20,
                              ),
                              if (unreadNotifications > 0)
                                Positioned(
                                  right: -7,
                                  top: -6,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppColors.nonVegRed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      unreadNotifications > 99
                                          ? '99+'
                                          : '$unreadNotifications',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: AppColors.brandPureWhite,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          tooltip: 'Notifications',
                          onPressed: () {
                            HapticsService.lightImpact();
                            context.push(AppRoutes.notifications);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    switch (menuResult.requireValue.source) {
                      CatalogSource.server =>
                        'Catalog synced with campus service',
                      CatalogSource.cache => 'OFFLINE CATALOG · prices and availability may have changed',
                      CatalogSource.fixture =>
                        'DEMO CATALOG · sample data only',
                    },
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),

              // 2. Machined Smart Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      HapticsService.lightImpact();
                      SmartSearchSheet.show(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.charcoalCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.surfaceBorder,
                          width: 0.8,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: AppColors.goldChampagne,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Search food, xerox printing, juices, lab records...',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Live Campus Rush & Activity Intelligence Widget
              const SliverToBoxAdapter(child: CampusRushWidget()),

              // 4. Campus Stalls Horizontal Selector (5 Services)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Text(
                        'CAMPUS SERVICES & STALLS',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 112,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: shops.length,
                        itemBuilder: (context, index) {
                          final shop = shops[index];
                          final isSelected = shop.id == activeShop.id;
                          return _buildShopPill(shop, isSelected);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // 5. Active Selected Stall Machined Header Card
              SliverToBoxAdapter(
                child: LuxeCard(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  padding: const EdgeInsets.all(16),
                  borderRadius: 18.0,
                  backgroundColor: AppColors.charcoalElevated,
                  borderColor: AppColors.goldPrimary.withValues(alpha: 0.3),
                  onTap: () {
                    HapticsService.lightImpact();
                    context.push(AppRoutes.shopDetailPath(activeShop.id));
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              activeShop.name,
                              style: AppTypography.titleLarge.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                fontFamily: 'serif',
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.goldPrimary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.goldPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: AppColors.goldPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${activeShop.rating} (${activeShop.totalReviews})',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.goldChampagne,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              activeShop.location,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: AppColors.goldChampagne,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            activeShop.timing,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.goldChampagne,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.vegGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Quiet • ~10m',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.vegGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(color: AppColors.surfaceBorder, height: 1),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            activeShop.type == ShopType.xeroxCentre
                                ? 'Tap to open Xerox printing tools'
                                : 'Tap to browse full menu & filters',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.goldChampagne,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                            color: AppColors.goldChampagne,
                          ),
                        ],
                      ),
                      if (activeShop.type == ShopType.xeroxCentre) ...[
                        const SizedBox(height: 10),
                        LuxeButton(
                          label: 'OPEN XEROX WIZARD (PDF/A4)',
                          icon: Icons.tune_rounded,
                          height: 38,
                          onPressed: () => context.push(AppRoutes.xeroxWizard),
                        ),
                        const SizedBox(height: 8),
                        LuxeButton(
                          label: 'MY XEROX JOBS',
                          icon: Icons.receipt_long_rounded,
                          height: 38,
                          onPressed: () => context.push(AppRoutes.xeroxJobs),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // 6. Menu Items Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AVAILABLE TODAY (${activeMenuItems.length})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Text(
                        'Fast Prep: ~10m',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.goldChampagne,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 7. Menu Items List
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = activeMenuItems[index];
                  final existingCartItem = cartState.items.where(
                    (ci) => ci.item.id == item.id,
                  );
                  final quantity = existingCartItem.isNotEmpty
                      ? existingCartItem.first.quantity
                      : 0;

                  return MenuItemCard(
                    item: item,
                    currentCartQuantity: quantity,
                    onAddToCart: () {
                      final success = ref
                          .read(cartProvider.notifier)
                          .addItem(item, activeShop.name);

                      if (!success) {
                        // Shop mismatch alert dialog
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppColors.charcoalElevated,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(
                                color: AppColors.surfaceBorder,
                              ),
                            ),
                            title: const Text(
                              'Replace Cart Items?',
                              style: TextStyle(color: AppColors.textPrimary),
                            ),
                            content: Text(
                              'Your cart already contains items from "${cartState.activeShopName}". '
                              'Orders cannot be mixed across different campus stalls. Clear cart and add from "${activeShop.name}"?',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.goldPrimary,
                                  foregroundColor: const Color(0xFF141208),
                                ),
                                onPressed: () {
                                  ref.read(cartProvider.notifier).clearCart();
                                  ref
                                      .read(cartProvider.notifier)
                                      .addItem(item, activeShop.name);
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Replace Cart'),
                              ),
                            ],
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added "${item.name}" to cart!'),
                            duration: const Duration(milliseconds: 1400),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.charcoalElevated,
                          ),
                        );
                      }
                    },
                  );
                }, childCount: activeMenuItems.length),
              ),

              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CreatorPortfolioLink(compact: true)),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                  child: Text(
                    'Welcome, ${ref.watch(supabaseAuthServiceProvider).currentSession.fullName}',
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.goldChampagne,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
      floatingActionButton: const AiAssistantFab(),
      bottomNavigationBar: LuxeNavBar(
        currentIndex: _currentNavIndex,
        cartItemCount: cartState.totalItemCount,
        onTap: (index) {
          setState(() => _currentNavIndex = index);
          if (index == 1) {
            context.push(AppRoutes.aiAssistant);
          } else if (index == 2) {
            _showCartModal(context, cartState);
          } else if (index == 3) {
            context.push(AppRoutes.orderTracking);
          } else if (index == 4) {
            context.push(AppRoutes.settings);
          }
        },
      ),
    );
  }

  Widget _buildShopPill(Shop shop, bool isSelected) {
    IconData iconData;
    switch (shop.type) {
      case ShopType.mainFoodCourt:
        iconData = Icons.restaurant_rounded;
        break;
      case ShopType.bBlockFoodCourt:
        iconData = Icons.lunch_dining_rounded;
        break;
      case ShopType.xeroxCentre:
        iconData = Icons.print_rounded;
        break;
      case ShopType.juiceShop:
        iconData = Icons.local_drink_rounded;
        break;
      case ShopType.stationeryShop:
        iconData = Icons.menu_book_rounded;
        break;
    }

    return GestureDetector(
      onTap: () {
        HapticsService.selectionClick();
        setState(() => _selectedShopId = shop.id);
      },
      child: Container(
        width: 88,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.goldPrimary.withValues(alpha: 0.16)
              : AppColors.charcoalCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.goldPrimary : AppColors.surfaceBorder,
            width: isSelected ? 1.4 : 0.8,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              iconData,
              size: 26,
              color: isSelected
                  ? AppColors.goldChampagne
                  : AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(
              shop.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? AppColors.goldChampagne
                    : AppColors.textSecondary,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCartModal(BuildContext context, CartState cartState) {
    LuxeSheet.show(
      context: context,
      title: cartState.items.isEmpty
          ? 'Your Cart'
          : 'Order from ${cartState.activeShopName}',
      trailing: cartState.items.isNotEmpty
          ? TextButton(
              onPressed: () {
                ref.read(cartProvider.notifier).clearCart();
                Navigator.pop(context);
              },
              child: const Text(
                'Clear',
                style: TextStyle(color: AppColors.nonVegRed),
              ),
            )
          : null,
      builder: (ctx) {
        if (cartState.items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 48,
                  color: AppColors.goldChampagne,
                ),
                SizedBox(height: 12),
                Text(
                  'Your Cart is Empty',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Select items from any of the 5 campus stalls to begin.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: cartState.items.length,
                itemBuilder: (context, i) {
                  final ci = cartState.items[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${ci.quantity}x ${ci.item.name}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '₹${ci.totalPrice.toStringAsFixed(0)}',
                          style: AppTypography.priceSmall,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(color: AppColors.surfaceBorder),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '₹${cartState.grandTotal.toStringAsFixed(0)}',
                  style: AppTypography.priceLarge,
                ),
              ],
            ),
            const SizedBox(height: 18),
            LuxeButton(
              label: 'PROCEED TO CHECKOUT',
              icon: Icons.arrow_forward_rounded,
              onPressed: () {
                HapticsService.successBurst();
                Navigator.pop(ctx);
                context.push(AppRoutes.checkout);
              },
            ),
          ],
        );
      },
    );
  }
}
