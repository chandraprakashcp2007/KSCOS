import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/haptics_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_chip.dart';
import '../../core/widgets/luxe_sheet.dart';
import '../../shared/providers/campus_providers.dart';
import '../../shared/repositories/catalog_cache.dart';
import '../../shared/repositories/catalog_search.dart';

class SmartSearchSheet extends ConsumerStatefulWidget {
  const SmartSearchSheet({super.key});

  static void show(BuildContext context) {
    LuxeSheet.show(
      context: context,
      title: 'CAMPUS SEARCH',
      builder: (_) => const SmartSearchSheet(),
    );
  }

  @override
  ConsumerState<SmartSearchSheet> createState() => _SmartSearchSheetState();
}

class _SmartSearchSheetState extends ConsumerState<SmartSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _availableOnly = false;
  bool _vegetarianOnly = false;
  double? _maxPrice;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(searchableCampusCatalogProvider);
    final loadedCatalog = catalog.asData?.value;
    final List<CampusCatalogEntry> matches = loadedCatalog == null
        ? const <CampusCatalogEntry>[]
        : searchCampusCatalog(
            loadedCatalog,
            query: _query,
            availableOnly: _availableOnly,
            vegetarianOnly: _vegetarianOnly,
            maximumPrice: _maxPrice,
          );

    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            autofocus: true,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              icon: const Icon(
                Icons.search_rounded,
                color: AppColors.goldChampagne,
              ),
              hintText: 'Search shops, food, products, or categories',
              hintStyle: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(
                        Icons.clear,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              LuxeChip(
                label: 'Available now',
                isSelected: _availableOnly,
                onTap: () => setState(() => _availableOnly = !_availableOnly),
              ),
              LuxeChip(
                label: 'Vegetarian',
                isSelected: _vegetarianOnly,
                onTap: () => setState(() => _vegetarianOnly = !_vegetarianOnly),
              ),
              LuxeChip(
                label: 'Under ₹50',
                isSelected: _maxPrice == 50.0,
                onTap: () =>
                    setState(() => _maxPrice = _maxPrice == 50.0 ? null : 50.0),
              ),
              LuxeChip(
                label: 'Under ₹100',
                isSelected: _maxPrice == 100.0,
                onTap: () => setState(
                  () => _maxPrice = _maxPrice == 100.0 ? null : 100.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Flexible(
            child: catalog.hasError && loadedCatalog == null
                ? _CatalogMessage(
                    icon: Icons.cloud_off_rounded,
                    message:
                        'Campus catalog is unavailable. Check your connection.',
                    actionLabel: 'Retry',
                    onAction: () =>
                        ref.invalidate(searchableCampusCatalogProvider),
                  )
                : catalog.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, _) => _CatalogMessage(
                      icon: Icons.cloud_off_rounded,
                      message: 'Campus catalog is unavailable. Check your connection.',
                      actionLabel: 'Retry',
                      onAction: () =>
                          ref.invalidate(searchableCampusCatalogProvider),
                    ),
                    data: (_) {
                      final isFiltered =
                          _query.trim().isNotEmpty ||
                          _availableOnly ||
                          _vegetarianOnly ||
                          _maxPrice != null;
                      if (!isFiltered) {
                        return const _CatalogMessage(
                          icon: Icons.travel_explore_rounded,
                          message:
                              'Search current campus shops and their catalogs.',
                        );
                      }
                      if (matches.isEmpty) {
                        return const _CatalogMessage(
                          icon: Icons.search_off_rounded,
                          message: 'No matching catalog items were found.',
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: matches.length,
                        itemBuilder: (context, index) {
                          final entry = matches[index];
                          final item = entry.item;
                          final canAdd =
                              entry.source != CatalogSource.fixture &&
                              item.isAvailable &&
                              entry.shop.isOpen &&
                              item.shopId == entry.shop.id;
                          final sourceLabel = switch (entry.source) {
                            CatalogSource.server => 'Current catalog',
                            CatalogSource.cache =>
                              'Saved catalog · may be stale',
                            CatalogSource.fixture => 'Sample catalog',
                          };
                          final tooltipText = canAdd
                              ? 'Add to cart'
                              : (entry.source == CatalogSource.fixture
                                    ? 'Sample item cannot be ordered'
                                    : (!entry.shop.isOpen
                                          ? 'Shop is closed'
                                          : 'Item unavailable'));
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: LuxeCard(
                              backgroundColor: AppColors.charcoalCard,
                              borderRadius: 12,
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          entry.shop.name,
                                          style: const TextStyle(
                                            color: AppColors.goldChampagne,
                                            fontSize: 12,
                                          ),
                                        ),
                                        Text(
                                          '₹${item.price.toStringAsFixed(2)} · ${item.category}',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                        Text(
                                          sourceLabel,
                                          style: const TextStyle(
                                            color: AppColors.textTertiary,
                                            fontSize: 10,
                                          ),
                                        ),
                                        if (!entry.shop.isOpen ||
                                            !item.isAvailable)
                                          const Text(
                                            'Currently unavailable',
                                            style: TextStyle(
                                              color: AppColors.textTertiary,
                                              fontSize: 11,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    tooltip: tooltipText,
                                    onPressed: canAdd
                                        ? () {
                                            final added = ref
                                                .read(cartProvider.notifier)
                                                .addItem(item, entry.shop.name);
                                            if (!added) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Your cart contains another shop. Clear it before switching shops.',
                                                  ),
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                ),
                                              );
                                              return;
                                            }
                                            HapticsService.successBurst();
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Added “${item.name}” from ${entry.shop.name}.',
                                                ),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        : null,
                                    icon: const Icon(
                                      Icons.add_shopping_cart_rounded,
                                    ),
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
          if (loadedCatalog != null &&
              loadedCatalog.any(
                (entry) => entry.source == CatalogSource.fixture,
              ))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Some results are sample data. They cannot be used as an order confirmation.',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 32),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}
