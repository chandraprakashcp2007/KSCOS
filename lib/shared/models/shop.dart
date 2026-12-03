/// Primary Campus Services / Stalls in KIOT KSCOS
enum ShopType {
  mainFoodCourt,
  bBlockFoodCourt,
  xeroxCentre,
  juiceShop,
  stationeryShop,
}

class Shop {
  final String id;
  final String name;
  final ShopType type;
  final String location;
  final String timing;
  final double rating;
  final int totalReviews;
  final bool isOpen;
  final String bannerUrl;
  final String description;
  final List<String> tags;

  const Shop({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    required this.timing,
    this.rating = 4.8,
    this.totalReviews = 240,
    this.isOpen = true,
    required this.bannerUrl,
    required this.description,
    required this.tags,
  });
}
