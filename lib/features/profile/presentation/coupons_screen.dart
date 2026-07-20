import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// MARK: - Models

enum CouponCategory { all, active, cashback, food, juice, stationery, gifts, expired }

class Coupon {
  final String id;
  final String title;
  final String description;
  final String code;
  final String discount;
  final DateTime expiryDate;
  final String brandLogo;
  final String bannerImage;
  final List<String> terms;
  final CouponCategory category;
  bool isSaved;
  bool isApplied;

  Coupon({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.discount,
    required this.expiryDate,
    required this.brandLogo,
    required this.bannerImage,
    required this.terms,
    required this.category,
    this.isSaved = false,
    this.isApplied = false,
  });
}

class FeaturedOffer {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  FeaturedOffer({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });
}

// MARK: - Main Screen

class CouponsScreen extends StatefulWidget {
  const CouponsScreen({super.key});

  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _backgroundController;
  late final AnimationController _pulseController;
  late final ScrollController _scrollController;
  late final PageController _carouselController;
  late final TextEditingController _searchController;
  
  // State
  CouponCategory _selectedCategory = CouponCategory.all;
  String _searchQuery = "";
  int _currentCarouselPage = 0;
  Timer? _carouselTimer;

  // Dummy Data
  final List<Coupon> _allCoupons = [
    Coupon(
      id: '1',
      title: 'Flat ₹100 OFF',
      description: 'Valid on orders above ₹500 at Campus Canteen',
      code: 'CAMPUS100',
      discount: '₹100',
      expiryDate: DateTime.now().add(const Duration(days: 5)),
      brandLogo: 'https://placeholder.com/logo1.png',
      bannerImage: 'https://placeholder.com/banner1.png',
      terms: ['Min order value ₹500', 'Valid once per student', 'Applicable on main course only'],
      category: CouponCategory.food,
    ),
    Coupon(
      id: '2',
      title: 'Buy 1 Get 1 Free',
      description: 'Get a free Fresh Lime on any Fruit Juice',
      code: 'JUICYBOGO',
      discount: 'BOGO',
      expiryDate: DateTime.now().add(const Duration(days: 2)),
      brandLogo: 'https://placeholder.com/logo2.png',
      bannerImage: 'https://placeholder.com/banner2.png',
      terms: ['Valid at Juice Junction', 'Only on medium & large sizes', 'Cannot be combined with other offers'],
      category: CouponCategory.juice,
    ),
    Coupon(
      id: '3',
      title: '15% Cashback',
      description: 'On all stationery items above ₹200',
      code: 'STUDYMORE',
      discount: '15%',
      expiryDate: DateTime.now().add(const Duration(days: 10)),
      brandLogo: 'https://placeholder.com/logo3.png',
      bannerImage: 'https://placeholder.com/banner3.png',
      terms: ['Max cashback ₹50', 'Credited to Campus Wallet', 'Excludes textbooks'],
      category: CouponCategory.stationery,
    ),
    Coupon(
      id: '4',
      title: 'Festival Special',
      description: 'Flat 20% OFF on all Gift hampers',
      code: 'FEST20',
      discount: '20%',
      expiryDate: DateTime.now().subtract(const Duration(days: 1)),
      brandLogo: 'https://placeholder.com/logo4.png',
      bannerImage: 'https://placeholder.com/banner4.png',
      terms: ['Limited period offer', 'Available at Store A', 'No minimum purchase'],
      category: CouponCategory.expired,
    ),
  ];

