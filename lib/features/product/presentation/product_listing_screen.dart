import 'dart:async';
import 'package:flutter/material.dart';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final PageController _offerPageController;
  Timer? _offerTimer;
  int _currentOfferIndex = 0;
  bool _isLoading = true;
  String? _error;
  final List<String> _categories = [
    'All',
    'Burgers',
    'Pizza',
    'Sushi',
    'Salads',
    'Desserts',
    'Drinks'
  ];
  String _selectedCategory = 'All';

  final List<Product> _products = _generateDummyProducts();
  final List<String> _offers = [
    'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
    'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800&q=80',
    'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _offerPageController = PageController(initialPage: 0);
    _startOfferTimer();
    _simulateLoading();
  }

  void _simulateLoading() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      _fadeController.forward();
    }
  }

  void _startOfferTimer() {
    _offerTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_offerPageController.hasClients) {
        _currentOfferIndex = (_currentOfferIndex + 1) % _offers.length;
        _offerPageController.animateToPage(
          _currentOfferIndex,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutQuart,
        );
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _offerPageController.dispose();
    _offerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: _isLoading
          ? _buildShimmerLoading()
          : _error != null
              ? _buildErrorState()
              : _products.isEmpty
                  ? _buildEmptyState()
                  : FadeTransition(
                      opacity: _fadeController,
                      child: CustomScrollView(
                        slivers: [
                          _buildSliverAppBar(),
                          SliverToBoxAdapter(child: _buildShopInfo()),
                          _buildStickySearchBar(),
                          SliverToBoxAdapter(child: _buildCategoryChips()),
                          SliverToBoxAdapter(child: _buildOfferBanner()),
                          SliverToBoxAdapter(
                              child: _buildSectionHeader('Trending Now')),
                          SliverToBoxAdapter(child: _buildTrendingSection()),
                          SliverToBoxAdapter(
                              child: _buildSectionHeader('Recommended for You')),
                          SliverToBoxAdapter(child: _buildRecommendedSection()),
                          SliverToBoxAdapter(
                              child: _buildSectionHeader('All Items')),
                          _buildProductGrid(),
                          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
                        ],
                      ),
                    ),
      floatingActionButton: _buildFloatingCartButton(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Hero(
          tag: 'shop_image',
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://images.unsplash.com/photo-1552566626-52f8b828add9?w=800&q=80',
                fit: BoxFit.cover,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ],
          ),
        ),
        title: const Text(
          'Gourmet Garden',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share, color: Colors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.info_outline, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildShopInfo() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star, color: Colors.green.shade700, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '4.8 (500+ Reviews)',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '•  25-35 mins',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Continental • Italian • Desserts',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on,
                  size: 16, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 4),
              const Text('2.5 km | Downtown, New York'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStickySearchBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickySearchBarDelegate(
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(128),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.search,
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Text(
                    'Search for dishes...',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.tune,
                        color: Theme.of(context).colorScheme.primary),
                    onPressed: _showSortBottomSheet,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort By',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildSortOption('Relevance', true),
              _buildSortOption('Rating: High to Low', false),
              _buildSortOption('Price: Low to High', false),
              _buildSortOption('Price: High to Low', false),
              _buildSortOption('Preparation Time', false),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortOption(String title, bool isSelected) {
    return ListTile(
      title: Text(title),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
          : const Icon(Icons.circle_outlined),
      onTap: () => Navigator.pop(context),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategory == _categories[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: ChoiceChip(
                label: Text(_categories[index]),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = _categories[index];
                  });
                },
                selectedColor: Theme.of(context).colorScheme.primary,
                labelStyle: TextStyle(
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOfferBanner() {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: PageView.builder(
        controller: _offerPageController,
        itemCount: _offers.length,
        onPageChanged: (index) => setState(() => _currentOfferIndex = index),
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _offerPageController,
            builder: (context, child) {
              double value = 1.0;
              if (_offerPageController.position.haveDimensions) {
                value = _offerPageController.page! - index;
                value = (1 - (value.abs() * 0.2)).clamp(0.8, 1.0);
              }
              return Center(
                child: SizedBox(
                  height: Curves.easeInOut.transform(value) * 180,
                  width: Curves.easeInOut.transform(value) * 400,
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(25),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(_offers[index], fit: BoxFit.cover),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withAlpha(153),
                            Colors.transparent
                          ],
                          begin: Alignment.bottomLeft,
                        ),
                      ),
                    ),
                    const Positioned(
                      bottom: 20,
                      left: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'UP TO 50% OFF',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'On your first 3 orders',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return TweenAnimationBuilder<Offset>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: const Offset(0.2, 0), end: Offset.zero),
      builder: (context, offset, child) {
        return FractionalTranslation(
          translation: offset,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('See All'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendingSection() {
    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: 5,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 200,
            child: ProductCard(product: _products[index], isHorizontal: true),
          );
        },
      ),
    );
  }

  Widget _buildRecommendedSection() {
    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: 5,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 200,
            child: ProductCard(product: _products[index + 5], isHorizontal: true),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return ProductCard(product: _products[index]);
          },
          childCount: _products.length,
        ),
      ),
    );
  }

  Widget _buildFloatingCartButton() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: FloatingActionButton.extended(
            onPressed: () {},
            label: const Text('View Cart • 3 Items'),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        );
      },
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.all(16),
          height: 100,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.no_food, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('No products found', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(_error ?? 'An unexpected error occurred'),
          ElevatedButton(
            onPressed: () => setState(() {
              _isLoading = true;
              _error = null;
              _simulateLoading();
            }),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatefulWidget {
  final Product product;
  final bool isHorizontal;
  const ProductCard({super.key, required this.product, this.isHorizontal = false});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isHovered = false;
  int _quantity = 0;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedSlide(
        offset: _isHovered ? const Offset(0, -0.02) : Offset.zero,
        duration: const Duration(milliseconds: 200),
        child: AnimatedScale(
          scale: _isHovered ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            margin: widget.isHorizontal ? const EdgeInsets.symmetric(horizontal: 4) : null,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(_isHovered ? 25 : 12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Hero(
                      tag: 'product_${widget.product.id}',
                      child: ClipRRect(
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(20)),
                        child: Image.network(
                          widget.product.imageUrl,
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                        ),
                        child: Icon(
                          Icons.circle,
                          size: 10,
                          color: widget.product.isVeg ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                    if (widget.product.isBestseller)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'BESTSELLER',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: _buildFavouriteButton(),
                    ),
                    if (widget.product.discountPercentage > 0)
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${widget.product.discountPercentage}% OFF',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber.shade700, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.product.rating} (${widget.product.reviews})',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                          const SizedBox(width: 2),
                          Text(
                            widget.product.prepTime,
                            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '\$${widget.product.currentPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '\$${widget.product.originalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildAddToCartButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFavouriteButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.product.isFavourite = !widget.product.isFavourite;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            widget.product.isFavourite ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(widget.product.isFavourite),
            color: widget.product.isFavourite ? Colors.red : Colors.grey,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildAddToCartButton() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _quantity == 0
          ? SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => setState(() => _quantity = 1),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ADD'),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, color: Colors.white, size: 18),
                    onPressed: () => setState(() => _quantity--),
                  ),
                  Text(
                    '$_quantity',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                    onPressed: () => setState(() => _quantity++),
                  ),
                ],
              ),
            ),
    );
  }
}

class _StickySearchBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _StickySearchBarDelegate({required this.child});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 70;

  @override
  double get minExtent => 70;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class Product {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final bool isVeg;
  final double rating;
  final int reviews;
  final String prepTime;
  final double currentPrice;
  final double originalPrice;
  final bool isBestseller;
  bool isFavourite;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.isVeg,
    required this.rating,
    required this.reviews,
    required this.prepTime,
    required this.currentPrice,
    required this.originalPrice,
    this.isBestseller = false,
    this.isFavourite = false,
  });

  int get discountPercentage =>
      (((originalPrice - currentPrice) / originalPrice) * 100).round();
}

