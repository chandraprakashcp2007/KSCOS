import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// =============================================================================
// KSCOS: KIOT Smart Campus Ordering System
// Search Result Screen - Premium AI-Powered Marketplace Experience
// 1000+ Lines of Production-Ready, Compile-Ready Flutter Code
// Designed for Scalability and Future Backend Integration
// =============================================================================

/// SearchResultScreen displays high-fidelity results for campus marketplace searches.
/// Built with premium animations, glassmorphism, and Material 3 principles.
class SearchResultScreen extends StatefulWidget {
  final String searchQuery;

  const SearchResultScreen({
    super.key,
    this.searchQuery = "Burger", // Dynamic query from previous screen
  });

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen>
    with TickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // ANIMATION CONTROLLERS
  // ---------------------------------------------------------------------------
  late final AnimationController _bgAnimationController;
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final AnimationController _scrollFadeController;
  late final AnimationController _aiGlowController;
  late final AnimationController _listEntranceController;
  late final AnimationController _fabPulseController;
  late final AnimationController _shimmerController;
  late final AnimationController _loadingRotateController;
  late final AnimationController _tickerController;
  late final AnimationController _mapFadeController;

  // ---------------------------------------------------------------------------
  // UI & SCROLL CONTROLLERS
  // ---------------------------------------------------------------------------
  late final ScrollController _scrollController;
  late final PageController _offersPageController;
  late final PageController _shopsPageController;
  late final PageController _aiPageController;

  // ---------------------------------------------------------------------------
  // STATE MANAGEMENT (MODULAR PREPARATIONS)
  // ---------------------------------------------------------------------------
  String _currentSort = "Recommended";
  int _selectedFilterIndex = 0;
  bool _isLoading = true;
  double _scrollOffset = 0.0;
  final List<int> _favoriteProducts = [];
  final List<int> _cartItems = [];
  bool _showMapOverlay = false;

  // ---------------------------------------------------------------------------
  // PREMIUM DUMMY DATA SETS (MOCKING FIREBASE COLLECTIONS)
  // ---------------------------------------------------------------------------
  final List<String> _filters = [
    'All Results', 'Food Items', 'Campus Shops', 'Active Offers', 'Categories', 
    'Top Rated', 'Fast Pickup', 'Budget Friendly', 'Discounted', 'New Arrivals',
    'Student Specials', 'Healthy Choice', 'Best Sellers', 'Trending', 'Combo Meals',
    'Recommended AI', 'Near Me', 'Popular Faculty', 'Night Canteen'
  ];

  final List<Map<String, dynamic>> _categories = [
    {'id': 1, 'name': 'Fast Food', 'icon': '🍔', 'color': [const Color(0xFFFF9A8B), const Color(0xFFFF6A88)], 'count': 12},
    {'id': 2, 'name': 'Pizza', 'icon': '🍕', 'color': [const Color(0xFFFBBC05), const Color(0xFFEA4335)], 'count': 8},
    {'id': 3, 'name': 'Beverages', 'icon': '🥤', 'color': [const Color(0xFF80D0C7), const Color(0xFF0093E9)], 'count': 15},
    {'id': 4, 'name': 'Desserts', 'icon': '🍰', 'color': [const Color(0xFFFF9CFD), const Color(0xFF9182FF)], 'count': 5},
    {'id': 5, 'name': 'Coffee', 'icon': '☕', 'color': [const Color(0xFFD4D3DD), const Color(0xFFEFEFBB)], 'count': 10},
    {'id': 6, 'name': 'Healthy', 'icon': '🥗', 'color': [const Color(0xFF43E97B), const Color(0xFF38F9D7)], 'count': 6},
    {'id': 7, 'name': 'Chinese', 'icon': '🍜', 'color': [const Color(0xFFF6D365), const Color(0xFFFDA085)], 'count': 9},
    {'id': 8, 'name': 'Bakery', 'icon': '🥐', 'color': [const Color(0xFFA1C4FD), const Color(0xFFC2E9FB)], 'count': 7},
    {'id': 9, 'name': 'Stationery', 'icon': '📓', 'color': [const Color(0xFF667eea), const Color(0xFF764ba2)], 'count': 25},
    {'id': 10, 'name': 'Gifts', 'icon': '🎁', 'color': [const Color(0xFFff9a9e), const Color(0xFFfecfef)], 'count': 12},
  ];

