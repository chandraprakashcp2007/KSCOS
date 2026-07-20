import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final PageController _offerPageController;
  late final ScrollController _scrollController;
  late Timer _carouselTimer;

  int _currentOfferPage = 0;
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _offerPageController = PageController(initialPage: 0);
    _scrollController = ScrollController();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Auto-sliding logic for the carousel
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_currentOfferPage < 2) {
        _currentOfferPage++;
      } else {
        _currentOfferPage = 0;
      }
      if (_offerPageController.hasClients) {
        _offerPageController.animateToPage(
          _currentOfferPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _offerPageController.dispose();
    _scrollController.dispose();
    _carouselTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFA),
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(child: _buildSearchBar()),
                SliverToBoxAdapter(child: _buildCampusServices()),
                SliverToBoxAdapter(child: _buildOfferCarousel()),
                SliverToBoxAdapter(child: _buildQuickActions()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Popular Shops',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1B1D1C),
                            letterSpacing: -0.5,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              color: Color(0xFF00B761),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildPopularShops(),
                SliverToBoxAdapter(child: _buildRecommendations()),
                SliverToBoxAdapter(child: const SizedBox(height: 120)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
      extendBody: true,
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            top: -100,
            right: -50,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 4),
              builder: (context, value, child) {
                return Opacity(
                  opacity: 0.05,
                  child: Transform.rotate(
                    angle: value * 0.5,
                    child: child,
                  ),
                );
              },
              child: Container(
                width: 300,
                height: 300,
                decoration: const BoxDecoration(
                  color: Color(0xFF00B761),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFF00B761).withOpacity(0.03),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return FadeTransition(
      opacity: _entranceController,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero)
            .animate(CurvedAnimation(
            parent: _entranceController, curve: Curves.easeOutCubic)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Row(
            children: [
              Hero(
                tag: 'profile_avatar',
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFE8F5E9),
                  backgroundImage: const NetworkImage(
                      'https://i.pravatar.cc/150?u=kscos'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Good Morning 👋',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Chandra Prakash',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1B1D1C),
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              _buildHeaderAction(
                  Icons.notifications_none_rounded, hasBadge: true),
              const SizedBox(width: 12),
              _buildHeaderAction(Icons.settings_outlined),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderAction(IconData icon, {bool hasBadge = false}) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Icon(icon, color: const Color(0xFF1B1D1C), size: 22),
        ),
        if (hasBadge)
          Positioned(
            right: 2,
            top: 2,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(
                    scale: value,
                    child: Container(
                      height: 10,
                      width: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00B761),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.5)),
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search food, shops, products...',
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                prefixIcon: const Icon(
                    Icons.search_rounded, color: Color(0xFF00B761)),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.mic_none_rounded, color: Colors.grey),
                    const SizedBox(width: 12),
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00B761),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                          Icons.tune_rounded, color: Colors.white, size: 18),
                    ),
                  ],
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCampusServices() {
    final services = [
      {'name': 'Food Court', 'icon': '🍔', 'color': const Color(0xFFFFF3E0)},
      {'name': 'Juice Shop', 'icon': '🥤', 'color': const Color(0xFFE8F5E9)},
      {'name': 'Stationery', 'icon': '📚', 'color': const Color(0xFFE3F2FD)},
      {'name': 'Gift Shop', 'icon': '🎁', 'color': const Color(0xFFFCE4EC)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, 15),
          child: Text(
            'Explore Campus',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1B1D1C),
            ),
          ),
        ),
        SizedBox(
          height: 125,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: services.length,
            itemBuilder: (context, index) {
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 600 + (index * 100)),
                curve: Curves.easeOutBack,
                builder: (context, value, child) =>
                    Transform.scale(scale: value, child: child),
                child: Container(
                  width: 100,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 5),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: (services[index]['color'] as Color)
                                  .withOpacity(0.5),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            )
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(services[index]['icon'] as String,
                                style: const TextStyle(fontSize: 32)),
                            const SizedBox(height: 8),
                            Text(
                              services[index]['name'] as String,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOfferCarousel() {
    final offers = [
      {
        'title': '20% OFF Food Court',
        'sub': 'On all lunch combos',
        'color': const Color(0xFF00B761)
      },
      {
        'title': 'Fresh Juice Deals',
        'sub': 'Buy 1 Get 1 Free',
        'color': const Color(0xFFFF9800)
      },
      {
        'title': 'Stationery Discounts',
        'sub': 'Flat 10% off on Journals',
        'color': const Color(0xFF2196F3)
      },
    ];

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _offerPageController,
            onPageChanged: (index) => setState(() => _currentOfferPage = index),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _offerPageController,
                builder: (context, child) {
                  double value = 1.0;
                  if (_offerPageController.position.haveDimensions) {
                    value = _offerPageController.page! - index;
                    value = (1 - (value.abs() * 0.2)).clamp(0.0, 1.0);
                  }
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        offers[index]['color'] as Color,
                        (offers[index]['color'] as Color).withOpacity(0.8),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (offers[index]['color'] as Color).withOpacity(
                            0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -20,
                        bottom: -20,
                        child: Icon(
                            Icons.stars_rounded, size: 140, color: Colors.white
                            .withOpacity(0.15)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text('MEGA SALE',
                                  style: TextStyle(color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900)),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              offers[index]['title'] as String,
                              style: const TextStyle(color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900),
                            ),
                            Text(
                              offers[index]['sub'] as String,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) =>
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: _currentOfferPage == index ? 20 : 6,
                decoration: BoxDecoration(
                  color: _currentOfferPage == index
                      ? const Color(0xFF00B761)
                      : Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              )),
        ),
      ],
    );
  }

  Widget _buildPopularShops() {
    final shops = [
      {
        'name': 'Main Food Court',
        'rating': '4.8',
        'time': '15-20 min',
        'img': Colors.orangeAccent,
        'open': true
      },
      {
        'name': 'Campus Cafe',
        'rating': '4.5',
        'time': '10-15 min',
        'img': Colors.brown,
        'open': true
      },
      {
        'name': 'Fresh Juice Corner',
        'rating': '4.9',
        'time': '5-10 min',
        'img': Colors.lightGreen,
        'open': true
      },
    ];

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 800 + (index * 200)),
            builder: (context, value, child) =>
                Opacity(
                  opacity: value,
                  child: Transform.translate(
                      offset: Offset(0, 30 * (1 - value)), child: child),
                ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03),
                      blurRadius: 20,
                      offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 160,
                        decoration: BoxDecoration(
                          color: shops[index]['img'] as Color,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28)),
                        ),
                        child: const Center(child: Icon(
                            Icons.storefront_rounded, color: Colors.white,
                            size: 50)),
                      ),
                      Positioned(
                        top: 15,
                        right: 15,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(
                              Icons.favorite_border_rounded, color: Colors.red,
                              size: 20),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(shops[index]['name'] as String,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.star_rounded,
                                    color: Colors.amber.shade700, size: 18),
                                const SizedBox(width: 4),
                                Text(shops[index]['rating'] as String,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                                const SizedBox(width: 10),
                                const Icon(Icons.access_time_filled_rounded,
                                    color: Colors.grey, size: 16),
                                const SizedBox(width: 4),
                                Text(shops[index]['time'] as String,
                                    style: const TextStyle(color: Colors.grey,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text('OPEN',
                              style: TextStyle(color: Color(0xFF00B761),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }, childCount: shops.length),
      ),
    );
  }

  Widget _buildRecommendations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 10, 24, 15),
          child: Text('Recommended For You 🤖',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        ),
        SizedBox(
          height: 230,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: 4,
            itemBuilder: (context, index) =>
                Container(
                  width: 170,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.black.withOpacity(0.05)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00B761).withOpacity(0.05),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28)),
                        ),
                        child: const Center(child: Icon(
                            Icons.fastfood_rounded, color: Color(0xFF00B761),
                            size: 40)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Chicken Burger', style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14)),
                            const Text('Main Food Court', style: TextStyle(
                                color: Colors.grey, fontSize: 11)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('₹80', style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF00B761),
                                    fontSize: 16)),
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 1.0, end: 1.0),
                                  duration: const Duration(milliseconds: 200),
                                  builder: (context, value, child) =>
                                      Transform.scale(
                                          scale: value, child: child),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                        color: Color(0xFF1B1D1C),
                                        shape: BoxShape.circle),
                                    child: const Icon(
                                        Icons.add_rounded, color: Colors.white,
                                        size: 18),
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {
        'name': 'My Orders',
        'icon': Icons.receipt_long_rounded,
        'color': Colors.indigo
      },
      {
        'name': 'Track Order',
        'icon': Icons.local_shipping_rounded,
        'color': Colors.orange
      },
      {
        'name': 'Favorites',
        'icon': Icons.favorite_rounded,
        'color': Colors.pink
      },
      {
        'name': 'Wallet',
        'icon': Icons.account_balance_wallet_rounded,
        'color': Colors.teal
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 25),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 0.8,
        ),
        itemCount: actions.length,
        itemBuilder: (context, index) =>
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: (actions[index]['color'] as Color).withOpacity(
                              0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Icon(actions[index]['icon'] as IconData,
                      color: actions[index]['color'] as Color, size: 24),
                ),
                const SizedBox(height: 8),
                Text(actions[index]['name'] as String,
                    style: const TextStyle(fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87), textAlign: TextAlign.center),
              ],
            ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      height: 75,
      decoration: BoxDecoration(
        color: const Color(0xFF1B1D1C),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2),
              blurRadius: 30,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(0, Icons.home_filled, 'Home'),
          _navItem(1, Icons.shopping_bag_rounded, 'Orders'),
          _navItem(2, Icons.favorite_rounded, 'Saved'),
          _navItem(3, Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    bool isSelected = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedNavIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00B761).withOpacity(0.2) : Colors
              .transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF00B761) : Colors.grey
                .shade600, size: 26),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(label, style: const TextStyle(
                    color: Color(0xFF00B761),
                    fontWeight: FontWeight.w900,
                    fontSize: 13)),
              ),
          ],
        ),
      ),
    );
  }
}