import 'dart:ui';
import 'package:flutter/material.dart';

class ShopDetailScreen extends StatefulWidget {
  final String shopId;
  final String shopName;
  final String shopImage;

  const ShopDetailScreen({
    super.key,
    required this.shopId,
    required this.shopName,
    required this.shopImage,
  });

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _cartBounceController;
  late final ScrollController _scrollController;
  
  String _selectedCategory = 'All';
  int _cartCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _cartBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _cartBounceController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addToCart() {
    setState(() => _cartCount++);
    _cartBounceController.forward(from: 0).then((_) => _cartBounceController.reverse());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFA),
      body: Stack(
        children: [
          NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              _buildShopHeader(),
            ],
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 120), // Space for info card overlap
                  _buildActionButtons(),
                  _buildSearchBar(),
                  _buildCategoryTabs(),
                  _buildOffers(),
                  _buildPopularItems(),
                  _buildReviews(),
                  _buildShopDetails(),
                  const SizedBox(height: 140),
                ],
              ),
            ),
          ),
          _buildShopInfoCard(),
        ],
      ),
      floatingActionButton: _buildFloatingCartButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildShopHeader() {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      elevation: 0,
      stretch: true,
      backgroundColor: const Color(0xFF1B1D1C),
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.white.withValues(alpha: 0.2),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
      actions: [
        _headerAction(Icons.favorite_border_rounded, Colors.red),
        _headerAction(Icons.share_rounded, Colors.white),
        const SizedBox(width: 12),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Hero(
          tag: 'shop_${widget.shopId}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                widget.shopImage,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFF00B761),
                  child: const Icon(Icons.storefront_rounded, size: 80, color: Colors.white),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black54],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerAction(IconData icon, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 40,
            color: Colors.white.withValues(alpha: 0.2),
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }

  Widget _buildShopInfoCard() {
    return Positioned(
      top: 240,
      left: 20,
      right: 20,
      child: FadeTransition(
        opacity: _entranceController,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
              .animate(CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.shopName,
                        style: const TextStyle(
                          fontSize: 26, 
                          fontWeight: FontWeight.w900, 
                          color: Color(0xFF1B1D1C),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Fresh and delicious campus meals prepared daily",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _infoItem(Icons.star_rounded, "4.8", Colors.amber),
                          _infoItem(Icons.access_time_filled_rounded, "15 min", const Color(0xFF00B761)),
                          _infoItem(Icons.location_on_rounded, "Block B", Colors.redAccent),
                          _infoItem(Icons.circle, "Open", Colors.green, isStatus: true),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String text, Color color, {bool isStatus = false}) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          text, 
          style: const TextStyle(
            fontWeight: FontWeight.w800, 
            fontSize: 12, 
            color: Color(0xFF1B1D1C)
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _actionButton(Icons.restaurant_menu_rounded, "View Menu"),
          _actionButton(Icons.local_offer_rounded, "Offers"),
          _actionButton(Icons.rate_review_rounded, "Reviews"),
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, String label) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(scale: value, child: child),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04), 
                  blurRadius: 15, 
                  offset: const Offset(0, 8)
                )
              ],
            ),
            child: Icon(icon, color: const Color(0xFF00B761), size: 24),
          ),
          const SizedBox(height: 10),
          Text(
            label, 
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1B1D1C))
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 25),
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03), 
              blurRadius: 15, 
              offset: const Offset(0, 5)
            )
          ],
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: "Search items in menu...",
            hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8), fontSize: 14),
            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00B761)),
            suffixIcon: const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.tune_rounded, color: Colors.grey),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final categories = ["All", "Meals", "Snacks", "Fast Food", "Drinks", "Desserts"];
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: ChoiceChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (val) => setState(() => _selectedCategory = cat),
                selectedColor: const Color(0xFF1B1D1C),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[700],
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: isSelected ? Colors.transparent : Colors.black12),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOffers() {
    final offers = [
      {"title": "20% OFF", "sub": "On all Lunch Combos", "color": Colors.orangeAccent},
      {"title": "BOGO", "sub": "Buy 1 Get 1 on Juices", "color": Colors.blueAccent},
      {"title": "₹50 FLAT", "sub": "On orders above ₹200", "color": Colors.purpleAccent},
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 35, 24, 15),
          child: Text(
            "Special Offers 🎁", 
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF1B1D1C))
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            physics: const BouncingScrollPhysics(),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              return Container(
                width: 220,
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      offer['color'] as Color,
                      (offer['color'] as Color).withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: (offer['color'] as Color).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6)
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        offer['title'] as String, 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)
                      ),
                      Text(
                        offer['sub'] as String, 
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularItems() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 35, 24, 15),
          child: Text(
            "Popular Items 🔥", 
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF1B1D1C))
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: 5,
          itemBuilder: (context, index) {
            return _buildProductCard(index);
          },
        ),
      ],
    );
  }

  Widget _buildProductCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03), 
            blurRadius: 20, 
            offset: const Offset(0, 10)
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF00B761).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Center(
              child: Icon(Icons.fastfood_rounded, color: Color(0xFF00B761), size: 40)
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Premium Chicken Burger", 
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF1B1D1C))
                ),
                const SizedBox(height: 4),
                const Text(
                  "Fresh grilled chicken patty with extra cheese", 
                  style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "₹80", 
                      style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF00B761), fontSize: 18)
                    ),
                    _buildAddButton(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: _addToCart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1D1C),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1), 
              blurRadius: 10, 
              offset: const Offset(0, 4)
            )
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 18),
            SizedBox(width: 6),
            Text(
              "ADD", 
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 30, 24, 15),
          child: Text(
            "What Students Say 💬", 
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF1B1D1C))
          ),
        ),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            physics: const BouncingScrollPhysics(),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Container(
                width: 280,
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 15, 
                          backgroundColor: Color(0xFFE8F5E9),
                          child: Icon(Icons.person_rounded, size: 20, color: Color(0xFF00B761)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "Ananya Mishra", 
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)
                          ),
                        ),
                        Row(
                          children: List.generate(5, (i) => Icon(
                            Icons.star_rounded, 
                            size: 14, 
                            color: i < 4 ? Colors.amber : Colors.grey[300]
                          )),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "The burgers here are consistently good! Highly recommend the chicken combos.",
                      style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShopDetails() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "More Information", 
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF1B1D1C))
          ),
          const SizedBox(height: 15),
          _expansionTile("Opening Hours", "Mon - Sat: 9:00 AM - 9:30 PM\nSunday: 10:00 AM - 6:00 PM"),
          _expansionTile("Pickup Instructions", "Please show your order QR code at Counter 4. Pickup is usually ready within 15 minutes."),
          _expansionTile("Location Details", "Found at the center of the Main Food Court, Block B, Ground Floor."),
        ],
      ),
    );
  }

  Widget _expansionTile(String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            title, 
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1B1D1C))
          ),
          iconColor: const Color(0xFF00B761),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Text(
                content, 
                style: TextStyle(color: Colors.grey[700], fontSize: 13, height: 1.5)
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingCartButton() {
    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.1).animate(
        CurvedAnimation(parent: _cartBounceController, curve: Curves.elasticOut)
      ),
      child: GestureDetector(
        onTap: () {},
        child: Container(
          width: 180,
          height: 65,
          decoration: BoxDecoration(
            color: const Color(0xFF1B1D1C),
            borderRadius: BorderRadius.circular(35),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3), 
                blurRadius: 25, 
                offset: const Offset(0, 12)
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 26),
                  if (_cartCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(color: Color(0xFF00B761), shape: BoxShape.circle),
                        child: Text(
                          "$_cartCount", 
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              const Text(
                "VIEW CART", 
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5)
              ),
            ],
          ),
        ),
      ),
    );
  }
}
