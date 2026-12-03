import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/menu_item.dart';
import '../models/shop.dart';
import 'catalog_cache.dart';

class CampusCatalogEntry {
  const CampusCatalogEntry({
    required this.shop,
    required this.item,
    required this.source,
  });

  final Shop shop;
  final MenuItem item;
  final CatalogSource source;
}

final searchableCampusCatalogProvider =
    FutureProvider<List<CampusCatalogEntry>>((ref) async {
      final repository = ref.watch(cachedCatalogRepositoryProvider);
      final shops = await repository.loadShops();
      final entries = <CampusCatalogEntry>[];
      for (final shop in shops.items) {
        final catalog = await repository.loadMenuItems(shop.id);
        entries.addAll(
          catalog.items.map(
            (item) => CampusCatalogEntry(
              shop: shop,
              item: item,
              source: catalog.source,
            ),
          ),
        );
      }
      return List.unmodifiable(deduplicateCampusCatalogEntries(entries));
    });

/// Validates item ownership and keeps the first record for each shop/item pair.
List<CampusCatalogEntry> deduplicateCampusCatalogEntries(
  Iterable<CampusCatalogEntry> entries,
) {
  final seenByShop = <String, Set<String>>{};
  final unique = <CampusCatalogEntry>[];
  for (final entry in entries) {
    if (entry.item.shopId != entry.shop.id) {
      throw FormatException(
        'Catalog item ${entry.item.id} does not belong to shop ${entry.shop.id}.',
      );
    }
    final seenItemIds = seenByShop.putIfAbsent(entry.shop.id, () => <String>{});
    if (seenItemIds.add(entry.item.id)) unique.add(entry);
  }
  return List.unmodifiable(unique);
}

List<CampusCatalogEntry> searchCampusCatalog(
  Iterable<CampusCatalogEntry> catalog, {
  required String query,
  bool availableOnly = false,
  bool vegetarianOnly = false,
  double? maximumPrice,
}) {
  final normalized = query.trim().toLowerCase();
  return catalog
      .where((entry) {
        final item = entry.item;
        if (normalized.isNotEmpty &&
            !item.name.toLowerCase().contains(normalized) &&
            !item.description.toLowerCase().contains(normalized) &&
            !item.category.toLowerCase().contains(normalized) &&
            !entry.shop.name.toLowerCase().contains(normalized)) {
          return false;
        }
        if (availableOnly && (!item.isAvailable || !entry.shop.isOpen)) {
          return false;
        }
        if (vegetarianOnly &&
            (entry.shop.type == ShopType.xeroxCentre ||
                entry.shop.type == ShopType.stationeryShop ||
                !item.isVeg)) {
          return false;
        }
        if (maximumPrice != null && item.price > maximumPrice) return false;
        return true;
      })
      .toList(growable: false);
}
