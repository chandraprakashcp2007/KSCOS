import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/menu_item.dart';
import '../models/shop.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/services/student_demo_service.dart';
import 'supabase_campus_repository.dart';

enum CatalogSource { server, cache, fixture }

class CatalogSnapshot<T> {
  CatalogSnapshot({
    required Iterable<T> items,
    required this.source,
    required this.updatedAt,
  }) : items = List<T>.unmodifiable(items);

  final List<T> items;
  final CatalogSource source;
  final DateTime? updatedAt;

  bool get isStale => source == CatalogSource.cache;
}

class CachedCatalog<T> {
  const CachedCatalog({required this.items, required this.updatedAt});

  final List<T> items;
  final DateTime updatedAt;
}

abstract interface class CatalogCache {
  Future<CachedCatalog<Shop>?> loadShops();
  Future<void> saveShops(List<Shop> shops);
  Future<CachedCatalog<MenuItem>?> loadMenuItems(String shopId);
  Future<void> saveMenuItems(String shopId, List<MenuItem> items);
}

class SharedPreferencesCatalogCache implements CatalogCache {
  static const _shopsKey = 'catalog.shops.v1';
  static const _menuPrefix = 'catalog.menu.v1.';

  Future<SharedPreferences> get _preferences => SharedPreferences.getInstance();

  @override
  Future<CachedCatalog<Shop>?> loadShops() async {
    final prefs = await _preferences;
    return _decodeRecord<Shop>(prefs, _shopsKey, _shopFromCacheMap);
  }

  @override
  Future<void> saveShops(List<Shop> shops) async {
    final prefs = await _preferences;
    await prefs.setString(
      _shopsKey,
      _encodeRecord(shops.map(_shopToCacheMap).toList()),
    );
  }

  @override
  Future<CachedCatalog<MenuItem>?> loadMenuItems(String shopId) async {
    final prefs = await _preferences;
    return _decodeRecord<MenuItem>(
      prefs,
      _menuKey(shopId),
      _menuItemFromCacheMap,
      validate: (item) => item.shopId == shopId,
    );
  }

  @override
  Future<void> saveMenuItems(String shopId, List<MenuItem> items) async {
    if (items.any((item) => item.shopId != shopId)) {
      throw ArgumentError('A catalog cache can only contain one shop.');
    }
    final prefs = await _preferences;
    await prefs.setString(
      _menuKey(shopId),
      _encodeRecord(items.map(_menuItemToCacheMap).toList()),
    );
  }

  String _menuKey(String shopId) =>
      '$_menuPrefix${base64Url.encode(utf8.encode(shopId))}';

  Future<CachedCatalog<T>?> _decodeRecord<T>(
    SharedPreferences prefs,
    String key,
    T Function(Map<String, dynamic>) decode, {
    bool Function(T item)? validate,
  }) async {
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      final record = jsonDecode(raw);
      if (record is! Map<String, dynamic> ||
          record['items'] is! List ||
          record['updated_at'] is! String) {
        throw const FormatException('Invalid catalog cache envelope.');
      }
      final updatedAt = DateTime.tryParse(record['updated_at'] as String);
      if (updatedAt == null) {
        throw const FormatException('Invalid catalog cache timestamp.');
      }
      final items = <T>[];
      for (final rawItem in record['items'] as List) {
        if (rawItem is! Map) {
          throw const FormatException('Invalid cached catalog item.');
        }
        final item = decode(Map<String, dynamic>.from(rawItem));
        if (validate != null && !validate(item)) {
          throw const FormatException('Cached item belongs to another shop.');
        }
        items.add(item);
      }
      return CachedCatalog(
        items: List.unmodifiable(items),
        updatedAt: updatedAt.toLocal(),
      );
    } catch (_) {
      await prefs.remove(key);
      return null;
    }
  }

  String _encodeRecord(List<Map<String, dynamic>> items) => jsonEncode({
    'updated_at': DateTime.now().toUtc().toIso8601String(),
    'items': items,
  });
}