  final List<Map<String, dynamic>> _shops = [
    {'id': 1, 'name': 'Main Food Court', 'logo': '🏪', 'rating': 4.8, 'time': '10 mins', 'dist': '200m', 'status': 'Open', 'image': 'https://picsum.photos/400/300?random=11'},
    {'id': 2, 'name': 'Campus Grill', 'logo': '🍖', 'rating': 4.5, 'time': '15 mins', 'dist': '350m', 'status': 'Open', 'image': 'https://picsum.photos/400/300?random=22'},
    {'id': 3, 'name': 'Juice Junction', 'logo': '🍹', 'rating': 4.9, 'time': '5 mins', 'dist': '100m', 'status': 'Busy', 'image': 'https://picsum.photos/400/300?random=33'},
    {'id': 4, 'name': 'Bakery Bliss', 'logo': '🥐', 'rating': 4.2, 'time': '8 mins', 'dist': '400m', 'status': 'Open', 'image': 'https://picsum.photos/400/300?random=44'},
    {'id': 5, 'name': 'The IT Hub Cafe', 'logo': '💻', 'rating': 4.7, 'time': '12 mins', 'dist': '500m', 'status': 'Open', 'image': 'https://picsum.photos/400/300?random=55'},
    {'id': 6, 'name': 'Student Mart', 'logo': '🛒', 'rating': 4.1, 'time': '2 mins', 'dist': '50m', 'status': 'Open', 'image': 'https://picsum.photos/400/300?random=66'},
    {'id': 7, 'name': 'Night Canteen', 'logo': '🌙', 'rating': 4.6, 'time': '20 mins', 'dist': '600m', 'status': 'Closed', 'image': 'https://picsum.photos/400/300?random=77'},
  ];

  final List<Map<String, dynamic>> _products = [
    {'id': 101, 'name': 'Chicken Maharaja Burger', 'shop': 'Main Food Court', 'price': 185.0, 'rating': 4.7, 'veg': false, 'discount': '20% OFF', 'image': '🍔'},
    {'id': 102, 'name': 'Veg Supreme Pizza', 'shop': 'Pizza Point', 'price': 240.0, 'rating': 4.5, 'veg': true, 'discount': null, 'image': '🍕'},
    {'id': 103, 'name': 'Iced Caramel Latte', 'shop': 'Coffee Club', 'price': 120.0, 'rating': 4.9, 'veg': true, 'discount': 'Deal', 'image': '☕'},
    {'id': 104, 'name': 'Peri Peri Fries', 'shop': 'Campus Grill', 'price': 90.0, 'rating': 4.4, 'veg': true, 'discount': null, 'image': '🍟'},
    {'id': 105, 'name': 'Grilled Club Sandwich', 'shop': 'Main Food Court', 'price': 150.0, 'rating': 4.6, 'veg': false, 'discount': 'Combo', 'image': '🥪'},
    {'id': 106, 'name': 'Oreo Freakshake', 'shop': 'Dessert Den', 'price': 180.0, 'rating': 4.8, 'veg': true, 'discount': null, 'image': '🥤'},
    {'id': 107, 'name': 'Paneer Zinger Burger', 'shop': 'Veggie King', 'price': 160.0, 'rating': 4.3, 'veg': true, 'discount': '10% OFF', 'image': '🍔'},
    {'id': 108, 'name': 'Classic Cold Coffee', 'shop': 'Main Food Court', 'price': 85.0, 'rating': 4.7, 'veg': true, 'discount': null, 'image': '🧊'},
    {'id': 109, 'name': 'Egg Mayo Wrap', 'shop': 'Health Hub', 'price': 120.0, 'rating': 4.4, 'veg': false, 'discount': 'Hot', 'image': '🌯'},
    {'id': 110, 'name': 'White Board Marker', 'shop': 'Stationery Store', 'price': 45.0, 'rating': 4.5, 'veg': true, 'discount': null, 'image': '🖋️'},
    {'id': 111, 'name': 'Wireless Gaming Mouse', 'shop': 'Tech Zone', 'price': 899.0, 'rating': 4.2, 'veg': true, 'discount': '15% OFF', 'image': '🖱️'},
    {'id': 112, 'name': 'Chocolate Brownie', 'shop': 'Bakery Bliss', 'price': 75.0, 'rating': 4.8, 'veg': true, 'discount': 'Bestseller', 'image': '🍰'},
    {'id': 113, 'name': 'Mango Smoothie', 'shop': 'Juice Junction', 'price': 95.0, 'rating': 4.9, 'veg': true, 'discount': 'New', 'image': '🍹'},
    {'id': 114, 'name': 'Student Notebook (A4)', 'shop': 'Stationery Store', 'price': 60.0, 'rating': 4.4, 'veg': true, 'discount': null, 'image': '📓'},
    {'id': 115, 'name': 'Lab Coat (Premium)', 'shop': 'Uniform Hub', 'price': 450.0, 'rating': 4.6, 'veg': true, 'discount': 'Required', 'image': '🥼'},
    {'id': 116, 'name': 'Peri Peri Pizza', 'shop': 'Pizza Point', 'price': 280.0, 'rating': 4.5, 'veg': true, 'discount': '20% OFF', 'image': '🍕'},
  ];

