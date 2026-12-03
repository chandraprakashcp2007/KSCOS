import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_chip.dart';
import '../../core/widgets/luxe_sheet.dart';
import '../../core/widgets/menu_item_card.dart';
import '../../shared/models/cart_state.dart';
import '../../shared/repositories/catalog_cache.dart';
import '../../shared/models/menu_item.dart';
import '../../shared/models/shop.dart';
import '../../shared/providers/campus_providers.dart';

enum SortOption { popular, priceLowToHigh, priceHighToLow, prepTime }

/// Reusable Data-Driven Shop Screen for all 5 Campus Establishments
class ShopDetailScreen extends ConsumerStatefulWidget {
  final String shopId;

  const ShopDetailScreen({super.key, required this.shopId});

  @override
  ConsumerState<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends ConsumerState<ShopDetailScreen> {
  String _selectedCategory = 'ALL';
  bool _onlyVeg = false;
  String _searchQuery = '';
  SortOption _sortOption = SortOption.popular;
  Timer? _catalogRefreshTimer;

  @override
  void initState() {
    super.initState();
    _catalogRefreshTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      ref.invalidate(cachedShopsProvider);
      ref.invalidate(cachedShopMenuItemsProvider(widget.shopId));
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
    final menuResult = ref.watch(cachedShopMenuItemsProvider(widget.shopId));
    if ((!shopsResult.hasValue && shopsResult.isLoading) ||
        (!menuResult.hasValue && menuResult.isLoading)) {
      return const Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!shopsResult.hasValue || !menuResult.hasValue) {
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        appBar: AppBar(title: const Text('Shop catalog')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 42),
                const SizedBox(height: 12),
                const Text(
                  'Catalog is unavailable. Check your connection and retry.',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    ref.invalidate(cachedShopsProvider);
                    ref.invalidate(cachedShopMenuItemsProvider(widget.shopId));
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final shops = shopsResult.requireValue.items;
    final matchingShops = shops.where((shop) => shop.id == widget.shopId);
    if (matchingShops.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.obsidianCanvas,
        appBar: AppBar(title: const Text('Shop unavailable')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.storefront_outlined, size: 42),
                const SizedBox(height: 12),
                const Text(
                  'This shop is no longer available. Refresh the shop list and try again.',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    ref.invalidate(cachedShopsProvider);
                    ref.invalidate(cachedShopMenuItemsProvider(widget.shopId));
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final shop = matchingShops.first;
    final cartState = ref.watch(cartProvider);
    final isDemo = ref.watch(supabaseAuthServiceProvider).currentSession.isDemo;
    final allShopItems = menuResult.requireValue.items;

    // Extract unique categories for this specific stall
    final categories = ['ALL', ...allShopItems.map((i) => i.category).toSet()];

    // Apply filtering and search
    var filteredItems = allShopItems.where((item) {
      if (_selectedCategory != 'ALL' && item.category != _selectedCategory) {
        return false;
      }
      if (_onlyVeg && !item.isVeg) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return item.name.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    // Apply sorting
    switch (_sortOption) {
      case SortOption.popular:
        filteredItems.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.priceLowToHigh:
        filteredItems.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHighToLow:
        filteredItems.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.prepTime:
        filteredItems.sort(
          (a, b) =>
              a.preparationTimeMinutes.compareTo(b.preparationTimeMinutes),
        );
        break;
    }

    final isXerox = shop.type == ShopType.xeroxCentre;
    final hasItemsInCartFromThisShop =
        cartState.activeShopId == shop.id && cartState.items.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(cachedShopsProvider);
                  ref.invalidate(cachedShopMenuItemsProvider(widget.shopId));
                  await Future.wait([
                    ref.read(cachedShopsProvider.future),
                    ref.read(cachedShopMenuItemsProvider(widget.shopId).future),
                  ]);
                },
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    if (isDemo)
                      const SliverToBoxAdapter(child: DemoModeBanner()),
                    // 1. Machined Hero Header with Banner & Back Button
                    _buildSliverHeader(shop),
                    SliverToBoxAdapter(
                      child: _catalogFreshnessBanner(menuResult.requireValue),
                    ),

                    // 2. Xerox Interactive Wizard Promo Banner (if Xerox Centre)
                    if (isXerox)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: LuxeCard(
                            backgroundColor: AppColors.charcoalElevated,
                            borderColor: AppColors.goldPrimary.withValues(
                              alpha: 0.5,
                            ),
                            onTap: () {
                              HapticsService.lightImpact();
                              context.push(AppRoutes.xeroxWizard);
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.goldButtonGradient,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.tune_rounded,
                                    color: Color(0xFF141208),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Open Xerox Configuration Wizard',
                                        style: AppTypography.titleSmall
                                            .copyWith(
                                              color: AppColors.goldChampagne,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Upload PDF, pick GSM, binding & get live rate',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColors.goldChampagne,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // 3. Search Bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppColors.charcoalCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.surfaceBorder,
                              width: 0.8,
                            ),
                          ),
                          child: TextField(
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                            onChanged: (val) =>
                                setState(() => _searchQuery = val),
                            decoration: InputDecoration(
                              icon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.goldChampagne,
                                size: 20,
                              ),
                              hintText: 'Search items in ${shop.name}...',
                              hintStyle: const TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      onPressed: () =>
                                          setState(() => _searchQuery = ''),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 4. Categories & Veg Filter Horizontal Rail
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            // Veg-only toggle chip
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: LuxeChip(
                                label: 'Pure Veg',
                                isSelected: _onlyVeg,
                                leading: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: AppColors.vegGreen,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                onTap: () =>
                                    setState(() => _onlyVeg = !_onlyVeg),
                              ),
                            ),
                            // Categories
                            ...categories.map((cat) {
                              final isSelected = _selectedCategory == cat;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: LuxeChip(
                                  label: cat,
                                  isSelected: isSelected,
                                  onTap: () =>
                                      setState(() => _selectedCategory = cat),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                    // 5. Items Section Header with Sorting
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'CATALOGUE (${filteredItems.length})',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                                letterSpacing: 1.2,
                              ),
                            ),
                            GestureDetector(
                              onTap: _showSortBottomSheet,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.sort_rounded,
                                    size: 16,
                                    color: AppColors.goldChampagne,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _getSortLabel(_sortOption),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.goldChampagne,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 6. Product Cards or Empty State
                    if (filteredItems.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 48,
                            horizontal: 24,
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 48,
                                color: AppColors.goldChampagne,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No Items Found',
                                style: AppTypography.titleMedium.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Try clearing your search or filters to browse all items in this stall.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              LuxeButton(
                                label: 'Reset Filters',
                                variant: LuxeButtonVariant.outline,
                                height: 40,
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _selectedCategory = 'ALL';
                                    _onlyVeg = false;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final item = filteredItems[index];
                          final inCart = cartState.items.where(
                            (ci) => ci.item.id == item.id,
                          );
                          final qty = inCart.isNotEmpty
                              ? inCart.first.quantity
                              : 0;

                          return MenuItemCard(
                            item: item,
                            currentCartQuantity: qty,
                            onTap: () => _showProductDetailSheet(item, shop),
                            onAddToCart: () {
                              final success = ref
                                  .read(cartProvider.notifier)
                                  .addItem(item, shop.name);
                              if (!success) {
                                _showCartConflictDialog(item, shop);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Added "${item.name}" to cart!',
                                    ),
                                    duration: const Duration(
                                      milliseconds: 1400,
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: AppColors.charcoalElevated,
                                  ),
                                );
                              }
                            },
                          );
                        }, childCount: filteredItems.length),
                      ),

                    const SliverToBoxAdapter(child: SizedBox(height: 90)),
                  ],
                ),
              ),
            ),

            // Persistent Floating Bottom Cart Bar (if active shop matches)
            if (hasItemsInCartFromThisShop) _buildFloatingCartBar(cartState),
          ],
        ),
      ),
    );
  }

  Widget _catalogFreshnessBanner(CatalogSnapshot<MenuItem> catalog) {
    final message = switch (catalog.source) {
      CatalogSource.server => 'Current catalog from the campus service',
      CatalogSource.cache =>
        'OFFLINE CATALOG · prices and availability may have changed',
      CatalogSource.fixture => 'DEMO CATALOG · sample data only',
    };
    final timestamp = catalog.updatedAt;
    final suffix = catalog.source == CatalogSource.cache && timestamp != null
        ? ' · updated ${timestamp.toLocal().toString().substring(0, 16)}'
        : '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: catalog.isStale
              ? AppColors.goldPrimary.withValues(alpha: 0.12)
              : AppColors.charcoalCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Text(
          '$message$suffix',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _buildSliverHeader(Shop shop) {
    return SliverToBoxAdapter(
      child: Stack(
        children: [
          // Banner Background Image with Gradient Overlay
          SizedBox(
            height: 180,
            width: double.infinity,
            child: ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    AppColors.obsidianCanvas,
                  ],
                ).createShader(bounds);
              },
              blendMode: BlendMode.darken,
              child: CachedNetworkImage(
                imageUrl: shop.bannerUrl,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) =>
                    Container(color: AppColors.charcoalCard),
              ),
            ),
          ),

          // Top Navigation Row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.obsidianCanvas.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textPrimary,
                      size: 16,
                    ),
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.obsidianCanvas.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.goldPrimary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: AppColors.goldPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${shop.rating} (${shop.totalReviews})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldChampagne,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stall Information Card Overlay
          Positioned(
            bottom: 8,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shop.name,
                  style: AppTypography.displaySerifMedium.copyWith(
                    fontSize: 22,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      shop.location,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: AppColors.goldChampagne,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      shop.timing,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.goldChampagne,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingCartBar(CartState cartState) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.graphiteSurface,
        border: const Border(
          top: BorderSide(color: AppColors.surfaceBorder, width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${cartState.totalItemCount} ITEMS IN CART',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '₹${cartState.grandTotal.toStringAsFixed(0)}',
                style: AppTypography.priceLarge.copyWith(fontSize: 20),
              ),
            ],
          ),
          LuxeButton(
            label: 'VIEW CART & CHECKOUT',
            icon: Icons.shopping_bag_outlined,
            height: 42,
            onPressed: () {
              HapticsService.lightImpact();
              // Navigate or open cart
            },
          ),
        ],
      ),
    );
  }

  void _showProductDetailSheet(MenuItem item, Shop shop) {
    int qty = 1;

    LuxeSheet.show(
      context: context,
      title: item.name,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dish Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: CachedNetworkImage(
                      imageUrl: item.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          Container(color: AppColors.charcoalCard),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Tags Row
                Row(
                  children: [
                    KscosBadge(
                      label: item.isVeg ? 'PURE VEG' : 'NON-VEG',
                      textColor: item.isVeg
                          ? AppColors.vegGreen
                          : AppColors.nonVegRed,
                      borderColor: item.isVeg
                          ? AppColors.vegGreen
                          : AppColors.nonVegRed,
                    ),
                    const SizedBox(width: 8),
                    KscosBadge(
                      label: item.category.toUpperCase(),
                      textColor: AppColors.goldChampagne,
                    ),
                    const Spacer(),
                    Text(
                      'Prep: ~${item.preparationTimeMinutes}m',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.goldChampagne,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  item.description,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: AppColors.surfaceBorder, height: 1),
                const SizedBox(height: 16),

                // Price and Quantity Stepper
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Price per item',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        Text(
                          '₹${(item.price * qty).toStringAsFixed(0)}',
                          style: AppTypography.priceLarge,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: AppColors.goldChampagne,
                            size: 28,
                          ),
                          onPressed: () {
                            if (qty > 1) {
                              HapticsService.lightImpact();
                              setSheetState(() => qty--);
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            '$qty',
                            style: AppTypography.priceMedium.copyWith(
                              fontSize: 18,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: AppColors.goldChampagne,
                            size: 28,
                          ),
                          onPressed: () {
                            HapticsService.lightImpact();
                            setSheetState(() => qty++);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Add to Cart Button
                LuxeButton(
                  label:
                      'ADD $qty TO CART • ₹${(item.price * qty).toStringAsFixed(0)}',
                  onPressed: () {
                    HapticsService.successBurst();
                    final success = ref
                        .read(cartProvider.notifier)
                        .addItem(item, shop.name, quantity: qty);
                    Navigator.pop(sheetContext);
                    if (!success) {
                      _showCartConflictDialog(item, shop);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showCartConflictDialog(MenuItem item, Shop shop) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.charcoalElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Cart Conflict',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Your cart already contains items from another stall. Orders cannot be mixed across stalls. Clear cart and add from "${shop.name}"?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldPrimary,
              foregroundColor: const Color(0xFF141208),
            ),
            onPressed: () {
              ref.read(cartProvider.notifier).clearCart();
              ref.read(cartProvider.notifier).addItem(item, shop.name);
              Navigator.pop(ctx);
            },
            child: const Text('Clear & Add'),
          ),
        ],
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.graphiteSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SORT CATALOGUE',
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...SortOption.values.map((opt) {
                final isSelected = _sortOption == opt;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: isSelected
                        ? AppColors.goldPrimary
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    _getSortLabel(opt),
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.goldChampagne
                          : AppColors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    HapticsService.selectionClick();
                    setState(() => _sortOption = opt);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  String _getSortLabel(SortOption option) {
    switch (option) {
      case SortOption.popular:
        return 'Top Rated & Popular';
      case SortOption.priceLowToHigh:
        return 'Price: Low to High';
      case SortOption.priceHighToLow:
        return 'Price: High to Low';
      case SortOption.prepTime:
        return 'Fastest Prep Time';
    }
  }
}
