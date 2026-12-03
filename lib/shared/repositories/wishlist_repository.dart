import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/menu_item.dart';

abstract interface class WishlistPersistence {
  Future<List<MenuItem>> load();
  Future<void> save(List<MenuItem> items);
}

class SharedPreferencesWishlistPersistence implements WishlistPersistence {
  SharedPreferencesWishlistPersistence({
    this.storageKey = 'kscos.student_wishlist.v1',
  });

  final String storageKey;

  @override
  Future<List<MenuItem>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(storageKey);
    if (encoded == null || encoded.isEmpty) return const [];
    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Invalid saved wishlist.');
    }
    final items = decoded
        .map((value) {
          if (value is! Map) {
            throw const FormatException('Invalid wishlist item.');
          }
          return _decodeItem(Map<String, dynamic>.from(value));
        })
        .toList(growable: false);
    return List.unmodifiable(_unique(items));
  }

  @override
  Future<void> save(List<MenuItem> items) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      storageKey,
      jsonEncode(_unique(items).map(_encodeItem).toList()),
    );
    if (!saved) throw StateError('Wishlist could not be saved on this device.');
  }
}

final wishlistPersistenceProvider = Provider<WishlistPersistence>(
  (ref) => SharedPreferencesWishlistPersistence(),
);

final wishlistProvider =
    AsyncNotifierProvider<WishlistNotifier, List<MenuItem>>(
      WishlistNotifier.new,
    );

class WishlistNotifier extends AsyncNotifier<List<MenuItem>> {
  Future<void> _queue = Future<void>.value();

  @override
  Future<List<MenuItem>> build() =>
      ref.watch(wishlistPersistenceProvider).load();

  Future<void> toggle(MenuItem item) => _mutate((current) {
    if (current.any((saved) => saved.id == item.id)) {
      return current.where((saved) => saved.id != item.id).toList();
    }
    return [...current, item];
  });

  Future<void> remove(String itemId) =>
      _mutate((current) => current.where((item) => item.id != itemId).toList());

  Future<void> clear() => _mutate((_) => const []);

  Future<void> _mutate(List<MenuItem> Function(List<MenuItem>) update) {
    final operation = _queue.then((_) async {
      final current = state.asData?.value ?? const <MenuItem>[];
      final next = List<MenuItem>.unmodifiable(_unique(update(current)));
      await ref.read(wishlistPersistenceProvider).save(next);
      state = AsyncData(next);
    });
    _queue = operation.catchError((Object _) {});
    return operation;
  }
}

List<MenuItem> _unique(Iterable<MenuItem> items) {
  final byId = <String, MenuItem>{};
  for (final item in items) {
    if (item.id.trim().isNotEmpty && item.shopId.trim().isNotEmpty) {
      byId.putIfAbsent(item.id, () => item);
    }
  }
  return byId.values.toList(growable: false);
}

Map<String, Object?> _encodeItem(MenuItem item) => {
  'id': item.id,
  'shop_id': item.shopId,
  'name': item.name,
  'description': item.description,
  'price': item.price,
  'category': item.category,
  'image_url': item.imageUrl,
  'is_veg': item.isVeg,
  'is_available': item.isAvailable,
  'preparation_time_minutes': item.preparationTimeMinutes,
  'rating': item.rating,
  'custom_options': item.customOptions,
};

MenuItem _decodeItem(Map<String, dynamic> map) {
  final id = map['id'];
  final shopId = map['shop_id'];
  final name = map['name'];
  final price = map['price'];
  if (id is! String ||
      id.trim().isEmpty ||
      shopId is! String ||
      shopId.trim().isEmpty ||
      name is! String ||
      price is! num ||
      !price.toDouble().isFinite ||
      price < 0) {
    throw const FormatException(
      'Saved wishlist item has invalid identity or price.',
    );
  }
  final options = map['custom_options'];
  return MenuItem(
    id: id,
    shopId: shopId,
    name: name,
    description: map['description'] as String? ?? '',
    price: price.toDouble(),
    category: map['category'] as String? ?? 'Other',
    imageUrl: map['image_url'] as String? ?? '',
    isVeg: map['is_veg'] as bool? ?? true,
    isAvailable: map['is_available'] as bool? ?? false,
    preparationTimeMinutes: map['preparation_time_minutes'] as int? ?? 10,
    rating: (map['rating'] as num?)?.toDouble() ?? 0,
    customOptions: options is Map ? Map<String, dynamic>.from(options) : null,
  );
}