Map<String, dynamic> _shopToCacheMap(Shop shop) => {
  'id': shop.id,
  'name': shop.name,
  'type': shop.type.name,
  'location': shop.location,
  'timing': shop.timing,
  'rating': shop.rating,
  'total_reviews': shop.totalReviews,
  'is_open': shop.isOpen,
  'banner_url': shop.bannerUrl,
  'description': shop.description,
  'tags': shop.tags,
};

Shop _shopFromCacheMap(Map<String, dynamic> map) {
  final id = map['id'];
  final name = map['name'];
  final type = map['type'];
  final location = map['location'];
  final timing = map['timing'];
  final rating = map['rating'];
  final reviews = map['total_reviews'];
  final isOpen = map['is_open'];
  final bannerUrl = map['banner_url'];
  final description = map['description'];
  final tags = map['tags'];
  if (id is! String ||
      id.isEmpty ||
      name is! String ||
      name.isEmpty ||
      type is! String ||
      location is! String ||
      timing is! String ||
      rating is! num ||
      !rating.isFinite ||
      reviews is! int ||
      reviews < 0 ||
      isOpen is! bool ||
      bannerUrl is! String ||
      description is! String ||
      tags is! List ||
      tags.any((tag) => tag is! String)) {
    throw const FormatException('Cached shop data is invalid.');
  }
  final shopType = ShopType.values
      .where((value) => value.name == type)
      .firstOrNull;
  if (shopType == null) {
    throw const FormatException('Cached shop type is unknown.');
  }
  return Shop(
    id: id,
    name: name,
    type: shopType,
    location: location,
    timing: timing,
    rating: rating.toDouble(),
    totalReviews: reviews,
    isOpen: isOpen,
    bannerUrl: bannerUrl,
    description: description,
    tags: List<String>.from(tags),
  );
}

Map<String, dynamic> _menuItemToCacheMap(MenuItem item) => {
  'id': item.id,
  'shop_id': item.shopId,
  'name': item.name,
  'description': item.description,
  'price': item.price,
  'category': item.category,
  'image_url': item.imageUrl,
  'is_veg': item.isVeg,
  'is_available': item.isAvailable,
  'prep_time_minutes': item.preparationTimeMinutes,
  'rating': item.rating,
  'custom_options': item.customOptions,
};

MenuItem _menuItemFromCacheMap(Map<String, dynamic> map) {
  final id = map['id'];
  final shopId = map['shop_id'];
  final name = map['name'];
  final description = map['description'];
  final price = map['price'];
  final category = map['category'];
  final image = map['image_url'];
  final isVeg = map['is_veg'];
  final available = map['is_available'];
  final prep = map['prep_time_minutes'];
  final rating = map['rating'];
  final options = map['custom_options'];
  if (id is! String ||
      id.isEmpty ||
      shopId is! String ||
      shopId.isEmpty ||
      name is! String ||
      name.isEmpty ||
      description is! String ||
      price is! num ||
      !price.isFinite ||
      price < 0 ||
      category is! String ||
      image is! String ||
      isVeg is! bool ||
      available is! bool ||
      prep is! int ||
      prep < 0 ||
      rating is! num ||
      !rating.isFinite ||
      (options != null && options is! Map)) {
    throw const FormatException('Cached product data is invalid.');
  }
  return MenuItem(
    id: id,
    shopId: shopId,
    name: name,
    description: description,
    price: price.toDouble(),
    category: category,
    imageUrl: image,
    isVeg: isVeg,
    isAvailable: available,
    preparationTimeMinutes: prep,
    rating: rating.toDouble(),
    customOptions: options == null
        ? null
        : Map<String, dynamic>.from(options as Map),
  );
}

final catalogCacheProvider = Provider<CatalogCache>(
  (ref) => SharedPreferencesCatalogCache(),
);

