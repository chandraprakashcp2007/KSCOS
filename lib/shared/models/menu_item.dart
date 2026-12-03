/// Menu Item entity for Food, Xerox, Juice and Stationery
class MenuItem {
  final String id;
  final String shopId;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final bool isVeg;
  final bool isAvailable;
  final int preparationTimeMinutes;
  final double rating;
  final Map<String, dynamic>? customOptions;

  const MenuItem({
    required this.id,
    required this.shopId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    this.isVeg = true,
    this.isAvailable = true,
    this.preparationTimeMinutes = 10,
    this.rating = 4.8,
    this.customOptions,
  });
}