  final List<FeaturedOffer> _featuredOffers = [
    FeaturedOffer(
      title: "Flat ₹100 OFF",
      subtitle: "On your first canteen order today!",
      color: Colors.orangeAccent,
      icon: Icons.fastfood,
    ),
    FeaturedOffer(
      title: "Campus Special",
      subtitle: "Win Campus Coins on every referal",
      color: Colors.blueAccent,
      icon: Icons.stars,
    ),
    FeaturedOffer(
      title: "20% Student Discount",
      subtitle: "Exclusive for IT department students",
      color: Colors.purpleAccent,
      icon: Icons.school,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scrollController = ScrollController();
    _carouselController = PageController(viewportFraction: 0.85);
    _searchController = TextEditingController();

    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_carouselController.hasClients) {
        int next = _currentCarouselPage + 1;
        if (next >= _featuredOffers.length) next = 0;
        _carouselController.animateToPage(
          next,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutQuart,
        );
      }
    });
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _pulseController.dispose();
    _scrollController.dispose();
    _carouselController.dispose();
    _searchController.dispose();
    _carouselTimer?.cancel();
    super.dispose();
  }

  // MARK: - Private Builders

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).colorScheme.primary.withOpacity(0.05),
                    Theme.of(context).colorScheme.secondary.withOpacity(0.05),
                    Theme.of(context).colorScheme.tertiary.withOpacity(0.05),
                  ],
                  stops: [
                    0.0,
                    0.5 + 0.1 * math.sin(_backgroundController.value * 2 * math.pi),
                    1.0,
                  ],
                ),
              ),
            ),
            CustomPaint(
              painter: ParticlePainter(_backgroundController.value),
              size: Size.infinite,
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(color: Colors.transparent),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.7),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        "Coupons & Rewards",
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () {}),
        IconButton(icon: const Icon(Icons.help_outline_rounded), onPressed: () {}),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GlassContainer(
          height: 180,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total Savings",
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹1,240.00",
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.stars_rounded, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            "Gold Tier",
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: Colors.amber.shade800,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatItem("Available", "12"),
                    _buildStatDivider(),
                    _buildStatItem("Rewards", "450 pts"),
                    _buildStatDivider(),
                    _buildStatItem("Cashback", "₹85"),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 20,
      width: 1,
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: GlassContainer(
          borderRadius: 16,
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: "Search coupons...",
              hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
              prefixIcon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.primary),
              suffixIcon: _searchQuery.isNotEmpty 
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = "");
                    },
                  )
                : Icon(Icons.mic_none_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SliverToBoxAdapter(
      child: Container(
        height: 50,
        margin: const EdgeInsets.symmetric(vertical: 16),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: CouponCategory.values.length,
          itemBuilder: (context, index) {
            final category = CouponCategory.values[index];
            final isSelected = _selectedCategory == category;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: GestureDetector(
                onTap: () => setState(() => _selectedCategory = category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary 
                        : Theme.of(context).colorScheme.surface.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: isSelected 
                        ? [BoxShadow(color: Theme.of(context).colorScheme.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
                        : [],
                    border: Border.all(
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primary 
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                    ),
                  ),
                  child: Text(
                    category.name.toUpperCase(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFeaturedCarousel() {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: PageView.builder(
              controller: _carouselController,
              onPageChanged: (index) => setState(() => _currentCarouselPage = index),
              itemCount: _featuredOffers.length,
              itemBuilder: (context, index) {
                final offer = _featuredOffers[index];
                return AnimatedBuilder(
                  animation: _carouselController,
                  builder: (context, child) {
                    double value = 1.0;
                    if (_carouselController.position.haveDimensions) {
                      value = _carouselController.page! - index;
                      value = (1 - (value.abs() * 0.2)).clamp(0.0, 1.0);
                    }
                    return Transform.scale(
                      scale: value,
                      child: child,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [offer.color, offer.color.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: offer.color.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -20,
                          bottom: -20,
                          child: Icon(offer.icon, size: 120, color: Colors.white.withOpacity(0.2)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                offer.title,
                                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                offer.subtitle,
                                style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                              ),
                              const Spacer(),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: offer.color,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: const Text("Claim Now"),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_featuredOffers.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _currentCarouselPage == index ? 24 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: _currentCarouselPage == index 
                      ? Theme.of(context).colorScheme.primary 
                      : Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCouponList() {
    final filtered = _allCoupons.where((c) {
      bool catMatch = _selectedCategory == CouponCategory.all || c.category == _selectedCategory;
      bool searchMatch = c.title.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                         c.code.toLowerCase().contains(_searchQuery.toLowerCase());
      return catMatch && searchMatch && c.category != CouponCategory.expired;
    }).toList();

    if (filtered.isEmpty) {
      return SliverToBoxAdapter(child: _buildEmptyState());
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final coupon = filtered[index];
            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 400 + (index * 100)),
              tween: Tween<double>(begin: 0, end: 1),
              curve: Curves.easeOutBack,
              builder: (context, double value, child) {
                return Transform.scale(
                  scale: value,
                  child: Opacity(opacity: value, child: child),
                );
              },
              child: _buildCouponCard(coupon),
            );
          },
          childCount: filtered.length,
        ),
      ),
    );
  }

  Widget _buildCouponCard(Coupon coupon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: GestureDetector(
        onTap: () => _buildCouponBottomSheet(coupon),
        child: GlassContainer(
          borderRadius: 24,
          child: Column(
            children: [
              Container(
                height: 100,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Icon(Icons.local_offer_rounded, color: Theme.of(context).colorScheme.primary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Text(
                                coupon.title,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  coupon.discount,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            coupon.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: Text(
                        coupon.code,
                        style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.5, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, size: 20),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: coupon.code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Code copied to clipboard!")),
                        );
                      },
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {},
                      child: const Text("APPLY"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _buildCouponBottomSheet(coupon),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      child: const Text("Details"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardCenter() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4.0, bottom: 12),
              child: Text("Reward Center", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            Row(
              children: [
                Expanded(
                  child: _buildRewardCard("Campus Coins", "2,450", Icons.monetization_on_rounded, Colors.orange),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildRewardCard("Cashback", "₹120", Icons.account_balance_wallet_rounded, Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardCard(String title, String value, IconData icon, Color color) {
    return GlassContainer(
      height: 100,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildExpiredCoupons() {
    final expired = _allCoupons.where((c) => c.category == CouponCategory.expired).toList();
    if (expired.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: const Text("Expired Coupons", style: TextStyle(fontWeight: FontWeight.bold)),
          children: expired.map((c) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Opacity(opacity: 0.5, child: _buildCouponCard(c)),
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.9 + (_pulseController.value * 0.1),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.card_giftcard_rounded, size: 60, color: Theme.of(context).colorScheme.primary),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const Text("No Coupons Available", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            "Check back later for exciting offers!",
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text("Explore Campus"),
          ),
        ],
      ),
    );
  }

  void _buildCouponBottomSheet(Coupon coupon) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GlassContainer(
          height: MediaQuery.of(context).size.height * 0.7,
          borderRadius: 30,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                          child: const Icon(Icons.storefront_rounded, size: 40, color: Colors.blue),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(coupon.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(coupon.discount, style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text("Offer Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(coupon.description, style: const TextStyle(color: Colors.grey, height: 1.5)),
                    const SizedBox(height: 24),
                    const Text("Terms & Conditions", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    ...coupon.terms.map((term) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.circle, size: 6, color: Colors.blue),
                          const SizedBox(width: 12),
                          Expanded(child: Text(term, style: const TextStyle(color: Colors.grey, fontSize: 14))),
                        ],
                      ),
                    )),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          const Text("PROMO CODE", style: TextStyle(fontSize: 12, letterSpacing: 2, color: Colors.grey)),
                          const SizedBox(height: 12),
                          Text(coupon.code, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 4)),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              ),
                              child: const Text("APPLY COUPON", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Expires on: ${coupon.expiryDate.day}/${coupon.expiryDate.month}/${coupon.expiryDate.year}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingButton() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3 * _pulseController.value),
                blurRadius: 20 * _pulseController.value,
                spreadRadius: 5 * _pulseController.value,
              ),
            ],
          ),
          child: child,
        );
      },
      child: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: Colors.transparent,
        elevation: 0,
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            children: [
              Icon(Icons.wallet_giftcard_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text("MY REWARDS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          _buildBackground(),
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(),
              _buildWelcomeCard(),
              _buildSearchBar(),
              _buildFilterTabs(),
              _buildFeaturedCarousel(),
              _buildRewardCenter(),
              _buildCouponList(),
              _buildExpiredCoupons(),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ],
      ),
      floatingActionButton: _buildFloatingButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// MARK: - Helper Widgets

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double? height;
  final double? width;
  final double borderRadius;

  const GlassContainer({
    super.key,
    required this.child,
    this.height,
    this.width,
    this.borderRadius = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.2),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
              width: 1.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  final double animationValue;
  final List<Particle> particles = List.generate(15, (index) => Particle());

  ParticlePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.1);

    for (var particle in particles) {
      final x = (particle.baseX + math.sin(animationValue * 2 * math.pi + particle.offset) * 50) % size.width;
      final y = (particle.baseY + animationValue * size.height * particle.speed) % size.height;
      canvas.drawCircle(Offset(x, y), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}

class Particle {
  final double baseX = math.Random().nextDouble() * 500;
  final double baseY = math.Random().nextDouble() * 800;
  final double size = math.Random().nextDouble() * 4 + 2;
  final double speed = math.Random().nextDouble() * 0.2 + 0.1;
  final double offset = math.Random().nextDouble() * 2 * math.pi;
}