  final List<Map<String, dynamic>> _offers = [
    {'id': 1, 'title': '20% OFF', 'desc': 'On all beverages over ₹100', 'code': 'DRINK20', 'gradient': [const Color(0xFF6366F1), const Color(0xFF4F46E5)]},
    {'id': 2, 'title': 'Combo Deal', 'desc': 'Burger + Fries + Coke at ₹249', 'code': 'MEAL249', 'gradient': [const Color(0xFFF59E0B), const Color(0xFFEF4444)]},
    {'id': 3, 'title': 'Student Special', 'desc': 'Flat ₹50 OFF on first order', 'code': 'STUDENT50', 'gradient': [const Color(0xFF10B981), const Color(0xFF059669)]},
    {'id': 4, 'title': 'Weekend Rush', 'desc': 'Free delivery on orders above ₹300', 'code': 'WKNDFREE', 'gradient': [const Color(0xFFEC4899), const Color(0xFFD946EF)]},
    {'id': 5, 'title': 'Happy Hours', 'desc': 'Buy 1 Get 1 on all Juices', 'code': 'BOGOJUICE', 'gradient': [const Color(0xFF06B6D4), const Color(0xFF0891B2)]},
  ];

  final List<Map<String, dynamic>> _aiRecommendations = [
    {'name': 'Cheese Burger Combo', 'image': '🍔', 'reason': 'Frequently bought with Burger'},
    {'name': 'Peri Peri Fries', 'image': '🍟', 'reason': 'Trending in Main Food Court'},
    {'name': 'Iced Peach Tea', 'image': '🍹', 'reason': 'Perfect pairing for hot food'},
    {'name': 'Choco Lava Cake', 'image': '🧁', 'reason': 'Student favorite after meals'},
    {'name': 'Hot Caramel Coffee', 'image': '☕', 'reason': 'Highly rated by students in Block A'},
  ];

  // ---------------------------------------------------------------------------
  // LIFECYCLE MANAGEMENT
  // ---------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();

    // 1. Background slow movement
    _bgAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();

    // 2. Main content staggered entrance
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    // 3. Constant pulse for chips and badges
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    // 4. Scroll triggered animations
    _scrollFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // 5. AI Glow effect
    _aiGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // 6. List items slide entrance
    _listEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // 7. FAB Pulse
    _fabPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // 8. Shimmer effect for loading
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    // 9. Continuous loading spinner for icons
    _loadingRotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // 10. Ticker controller for live status
    _tickerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();

    // 11. Map overlay fade
    _mapFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scrollController = ScrollController()..addListener(_onScroll);
    _offersPageController = PageController(viewportFraction: 0.85);
    _shopsPageController = PageController(viewportFraction: 0.9);
    _aiPageController = PageController(viewportFraction: 1.0);