List<Product> _generateDummyProducts() {
  return [
    Product(
      id: '1',
      name: 'Signature Truffle Burger',
      description: 'Juicy beef patty with black truffle aioli and swiss cheese.',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800&q=80',
      isVeg: false,
      rating: 4.9,
      reviews: 128,
      prepTime: '20 min',
      currentPrice: 12.99,
      originalPrice: 15.99,
      isBestseller: true,
    ),
    Product(
      id: '2',
      name: 'Wild Mushroom Risotto',
      description: 'Creamy Arborio rice with a medley of wild mushrooms.',
      imageUrl: 'https://images.unsplash.com/photo-1476124369491-e7addf5db371?w=800&q=80',
      isVeg: true,
      rating: 4.7,
      reviews: 85,
      prepTime: '25 min',
      currentPrice: 18.50,
      originalPrice: 18.50,
    ),
    Product(
      id: '3',
      name: 'Dragon Roll Sushi',
      description: 'Shrimp tempura, eel, avocado, and unagi sauce.',
      imageUrl: 'https://images.unsplash.com/photo-1553621042-f6e147245754?w=800&q=80',
      isVeg: false,
      rating: 4.8,
      reviews: 210,
      prepTime: '15 min',
      currentPrice: 14.00,
      originalPrice: 18.00,
      isBestseller: true,
    ),
    Product(
      id: '4',
      name: 'Garden Fresh Quinoa Bowl',
      description: 'Organic quinoa with roasted vegetables and lemon tahini.',
      imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800&q=80',
      isVeg: true,
      rating: 4.6,
      reviews: 64,
      prepTime: '12 min',
      currentPrice: 11.00,
      originalPrice: 11.00,
    ),
    Product(
      id: '5',
      name: 'Artisan Pepperoni Pizza',
      description: 'Hand-stretched dough with premium pepperoni and mozzarella.',
      imageUrl: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=800&q=80',
      isVeg: false,
      rating: 4.9,
      reviews: 320,
      prepTime: '18 min',
      currentPrice: 15.99,
      originalPrice: 19.99,
    ),
    Product(
      id: '6',
      name: 'Belgian Chocolate Lava Cake',
      description: 'Warm chocolate cake with a molten center.',
      imageUrl: 'https://images.unsplash.com/photo-1624353335566-3d713571019a?w=800&q=80',
      isVeg: true,
      rating: 5.0,
      reviews: 156,
      prepTime: '10 min',
      currentPrice: 8.50,
      originalPrice: 8.50,
      isBestseller: true,
    ),
    Product(
      id: '7',
      name: 'Mediterranean Greek Salad',
      description: 'Fresh cucumbers, tomatoes, olives, and feta cheese.',
      imageUrl: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800&q=80',
      isVeg: true,
      rating: 4.5,
      reviews: 42,
      prepTime: '8 min',
      currentPrice: 9.99,
      originalPrice: 12.99,
    ),
    Product(
      id: '8',
      name: 'Honey Glazed Salmon',
      description: 'Atlantic salmon with a honey-soy glaze and asparagus.',
      imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=800&q=80',
      isVeg: false,
      rating: 4.8,
      reviews: 98,
      prepTime: '22 min',
      currentPrice: 22.00,
      originalPrice: 22.00,
    ),
    Product(
      id: '9',
      name: 'Iced Caramel Macchiato',
      description: 'Espresso with cold milk and rich caramel sauce.',
      imageUrl: 'https://images.unsplash.com/photo-1485808191679-5f86510681a2?w=800&q=80',
      isVeg: true,
      rating: 4.7,
      reviews: 180,
      prepTime: '5 min',
      currentPrice: 5.50,
      originalPrice: 6.50,
    ),
    Product(
      id: '10',
      name: 'Spicy Thai Green Curry',
      description: 'Authentic Thai curry with coconut milk and vegetables.',
      imageUrl: 'https://images.unsplash.com/photo-1455619452474-d2be8b1e70cd?w=800&q=80',
      isVeg: true,
      rating: 4.6,
      reviews: 75,
      prepTime: '20 min',
      currentPrice: 13.50,
      originalPrice: 13.50,
    ),
  ];
}