final cachedCatalogRepositoryProvider = Provider<CachedCatalogRepository>((
  ref,
) {
  final repository = CachedCatalogRepository(
    remote: ref.watch(supabaseCampusRepositoryProvider),
    cache: ref.watch(catalogCacheProvider),
  );
  return repository;
});

final cachedShopsProvider = FutureProvider<CatalogSnapshot<Shop>>((ref) async {
  final session = ref.watch(supabaseAuthServiceProvider).currentSession;
  if (session.isDemo) {
    return CatalogSnapshot(
      items: const StudentDemoRepository().shops,
      source: CatalogSource.fixture,
      updatedAt: null,
    );
  }
  return ref.watch(cachedCatalogRepositoryProvider).loadShops();
});

final cachedShopMenuItemsProvider =
    FutureProvider.family<CatalogSnapshot<MenuItem>, String>((
      ref,
      shopId,
    ) async {
      final session = ref.watch(supabaseAuthServiceProvider).currentSession;
      if (session.isDemo) {
        return CatalogSnapshot(
          items: const StudentDemoRepository().menuForShop(shopId),
          source: CatalogSource.fixture,
          updatedAt: null,
        );
      }
      return ref.watch(cachedCatalogRepositoryProvider).loadMenuItems(shopId);
    });

class CachedCatalogRepository {
  const CachedCatalogRepository({required this.remote, required this.cache});

  final SupabaseCampusRepository remote;
  final CatalogCache cache;

  Future<CatalogSnapshot<Shop>> loadShops() async {
    if (!remote.isSupabaseInitialized) {
      final cached = await cache.loadShops();
      if (cached != null) {
        return CatalogSnapshot(
          items: cached.items,
          source: CatalogSource.cache,
          updatedAt: cached.updatedAt,
        );
      }
      final fixtures = await remote.fetchShops();
      return CatalogSnapshot(
        items: fixtures,
        source: CatalogSource.fixture,
        updatedAt: null,
      );
    }
    try {
      final shops = await remote.fetchShops();
      await cache.saveShops(shops);
      return CatalogSnapshot(
        items: shops,
        source: CatalogSource.server,
        updatedAt: DateTime.now(),
      );
    } catch (_) {
      final cached = await cache.loadShops();
      if (cached == null) rethrow;
      return CatalogSnapshot(
        items: cached.items,
        source: CatalogSource.cache,
        updatedAt: cached.updatedAt,
      );
    }
  }

  Future<CatalogSnapshot<MenuItem>> loadMenuItems(String shopId) async {
    if (shopId.trim().isEmpty) {
      throw ArgumentError.value(shopId, 'shopId', 'A shop id is required.');
    }
    if (!remote.isSupabaseInitialized) {
      final cached = await cache.loadMenuItems(shopId);
      if (cached != null) {
        return CatalogSnapshot(
          items: cached.items,
          source: CatalogSource.cache,
          updatedAt: cached.updatedAt,
        );
      }
      final fixtures = await remote.fetchMenuItemsForShop(shopId);
      return CatalogSnapshot(
        items: fixtures,
        source: CatalogSource.fixture,
        updatedAt: null,
      );
    }
    try {
      final items = await remote.fetchMenuItemsForShop(shopId);
      if (items.any((item) => item.shopId != shopId)) {
        throw const FormatException(
          'The server returned catalog items for another shop.',
        );
      }
      await cache.saveMenuItems(shopId, items);
      return CatalogSnapshot(
        items: items,
        source: CatalogSource.server,
        updatedAt: DateTime.now(),
      );
    } catch (_) {
      final cached = await cache.loadMenuItems(shopId);
      if (cached == null) rethrow;
      return CatalogSnapshot(
        items: cached.items,
        source: CatalogSource.cache,
        updatedAt: cached.updatedAt,
      );
    }
  }
}
