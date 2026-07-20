import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ProductListingScreen extends StatefulWidget {
  final String shopId;
  final String shopName;
  final String shopImage;

  const ProductListingScreen({
    super.key,
    this.shopId = "shop_001",
    this.shopName = "Main Food Court",
    this.shopImage = "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800",
  });

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen>
    with TickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  late final AnimationController _entranceController;
  late final PageController _offerPageController;
  Timer? _offerTimer;

  String _selectedCategory = 'All';
  int _cartItemCount = 0;
  double _cartTotal = 0.0;
  bool _isLoading = true;
  bool _hasError = false;
  int _currentOfferIndex = 0;

  final List<String> _categories = [
    'All', 'Meals', 'Snacks', 'Drinks', 'Desserts', 'Combos', 'Student Specials'
  ];

  final List<Map<String, dynamic>> _dummyProducts = List.generate(10, (index) => {
    'id': 'p$index',
    'name': index.isEven ? 'Chicken Zinger Burger' : 'Paneer Tikka Platter',
    'desc': 'Delicious campus special served with signature sauces.',
    'price': 120.0 + (index * 10),
    'oldPrice': 150.0 + (index * 10),
    'rating': 4.5,
    'reviews': 128,
    'time': '15 min',
    'isVeg': index.isOdd,
    'isBestSeller': index < 2,
    'discount': '20%',
    'qty': 0,
  });

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _searchController = TextEditingController();
    _offerPageController = PageController();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _loadData();
    _startOfferTimer();
  }

  void _loadData() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isLoading = false);
      _entranceController.forward();
    }
  }

  void _startOfferTimer() {
    _offerTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_offerPageController.hasClients) {
        _currentOfferIndex = (_currentOfferIndex + 1) % 3;
        _offerPageController.animateToPage(
          _currentOfferIndex,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _offerPageController.dispose();
    _entranceController.dispose();
    _offerTimer?.cancel();
    super.dispose();
  }

  void _updateCart(Map<String, dynamic> product, int delta) {
    HapticFeedback.lightImpact();
    setState(() {
      product['qty'] = (product['qty'] as int) + delta;
      if (product['qty'] < 0) product['qty'] = 0;
      
      _cartItemCount = _dummyProducts.fold(0, (sum, p) => sum + (p['qty'] as int));
      _cartTotal = _dummyProducts.fold(0.0, (sum, p) => sum + ((p['qty'] as int) * (p['price'] as double)));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return _buildErrorState();
    
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Stack(
        children: [
          NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              _buildAppBar(),
              _buildSearchBar(),
            ],
            body: _isLoading 
                ? _buildLoadingState() 
                : _dummyProducts.isEmpty 
                    ? _buildEmptyState() 
                    : _buildMainContent(),
          ),
          if (_cartItemCount > 0) _buildFloatingCart(),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          _buildCategorySection(),
          _buildOfferBanner(),
          _buildTrendingSection(),
          _buildRecommendationSection(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('All Items', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                IconButton(onPressed: _buildSortBottomSheet, icon: const Icon(Icons.tune_rounded)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildProductGrid(),
          ),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      stretch: true,
      backgroundColor: const Color(0xFF1B1D1C),
      leading: IconButton(
        icon: const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18)),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(icon: const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.favorite_border_rounded, color: Colors.white, size: 20)), onPressed: () {}),
        IconButton(icon: const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.share_rounded, color: Colors.white, size: 20)), onPressed: () {}),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'shop_hero_${widget.shopId}',
              child: Image.network(widget.shopImage, fit: BoxFit.cover),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF00B761), borderRadius: BorderRadius.circular(8)),
                        child: const Text('OPEN', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                      const Text(' 4.8', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(widget.shopName, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                  const Text('15 min • Main Food Court • KIOT Campus', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickyHeaderDelegate(
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search for dishes...',
                prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF00B761)),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mic_none_rounded, color: Colors.grey),
                    SizedBox(width: 12),
                    Icon(Icons.tune_rounded, color: Colors.grey),
                    SizedBox(width: 12),
                  ],
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedCategory == _categories[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(_categories[index]),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategory = _categories[index]),
              selectedColor: const Color(0xFF1B1D1C),
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOfferBanner() {
    return SizedBox(
      height: 160,
      child: PageView.builder(
        controller: _offerPageController,
        itemCount: 3,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF00B761), Color(0xFF008E4B)]),
          ),
          child: const Center(child: Text('20% OFF STUDENT SPECIAL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18))),
        ),
      ),
    );
  }

  Widget _buildTrendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('Trending Now 🔥', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 3,
            itemBuilder: (context, index) => Container(
              width: 200,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
              child: const Center(child: Text('Crispy Wings')),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Text('Recommended For You 🤖', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 3,
            itemBuilder: (context, index) => Container(
              width: 140,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(24)),
              child: const Center(child: Icon(Icons.auto_awesome, color: Colors.orange)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: _dummyProducts.length,
      itemBuilder: (context, index) => _buildProductCard(_dummyProducts[index]),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    int qty = product['qty'];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Hero(tag: 'prod_${product['id']}', child: Container(decoration: BoxDecoration(color: Colors.grey[100], borderRadius: const BorderRadius.vertical(top: Radius.circular(24))), child: const Center(child: Icon(Icons.fastfood_rounded, color: Colors.grey, size: 50)))),
                Positioned(top: 10, left: 10, child: _buildVegBadge(product['isVeg'])),
                Positioned(top: 10, right: 10, child: IconButton(icon: const Icon(Icons.favorite_border_rounded, size: 20, color: Colors.red), onPressed: () {})),
                if (product['isBestSeller']) Positioned(bottom: 0, left: 0, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: const BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.only(topRight: Radius.circular(12))), child: const Text('BESTSELLER', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900)))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product['name'], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14), maxLines: 1),
                const Text('Tasty campus snack', style: TextStyle(color: Colors.grey, fontSize: 10), maxLines: 1),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                    Text(' ${product['rating']} (${product['reviews']})', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    const Icon(Icons.access_time_filled_rounded, color: Colors.grey, size: 12),
                    Text(' ${product['time']}', style: const TextStyle(fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('₹${product['price']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF00B761))),
                        Text('₹${product['oldPrice']}', style: const TextStyle(fontSize: 10, decoration: TextDecoration.lineThrough, color: Colors.grey)),
                      ],
                    ),
                    _buildAnimatedAddButton(product),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVegBadge(bool isVeg) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(border: Border.all(color: isVeg ? Colors.green : Colors.red, width: 1.5), borderRadius: BorderRadius.circular(4)),
      child: Container(width: 6, height: 6, decoration: BoxDecoration(color: isVeg ? Colors.green : Colors.red, shape: BoxShape.circle)),
    );
  }

  Widget _buildAnimatedAddButton(Map<String, dynamic> product) {
    int qty = product['qty'];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: qty == 0
          ? ElevatedButton(
              onPressed: () => _updateCart(product, 1),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B1D1C), foregroundColor: Colors.white, padding: EdgeInsets.zero, minimumSize: const Size(60, 32), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('ADD', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
            )
          : Container(
              height: 32,
              decoration: BoxDecoration(color: const Color(0xFF1B1D1C), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.remove, color: Colors.white, size: 16), onPressed: () => _updateCart(product, -1), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 30)),
                  Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  IconButton(icon: const Icon(Icons.add, color: Colors.white, size: 16), onPressed: () => _updateCart(product, 1), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 30)),
                ],
              ),
            ),
    );
  }

  Widget _buildFloatingCart() {
    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.elasticOut,
        builder: (context, value, child) => Transform.scale(scale: value, child: child),
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF1B1D1C), Color(0xFF2C2F2E)]),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$_cartItemCount ITEMS', style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                  Text('₹$_cartTotal', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
              const Spacer(),
              const Text('VIEW CART', style: TextStyle(color: Color(0xFF00B761), fontWeight: FontWeight.w900)),
              const SizedBox(width: 8),
              const Icon(Icons.shopping_bag_rounded, color: Color(0xFF00B761)),
            ],
          ),
        ),
      ),
    );
  }

  void _buildSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sort By', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            ListTile(title: const Text('Popularity'), leading: const Icon(Icons.star_rounded), onTap: () => Navigator.pop(context)),
            ListTile(title: const Text('Price: Low to High'), leading: const Icon(Icons.arrow_upward_rounded), onTap: () => Navigator.pop(context)),
            ListTile(title: const Text('Price: High to Low'), leading: const Icon(Icons.arrow_downward_rounded), onTap: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) => Container(
        height: 120,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('No products found', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Oops! Something went wrong'),
            ElevatedButton(onPressed: () => setState(() => _hasError = false), child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _StickyHeaderDelegate({required this.child});
  @override
  double get minExtent => 80;
  @override
  double get maxExtent => 80;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}
