import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/models/menu_item.dart';
import '../services/haptics_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'luxe_card.dart';
import '../../shared/repositories/wishlist_repository.dart';

/// Machined Menu Item Card in "Black & Gold Luxe" aesthetic
class MenuItemCard extends ConsumerWidget {
  final MenuItem item;
  final VoidCallback onAddToCart;
  final int currentCartQuantity;
  final VoidCallback? onTap;

  const MenuItemCard({
    super.key,
    required this.item,
    required this.onAddToCart,
    this.currentCartQuantity = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved =
        ref
            .watch(wishlistProvider)
            .asData
            ?.value
            .any((saved) => saved.id == item.id) ??
        false;
    return LuxeCard(
      onTap: onTap,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      borderRadius: 18.0,
      backgroundColor: AppColors.charcoalCard,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Item details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Veg / Non-Veg Indicator + Category Tag
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: item.isVeg
                              ? AppColors.vegGreen
                              : AppColors.nonVegRed,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: item.isVeg
                              ? AppColors.vegGreen
                              : AppColors.nonVegRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.category.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.goldChampagne,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Dish Name
                Text(
                  item.name,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),

                // Price in Tabular Gold Figure
                Text(
                  '₹${item.price.toStringAsFixed(0)}',
                  style: AppTypography.priceMedium.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),

                // Description
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Right: Image with Machined Border & Tactile Add Button
          Column(
            children: [
              Hero(
                tag: 'menu_item_img_${item.id}',
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.surfaceBorder,
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: CachedNetworkImage(
                      imageUrl: item.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColors.charcoalElevated,
                        child: const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.charcoalElevated,
                        child: const Icon(
                          Icons.fastfood,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 30,
                child: IconButton(
                  tooltip: isSaved ? 'Remove from saved items' : 'Save item',
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    HapticsService.lightImpact();
                    try {
                      await ref.read(wishlistProvider.notifier).toggle(item);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not update saved items.'),
                          ),
                        );
                      }
                    }
                  },
                  icon: Icon(
                    isSaved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isSaved
                        ? AppColors.nonVegRed
                        : AppColors.textSecondary,
                    size: 19,
                  ),
                ),
              ),

              // Add / In Cart Button with Haptic feedback
              SizedBox(
                width: 96,
                height: 32,
                child: ElevatedButton(
                  onPressed: () {
                    HapticsService.lightImpact();
                    onAddToCart();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentCartQuantity > 0
                        ? AppColors.goldPrimary
                        : AppColors.charcoalElevated,
                    foregroundColor: currentCartQuantity > 0
                        ? const Color(0xFF141208)
                        : AppColors.goldChampagne,
                    side: BorderSide(
                      color: AppColors.goldPrimary.withValues(alpha: 0.6),
                      width: 1.0,
                    ),
                    padding: EdgeInsets.zero,
                    elevation: currentCartQuantity > 0 ? 4 : 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    currentCartQuantity > 0
                        ? '$currentCartQuantity IN CART'
                        : 'ADD +',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: currentCartQuantity > 0
                          ? const Color(0xFF141208)
                          : AppColors.goldChampagne,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