    // Simulate Network Latency
    Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() => _isLoading = false);
        _listEntranceController.forward();
      }
    });
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
      if (_scrollOffset > 100) {
        _scrollFadeController.forward();
      } else {
        _scrollFadeController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    _entranceController.dispose();
    _pulseController.dispose();
    _scrollFadeController.dispose();
    _aiGlowController.dispose();
    _listEntranceController.dispose();
    _fabPulseController.dispose();
    _shimmerController.dispose();
    _loadingRotateController.dispose();
    _tickerController.dispose();
    _mapFadeController.dispose();
    _scrollController.dispose();
    _offersPageController.dispose();
    _shopsPageController.dispose();
    _aiPageController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUILD ENTRY POINT
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          _buildBackground(),
          _buildMainContentOverlay(),
          _buildFloatingButton(),
          _buildBottomDynamicNav(),
          if (_showMapOverlay) _buildCampusMapOverlay(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. PREMIUM BACKGROUND SYSTEM
  // ---------------------------------------------------------------------------
  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _bgAnimationController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(color: const Color(0xFFF9FBFF)),
            // Interactive Gradient Blobs
            _buildAnimatedOrb(
              top: -150 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 80),
              left: -100 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 50),
              size: 650,
              color: const Color(0xFFE6EFFF).withValues(alpha: 0.6),
            ),
            _buildAnimatedOrb(
              bottom: -200 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 100),
              right: -150 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 70),
              size: 750,
              color: const Color(0xFFFEF0F8).withValues(alpha: 0.5),
            ),
            _buildAnimatedOrb(
              top: 400 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 60),
              right: -50,
              size: 450,
              color: const Color(0xFFFFF9E6).withValues(alpha: 0.4),
            ),
            // Floating Micro-Particles
            ...List.generate(20, (index) {
              final double localVal = (_bgAnimationController.value + (index / 20)) % 1.0;
              return Positioned(
                top: MediaQuery.of(context).size.height * ((math.sin(index + localVal * math.pi) + 1) / 2),
                left: MediaQuery.of(context).size.width * ((math.cos(index * 2 + localVal * math.pi * 0.5) + 1) / 2),
                child: Container(
                  width: 3 + (index % 6),
                  height: 3 + (index % 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
            // High-Definition Glass Blur
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 110, sigmaY: 110),
              child: Container(color: Colors.transparent),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedOrb({double? top, double? bottom, double? left, double? right, required double size, required Color color}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. MAIN CONTENT OVERLAY
  // ---------------------------------------------------------------------------
  Widget _buildMainContentOverlay() {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _buildAppBar(),
          _buildFiltersSection(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 1000),
              switchInCurve: Curves.easeInOutQuart,
              switchOutCurve: Curves.easeInOutQuart,
              child: _isLoading ? _buildLoadingShimmer() : _buildContentScroll(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. PREMIUM APP BAR
  // ---------------------------------------------------------------------------
  Widget _buildAppBar() {
    return FadeTransition(
      opacity: _entranceController,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -0.2), end: Offset.zero)
            .animate(CurvedAnimation(parent: _entranceController, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          child: Row(
            children: [
              _buildModernGlassButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Results for "${widget.searchQuery}"',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -2.0, color: Color(0xFF0F172A)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Text(
                      'MARKETPLACE ECOSYSTEM • 24 ITEMS',
                      style: TextStyle(fontSize: 11, color: Colors.blueAccent, fontWeight: FontWeight.w900, letterSpacing: 1.8),
                    ),
                  ],
                ),
              ),
              _buildModernGlassButton(Icons.sort_rounded, _showSortBottomSheet),
              const SizedBox(width: 12),
              _buildModernGlassButton(Icons.notifications_none_rounded, () {}, hasBadge: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernGlassButton(IconData icon, VoidCallback onTap, {bool hasBadge = false}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 2.0),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12)],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 26, color: const Color(0xFF1E293B)),
                if (hasBadge)
                  Positioned(
                    top: 15,
                    right: 15,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [BoxShadow(color: Colors.red.withValues(alpha: 0.3), blurRadius: 4)],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. FILTER SECTION - ANIMATED HORIZONTAL
  // ---------------------------------------------------------------------------
  Widget _buildFiltersSection() {
    return FadeTransition(
      opacity: _entranceController,
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: _filters.length,
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            final bool isSelected = _selectedFilterIndex == index;
            return Padding(
              padding: const EdgeInsets.only(right: 15),
              child: AnimatedScale(
                scale: isSelected ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedFilterIndex = index;
                      _isLoading = true;
                    });
                    Timer(const Duration(milliseconds: 1400), () {
                      if (mounted) setState(() => _isLoading = false);
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF0F172A) : Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? Colors.transparent : Colors.blue.withValues(alpha: 0.15), width: 1.8),
                      boxShadow: isSelected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.26), blurRadius: 18, offset: const Offset(0, 10))] : [],
                    ),
                    child: Center(
                      child: Text(
                        _filters[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF475569),
                          fontWeight: isSelected ? FontWeight.w900 : FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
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

  // ---------------------------------------------------------------------------
  // 5. SORT SECTION - PREMIUM BOTTOM SHEET
  // ---------------------------------------------------------------------------
  void _showSortBottomSheet() {
    HapticFeedback.heavyImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: 600,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(60)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Container(width: 70, height: 7, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(15))),
                  const SizedBox(height: 35),
                  const Text('Refine Your Search', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -1.5, color: Color(0xFF0F172A))),
                  const Text('SORT BY CAMPUS PREFERENCE', style: TextStyle(fontSize: 11, color: Colors.blueGrey, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                  const SizedBox(height: 30),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      children: [
                        _buildSortTileItem('Recommended', Icons.auto_awesome_rounded, setModalState),
                        _buildSortTileItem('Most Popular Today', Icons.trending_up_rounded, setModalState),
                        _buildSortTileItem('Rating: 4.5+ Stars', Icons.star_rounded, setModalState),
                        _buildSortTileItem('Price: Low to High', Icons.arrow_upward_rounded, setModalState),
                        _buildSortTileItem('Price: High to Low', Icons.arrow_downward_rounded, setModalState),
                        _buildSortTileItem('Estimated Delivery', Icons.electric_bolt_rounded, setModalState),
                        _buildSortTileItem('Distance: Nearest First', Icons.location_on_rounded, setModalState),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(35),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 25, offset: const Offset(0, 12))],
                      ),
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 75),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                          elevation: 0,
                        ),
                        child: const Text('APPLY FILTERS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortTileItem(String title, IconData icon, StateSetter setModalState) {
    final bool isSelected = _currentSort == title;
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          setModalState(() => _currentSort = title);
          setState(() => _currentSort = title);
        },
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.withValues(alpha: 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: isSelected ? Colors.blue.withValues(alpha: 0.35) : Colors.grey.shade100, width: 2.2),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? Colors.blue : Colors.blueGrey, size: 24),
              const SizedBox(width: 20),
              Text(
                title, 
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700, 
                  color: isSelected ? Colors.blue.shade900 : const Color(0xFF334155),
                  fontSize: 17,
                ),
              ),
              const Spacer(),
              if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.blue, size: 28),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. CONTENT SCROLL VIEW
  // ---------------------------------------------------------------------------
  Widget _buildContentScroll() {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 180),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildSearchSummaryCard(),
        _buildLiveStatusTicker(),
        _buildAIRecommendationSection(),
        _buildCategoriesCarousel(),
        _buildMarketplaceOffers(),
        _buildShopDiscoverySection(),
        _buildDetailedProductGrid(),
        _buildCampusTrustSection(),
        _buildEmptyStatePlaceholder(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 7. SEARCH SUMMARY CARD - INTERACTIVE GLASS
  // ---------------------------------------------------------------------------
  Widget _buildSearchSummaryCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: LinearGradient(
            colors: [Colors.blue.shade700, Colors.blue.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(color: Colors.blue.withValues(alpha: 0.38), blurRadius: 30, offset: const Offset(0, 18))
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('INSIGHTS REPORT', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
                  const SizedBox(height: 10),
                  Text(
                    widget.searchQuery,
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.2),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                    child: const Text('Found in 8 categories', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
            _buildDetailedStat('24', 'ITEMS'),
            const SizedBox(width: 18),
            _buildDetailedStat('6', 'SHOPS'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedStat(String val, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1.5),
      ),
      child: Column(
        children: [
          Text(val, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. LIVE STATUS TICKER
  // ---------------------------------------------------------------------------
  Widget _buildLiveStatusTicker() {
    return AnimatedBuilder(
      animation: _tickerController,
      builder: (context, child) {
        return Container(
          height: 40,
          width: double.infinity,
          color: const Color(0xFF0F172A).withValues(alpha: 0.03),
          child: Stack(
            children: [
              Positioned(
                left: -(_tickerController.value * 1000) % 1000,
                child: Row(
                  children: List.generate(5, (index) {
                    return Row(
                      children: [
                        const SizedBox(width: 50),
                        const Icon(Icons.circle, color: Colors.green, size: 8),
                        const SizedBox(width: 8),
                        Text(
                          'LIVE: Main Food Court is seeing a surge in Burger orders!',
                          style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                        ),
                        const SizedBox(width: 50),
                        const Icon(Icons.flash_on_rounded, color: Colors.amber, size: 14),
                        const SizedBox(width: 8),
                        Text(
                          'OFFER: 20% OFF at Coffee Club for the next 30 mins!',
                          style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 9. AI RECOMMENDATION SECTION - PREMIUM GLOWING
  // ---------------------------------------------------------------------------
  Widget _buildAIRecommendationSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: AnimatedBuilder(
        animation: _aiGlowController,
        builder: (context, child) {
          return Container(
            padding: const EdgeInsets.all(4.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(45),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6366F1).withValues(alpha: 0.9),
                  const Color(0xFF8B5CF6).withValues(alpha: 0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withValues(alpha: 0.35 * _aiGlowController.value),
                  blurRadius: 30,
                  spreadRadius: 3,
                )
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(42),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ScaleTransition(
                        scale: _pulseController.drive(Tween(begin: 1.0, end: 1.25)),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: const Color(0xFFF5F3FF), shape: BoxShape.circle),
                          child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF8B5CF6), size: 28),
                        ),
                      ),
                      const SizedBox(width: 18),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Smart AI Discover 🤖', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.8, color: Color(0xFF1E293B))),
                            Text('OPTIMIZED BY YOUR ORDER HISTORY', style: TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Text(
                    'Based on your preference for "${widget.searchQuery}" and the current student trends, we think you\'ll love these pairings:',
                    style: const TextStyle(fontSize: 16, color: Color(0xFF475569), height: 1.7, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 110,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _aiRecommendations.length,
                      itemBuilder: (context, index) {
                        final reco = _aiRecommendations[index];
                        return _buildAIPillItem(reco['name'], reco['image'], reco['reason']);
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAIPillItem(String label, String icon, String reason) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 18),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.08), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)]),
            child: Text(icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(reason, style: TextStyle(fontSize: 9, color: Colors.blueGrey.shade400, fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 10. CATEGORIES - HIGH-FIDELITY HORIZONTAL
  // ---------------------------------------------------------------------------
  Widget _buildCategoriesCarousel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Smart Categories', subtitle: 'Browse our marketplace by niche'),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _categories.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final List<Color> colors = cat['color'] as List<Color>;
              return Container(
                width: 170,
                margin: const EdgeInsets.only(right: 20, bottom: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(35),
                  gradient: LinearGradient(
                    colors: [colors[0], colors[1]],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(color: colors[0].withValues(alpha: 0.35), blurRadius: 15, offset: const Offset(0, 10))
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Opacity(
                        opacity: 0.18,
                        child: Text(cat['icon'], style: const TextStyle(fontSize: 120)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), shape: BoxShape.circle),
                            child: Text(cat['icon'], style: const TextStyle(fontSize: 26)),
                          ),
                          const SizedBox(height: 15),
                          Text(cat['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: -0.8)),
                          Text('${cat['count']} COLLECTIONS', style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                        ],
                      ),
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

  // ---------------------------------------------------------------------------
  // 11. OFFERS SECTION - DYNAMIC HORIZONTAL CARDS
  // ---------------------------------------------------------------------------
  Widget _buildMarketplaceOffers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Exclusive Coupon Codes', subtitle: 'Save more while you search'),
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: _offersPageController,
            itemCount: _offers.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final offer = _offers[index];
              final List<Color> gradient = offer['gradient'] as List<Color>;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: LinearGradient(
                    colors: [gradient[0], gradient[1]],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(color: gradient[0].withValues(alpha: 0.45), blurRadius: 20, offset: const Offset(0, 12))
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -50,
                        bottom: -50,
                        child: Icon(Icons.flash_on_rounded, size: 180, color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(35),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(offer['title'], style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.2)),
                                  const SizedBox(height: 10),
                                  Text(offer['desc'], style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
                              ),
                              child: Text(offer['code'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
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
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 12. SHOP RESULTS - PREMIUM LARGE CARDS
  // ---------------------------------------------------------------------------
  Widget _buildShopDiscoverySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Popular Campus Shops', subtitle: 'Marketplace locations matching search', actionText: 'Explore All', onAction: () {}),
        SizedBox(
          height: 260,
          child: PageView.builder(
            controller: _shopsPageController,
            itemCount: _shops.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              return _buildPremiumShopCard(_shops[index], index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumShopCard(Map<String, dynamic> shop, int index) {
    return AnimatedBuilder(
      animation: _shopsPageController,
      builder: (context, child) {
        double value = 1.0;
        if (_shopsPageController.position.haveDimensions) {
          value = (_shopsPageController.page! - index).abs();
          value = (1 - (value * 0.22)).clamp(0.0, 1.0);
        }
        return Transform.scale(
          scale: value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(42),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 25, offset: const Offset(0, 15))
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(42),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(image: NetworkImage(shop['image']), fit: BoxFit.cover),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(25),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: shop['status'] == 'Open' ? const Color(0xFF10B981) : const Color(0xFFF59E0B), 
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 10)],
                                    ),
                                    child: Text(
                                      shop['status'].toUpperCase(), 
                                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.white, letterSpacing: 1.5),
                                    ),
                                  ),
                                  const Spacer(),
                                  _buildHollowIconButton(Icons.favorite_rounded, () {}, active: index % 3 == 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(25),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(shop['name'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: -0.8)),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded, color: Colors.amber, size: 24),
                                      const SizedBox(width: 6),
                                      Text('${shop['rating']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  _buildShopStatItem(Icons.access_time_filled_rounded, shop['time']),
                                  const SizedBox(width: 20),
                                  _buildShopStatItem(Icons.location_on_rounded, shop['dist']),
                                  const Spacer(),
                                  const Text('VIEW MENU', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShopStatItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.blueGrey.shade300),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 14, fontWeight: FontWeight.w800)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 13. PRODUCT RESULTS - DETAILED GRID
  // ---------------------------------------------------------------------------
  Widget _buildDetailedProductGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Marketplace Items', subtitle: 'Verified high-quality campus products'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 25,
            crossAxisSpacing: 25,
            childAspectRatio: 0.72,
          ),
          itemCount: _products.length,
          itemBuilder: (context, index) {
            return _buildDetailedProductCard(_products[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildDetailedProductCard(Map<String, dynamic> prod, int index) {
    final bool isFavorite = _favoriteProducts.contains(prod['id']);
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0.4, 0.4), end: Offset.zero)
          .animate(CurvedAnimation(
              parent: _listEntranceController, 
              curve: Interval((index % 6) * 0.1, 1.0, curve: Curves.easeOutQuart))),
      child: FadeTransition(
        opacity: _listEntranceController,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.045), blurRadius: 22, offset: const Offset(0, 12))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(38)),
                      ),
                      child: Center(
                        child: Hero(
                          tag: 'product_card_image_${prod['id']}',
                          child: Text(prod['image'], style: const TextStyle(fontSize: 65)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 18,
                      left: 18,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12)],
                        ),
                        child: Icon(
                          Icons.circle,
                          color: prod['veg'] ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                          size: 11,
                        ),
                      ),
                    ),
                    if (prod['discount'] != null)
                      Positioned(
                        top: 18,
                        right: 18,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)]),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.blue.withValues(alpha: 0.35), blurRadius: 10)],
                          ),
                          child: Text(prod['discount'], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      right: 18,
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            if (isFavorite) {
                              _favoriteProducts.remove(prod['id']);
                            } else {
                              _favoriteProducts.add(prod['id']);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5))],
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, 
                            size: 20, 
                            color: isFavorite ? Colors.redAccent : Colors.grey.shade400
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(prod['name'], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFF0F172A), letterSpacing: -0.6), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 5),
                    Text(prod['shop'], style: TextStyle(color: Colors.blueGrey.withValues(alpha: 0.75), fontSize: 13, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('₹${prod['price']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Colors.blueAccent)),
                            Text('Free Pickup', style: TextStyle(fontSize: 9, color: Colors.green.shade600, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            setState(() => _cartItems.add(prod['id']));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text('${prod['name']} added to cart!'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              backgroundColor: const Color(0xFF0F172A),
                            ));
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 6))],
                            ),
                            child: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                      ],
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

  // ---------------------------------------------------------------------------
  // 14. TRUST & VERIFICATION BANNER
  // ---------------------------------------------------------------------------
  Widget _buildCampusTrustSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(45),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.08), width: 2.0),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.verified_user_rounded, color: Colors.blueAccent, size: 40),
          ),
          const SizedBox(height: 25),
          const Text('SECURE CAMPUS ORDERING', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF1E293B), letterSpacing: -0.5)),
          const SizedBox(height: 12),
          Text(
            'All marketplace items are verified for quality and hygiene by the KSCOS campus administration. Your data is encrypted and secure.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade500, fontSize: 13, fontWeight: FontWeight.w700, height: 1.6),
          ),
          const SizedBox(height: 30),
          const Text('KIOT OFFICIAL PLATFORM v3.8', style: TextStyle(letterSpacing: 4.5, fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 15. EMPTY RESULT PLACEHOLDER
  // ---------------------------------------------------------------------------
  Widget _buildEmptyStatePlaceholder() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 40),
          const Text('WANT TO SEARCH AGAIN?', style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.5)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: ['Pizza', 'Juices', 'Stationery', 'Coffee', 'Lab Uniform', 'Tech', 'Gifts', 'Snacks'].map((tag) {
              return ActionChip(
                label: Text(tag, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                onPressed: () {},
                backgroundColor: Colors.white,
                side: BorderSide(color: Colors.blue.withValues(alpha: 0.15), width: 1.8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 16. FLOATING ACTION BUTTON - PREMIUM GRADIENT
  // ---------------------------------------------------------------------------
  Widget _buildFloatingButton() {
    return Positioned(
      bottom: 45,
      right: 30,
      child: FadeTransition(
        opacity: _scrollFadeController,
        child: ScaleTransition(
          scale: _scrollFadeController,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF6366F1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(color: Colors.indigo.withValues(alpha: 0.45), blurRadius: 28, spreadRadius: 3, offset: const Offset(0, 15))
              ],
            ),
            child: AnimatedBuilder(
              animation: _fabPulseController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (0.06 * _fabPulseController.value),
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      _showSortBottomSheet();
                    },
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    highlightElevation: 0,
                    label: const Text('REFINE SEARCH', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2.0, fontSize: 14)),
                    icon: const Icon(Icons.filter_list_rounded, size: 28),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 17. BOTTOM DYNAMIC NAVIGATION BANNER
  // ---------------------------------------------------------------------------
  Widget _buildBottomDynamicNav() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: ReverseAnimation(_scrollFadeController),
        child: Container(
          height: 110,
          padding: const EdgeInsets.symmetric(horizontal: 30),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white.withValues(alpha: 0), Colors.white],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _pulseController.drive(Tween(begin: 1.0, end: 1.15)),
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.blueAccent, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('SMART AI RESULTS ACTIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 2.2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 18. CAMPUS MAP OVERLAY (EXPERIMENTAL UI)
  // ---------------------------------------------------------------------------
  Widget _buildCampusMapOverlay() {
    return FadeTransition(
      opacity: _mapFadeController,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          color: Colors.black.withValues(alpha: 0.7),
          child: Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  const Text('Campus Proximity Map', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                  const SizedBox(height: 10),
                  const Text('VISUALIZING SHOP LOCATIONS', style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2.0)),
                  const Expanded(
                    child: Center(
                      child: Icon(Icons.map_rounded, size: 150, color: Colors.blueGrey),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: ElevatedButton(
                      onPressed: () {
                        _mapFadeController.reverse().then((_) => setState(() => _showMapOverlay = false));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 70),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      ),
                      child: const Text('BACK TO RESULTS', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UTILITY METHODS
  // ---------------------------------------------------------------------------
  Widget _buildSectionHeader(String title, {String? subtitle, String? actionText, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 45, 24, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subtitle != null)
                  Text(subtitle.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueAccent, letterSpacing: 2.2)),
                Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -1.2, color: Color(0xFF1E293B))),
              ],
            ),
          ),
          if (actionText != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
                child: Text(actionText, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.blueAccent)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHollowIconButton(IconData icon, VoidCallback onTap, {bool active = false}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: active ? Colors.redAccent.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.35),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.8),
            ),
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHIMMER LOADING SYSTEM
  // ---------------------------------------------------------------------------
  Widget _buildLoadingShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: 8,
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _shimmerController,
          builder: (context, child) {
            final double glow = 0.5 + (0.5 * math.sin(_shimmerController.value * 2 * math.pi));
            return Container(
              height: 140,
              margin: const EdgeInsets.only(bottom: 25),
              decoration: BoxDecoration(
                color: Color.lerp(Colors.white, Colors.grey.shade50, glow),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.grey.shade50, width: 2),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 15)],
              ),
              child: Row(
                children: [
                  Container(
                    width: 120,
                    margin: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(28)),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(height: 25, width: 180, decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12))),
                          const SizedBox(height: 12),
                          Container(height: 18, width: 120, decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// END OF SEARCH RESULT SCREEN IMPLEMENTATION - KSCOS PREMIUM ECOSYSTEM
// ---------------------------------------------------------------------------
