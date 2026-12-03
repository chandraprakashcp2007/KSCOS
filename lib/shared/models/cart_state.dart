import 'cart_item.dart';
import 'menu_item.dart';

class CartState {
  final String? activeShopId;
  final String? activeShopName;
  final List<CartItem> items;
  final String? checkoutIdempotencyKey;

  const CartState({
    this.activeShopId,
    this.activeShopName,
    this.items = const [],
    this.checkoutIdempotencyKey,
  });

  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee =>
      (items.isNotEmpty && activeShopId != null) ? 15.0 : 0.0;
  double get grandTotal => subtotal + deliveryFee;

  CartState copyWith({
    String? activeShopId,
    String? activeShopName,
    List<CartItem>? items,
    String? checkoutIdempotencyKey,
  }) => CartState(
    activeShopId: activeShopId ?? this.activeShopId,
    activeShopName: activeShopName ?? this.activeShopName,
    items: items ?? this.items,
    checkoutIdempotencyKey:
        checkoutIdempotencyKey ?? this.checkoutIdempotencyKey,
  );

  Map<String, Object?> toMap() => {
    'schema_version': 1,
    'active_shop_id': activeShopId,
    'active_shop_name': activeShopName,
    'checkout_idempotency_key': checkoutIdempotencyKey,
    'items': items
        .map(
          (line) => {
            'quantity': line.quantity,
            'selected_option': line.selectedOption,
            'print_details': line.printDetails,
            'item': {
              'id': line.item.id,
              'shop_id': line.item.shopId,
              'name': line.item.name,
              'description': line.item.description,
              'price': line.item.price,
              'category': line.item.category,
              'image_url': line.item.imageUrl,
              'is_veg': line.item.isVeg,
              'is_available': line.item.isAvailable,
              'preparation_time_minutes': line.item.preparationTimeMinutes,
              'rating': line.item.rating,
              'custom_options': line.item.customOptions,
            },
          },
        )
        .toList(growable: false),
  };

  factory CartState.fromMap(Map<String, dynamic> map) {
    if (map['schema_version'] != 1) {
      throw const FormatException('Unsupported saved cart version.');
    }
    final rawItems = map['items'];
    if (rawItems is! List) {
      throw const FormatException('Invalid saved cart lines.');
    }
    final shopId = map['active_shop_id'];
    final shopName = map['active_shop_name'];
    final idempotencyKey = map['checkout_idempotency_key'];
    if (shopId is! String ||
        shopName is! String ||
        (idempotencyKey != null && idempotencyKey is! String)) {
      throw const FormatException('Invalid saved cart identity.');
    }
    final items = rawItems
        .map((raw) {
          if (raw is! Map || raw['item'] is! Map) {
            throw const FormatException('Invalid saved cart item.');
          }
          final row = Map<String, dynamic>.from(raw['item'] as Map);
          final quantity = raw['quantity'];
          final price = row['price'];
          final prep = row['preparation_time_minutes'];
          final rating = row['rating'];
          final itemShopId = row['shop_id'];
          if (quantity is! int ||
              quantity < 1 ||
              quantity > 99 ||
              price is! num ||
              !price.isFinite ||
              price < 0 ||
              prep is! int ||
              rating is! num ||
              row['id'] is! String ||
              row['name'] is! String ||
              row['description'] is! String ||
              row['category'] is! String ||
              row['image_url'] is! String ||
              itemShopId != shopId ||
              row['is_veg'] is! bool ||
              row['is_available'] is! bool) {
            throw const FormatException('Saved cart item failed validation.');
          }
          final rawCustomOptions = row['custom_options'];
          final customOptions = rawCustomOptions == null
              ? null
              : Map<String, dynamic>.from(rawCustomOptions as Map);
          final rawPrintDetails = raw['print_details'];
          final printDetails = rawPrintDetails == null
              ? null
              : Map<String, dynamic>.from(rawPrintDetails as Map);
          final selectedOption = raw['selected_option'];
          if (selectedOption != null && selectedOption is! String) {
            throw const FormatException('Invalid saved cart option.');
          }
          return CartItem(
            item: MenuItem(
              id: row['id'] as String,
              shopId: itemShopId as String,
              name: row['name'] as String,
              description: row['description'] as String,
              price: price.toDouble(),
              category: row['category'] as String,
              imageUrl: row['image_url'] as String,
              isVeg: row['is_veg'] as bool,
              isAvailable: row['is_available'] as bool,
              preparationTimeMinutes: prep,
              rating: rating.toDouble(),
              customOptions: customOptions,
            ),
            quantity: quantity,
            selectedOption: selectedOption as String?,
            printDetails: printDetails,
          );
        })
        .toList(growable: false);

    if (items.isEmpty && (shopId.isNotEmpty || shopName.isNotEmpty)) {
      throw const FormatException('Empty saved carts must not retain a shop.');
    }
    if (items.isNotEmpty &&
        (shopId.isEmpty ||
            shopName.isEmpty ||
            idempotencyKey is! String ||
            idempotencyKey.trim().isEmpty ||
            items.any((item) => item.item.shopId != shopId))) {
      throw const FormatException('Saved cart shop does not match its items.');
    }
    return CartState(
      activeShopId: items.isEmpty ? null : shopId,
      activeShopName: items.isEmpty ? null : shopName,
      items: items,
      checkoutIdempotencyKey: items.isEmpty ? null : idempotencyKey as String?,
    );
  }
}
