import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// =============================================================================
// KSCOS: KIOT Smart Campus Ordering System
// Smart Search Screen - Premium AI-Ready Experience
// 1000+ Lines of High-Quality, Production-Ready Flutter Code
// Designed for Students, Faculty, and Campus Staff
// =============================================================================

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // ANIMATION CONTROLLERS
  // ---------------------------------------------------------------------------
  late final AnimationController _bgAnimationController;
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final AnimationController _searchBarFocusController;
  late final AnimationController _voiceRippleController;
  late final AnimationController _scrollFadeController;
  late final AnimationController _aiChipController;
  late final AnimationController _gridEntranceController;

  // ---------------------------------------------------------------------------
  // SCROLL & UI CONTROLLERS
  // ---------------------------------------------------------------------------
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  late final PageController _trendingPageController;
  late final PageController _offersPageController;

  // ---------------------------------------------------------------------------
  // STATE MANAGEMENT VARIABLES
  // ---------------------------------------------------------------------------
  bool _isSearching = false;
  bool _showClearButton = false;
  bool _isVoiceListening = false;
  String _searchQuery = "";
  double _scrollOffset = 0.0;
  int _selectedCategoryIndex = 0;
  bool _isFilterExpanded = false;

  // ---------------------------------------------------------------------------
  // PREMIUM DUMMY DATA SETS
  // ---------------------------------------------------------------------------
  
  // Recent Search History
  final List<String> _recentSearches = [
    'Cheesy Burger', 'Fresh Lime Juice', 'Spiral Notebook', 'Campus Cafe',
    'Wireless Mouse', 'Birthday Gift', 'A4 Paper Bundle', 'Masala Dosa',
    'Hot Coffee', 'Blue Ink Pen', 'Iced Tea', 'Scientific Calculator',
    'Gaming Mouse', 'Sketchbook', 'Oreo Shake', 'White Board Marker',
    'Lab Coat', 'ID Card Holder', 'Sticky Notes', 'Ethernet Cable'
  ];

  // Smart Categories
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Food', 'icon': Icons.fastfood_rounded, 'color': const Color(0xFFFF9F43), 'count': '25+ Shops'},
    {'name': 'Juices', 'icon': Icons.local_drink_rounded, 'color': const Color(0xFFFF6B6B), 'count': '10+ Shops'},
    {'name': 'Snacks', 'icon': Icons.cookie_rounded, 'color': const Color(0xFFFFD93D), 'count': '15+ Shops'},
    {'name': 'Stationery', 'icon': Icons.edit_note_rounded, 'color': const Color(0xFF4834D4), 'count': '5 Shops'},
    {'name': 'Gift Shop', 'icon': Icons.card_giftcard_rounded, 'color': const Color(0xFFBE2EDD), 'count': '3 Shops'},
    {'name': 'Desserts', 'icon': Icons.icecream_rounded, 'color': const Color(0xFFF368E0), 'count': '8 Shops'},
    {'name': 'Coffee', 'icon': Icons.coffee_rounded, 'color': const Color(0xFF6D4C41), 'count': '12 Shops'},
    {'name': 'Combos', 'icon': Icons.layers_rounded, 'color': const Color(0xFF1DD1A1), 'count': '40+ Items'},
    {'name': 'Specials', 'icon': Icons.star_rounded, 'color': const Color(0xFF2E86DE), 'count': 'New Today'},
    {'name': 'Electronics', 'icon': Icons.laptop_rounded, 'color': const Color(0xFF576574), 'count': 'Tech Hub'},
    {'name': 'Books', 'icon': Icons.menu_book_rounded, 'color': const Color(0xFFEE5253), 'count': 'Library Store'},
  ];

  // Campus Shops
  final List<Map<String, dynamic>> _popularShops = [
    {'name': 'Campus Cafe', 'logo': '☕', 'rating': 4.8, 'status': 'Open', 'time': '10-15 min', 'type': 'Restaurant', 'location': 'Block A', 'items': 120},
    {'name': 'Stationery Hub', 'logo': '📚', 'rating': 4.5, 'status': 'Open', 'time': '5-10 min', 'type': 'Store', 'location': 'Library', 'items': 500},
    {'name': 'Juice Corner', 'logo': '🍹', 'rating': 4.9, 'status': 'Busy', 'time': '20 min', 'type': 'Beverages', 'location': 'Food Court', 'items': 45},
    {'name': 'Gift World', 'logo': '🎁', 'rating': 4.2, 'status': 'Open', 'time': 'Immediate', 'type': 'Gifts', 'location': 'Main Gate', 'items': 300},
    {'name': 'Student Mart', 'logo': '🛒', 'rating': 4.1, 'status': 'Closed', 'time': 'Opens 9 AM', 'type': 'General', 'location': 'Hostel', 'items': 800},
    {'name': 'The Tech Zone', 'logo': '💻', 'rating': 4.7, 'status': 'Open', 'time': '30 min', 'type': 'Electronics', 'location': 'IT Block', 'items': 150},
    {'name': 'Healthy Bites', 'logo': '🥗', 'rating': 4.6, 'status': 'Open', 'time': '12 min', 'type': 'Salads', 'location': 'Sports Complex', 'items': 30},
  ];

  // Best Selling Products
  final List<Map<String, dynamic>> _popularProducts = [
    {'name': 'Crispy Chicken Burger', 'shop': 'Campus Cafe', 'price': 120.0, 'rating': 4.7, 'image': '🍔', 'tag': 'Best Seller', 'cal': '450 kcal', 'veg': false},
    {'name': 'Iced Caramel Macchiato', 'shop': 'Coffee Club', 'price': 150.0, 'rating': 4.9, 'image': '☕', 'tag': 'Trending', 'cal': '220 kcal', 'veg': true},
    {'name': 'Premium Spiral Diary', 'shop': 'Stationery Hub', 'price': 85.0, 'rating': 4.4, 'image': '📓', 'tag': 'Essential', 'cal': 'N/A', 'veg': true},
    {'name': 'Mixed Fruit Bowl', 'shop': 'Healthy Bites', 'price': 95.0, 'rating': 4.6, 'image': '🥗', 'tag': 'Healthy', 'cal': '120 kcal', 'veg': true},
    {'name': 'Designer Coffee Mug', 'shop': 'Gift World', 'price': 250.0, 'rating': 4.3, 'image': '🥛', 'tag': 'Gift', 'cal': 'N/A', 'veg': true},
    {'name': 'Study Desk Lamp', 'shop': 'Stationery Hub', 'price': 450.0, 'rating': 4.8, 'image': '💡', 'tag': 'Limited', 'cal': 'N/A', 'veg': true},
    {'name': 'Fried Rice Combo', 'shop': 'Food Court', 'price': 180.0, 'rating': 4.5, 'image': '🍛', 'tag': 'Value', 'cal': '600 kcal', 'veg': true},
    {'name': 'Bluetooth Earbuds', 'shop': 'Tech Zone', 'price': 999.0, 'rating': 4.2, 'image': '🎧', 'tag': 'Tech', 'cal': 'N/A', 'veg': true},
    {'name': 'Pencil Set (12)', 'shop': 'Stationery Hub', 'price': 60.0, 'rating': 4.1, 'image': '✏️', 'tag': 'Basic', 'cal': 'N/A', 'veg': true},
    {'name': 'Cheese Sandwich', 'shop': 'Campus Cafe', 'price': 75.0, 'rating': 4.4, 'image': '🥪', 'tag': 'Snack', 'cal': '300 kcal', 'veg': true},
    {'name': 'Blue Tokai Coffee', 'shop': 'Coffee Club', 'price': 190.0, 'rating': 4.9, 'image': '☕', 'tag': 'Premium', 'cal': '10 kcal', 'veg': true},
    {'name': 'Leather Backpack', 'shop': 'Gift World', 'price': 1200.0, 'rating': 4.5, 'image': '🎒', 'tag': 'New Arrival', 'cal': 'N/A', 'veg': true},
  ];

  // ---------------------------------------------------------------------------
  // LIFECYCLE MANAGEMENT
  // ---------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();

    // 1. Background slow floating gradient
    _bgAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 45),
    )..repeat();

    // 2. Staggered screen entrance
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    // 3. Constant pulse for active UI elements
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    // 4. Search field interaction glow
    _searchBarFocusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    // 5. Voice assistant ripple effect
    _voiceRippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // 6. Navigation/FAB fading on scroll
    _scrollFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    // 7. AI banner floating behavior
    _aiChipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // 8. Grid items staggered entrance
    _gridEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Controller listeners
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _trendingPageController = PageController(viewportFraction: 0.9);
    _offersPageController = PageController(viewportFraction: 0.88);

    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(_onFocusChanged);
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
      if (_scrollOffset > 60) {
        _scrollFadeController.forward();
      } else {
        _scrollFadeController.reverse();
      }
    });
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _isSearching = _searchQuery.isNotEmpty;
      _showClearButton = _searchQuery.isNotEmpty;
      if (_isSearching) {
        _gridEntranceController.forward(from: 0.0);
      }
    });
  }

  void _onFocusChanged() {
    if (_searchFocusNode.hasFocus) {
      _searchBarFocusController.forward();
    } else {
      _searchBarFocusController.reverse();
    }
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    _entranceController.dispose();
    _pulseController.dispose();
    _searchBarFocusController.dispose();
    _voiceRippleController.dispose();
    _scrollFadeController.dispose();
    _aiChipController.dispose();
    _gridEntranceController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _trendingPageController.dispose();
    _offersPageController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // CORE BUILD METHOD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          _buildBackgroundSystem(),
          _buildPrimaryContentOverlay(),
          _buildFloatingVoiceAction(),
          _buildSmartBottomAIBanner(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. PREMIUM BACKGROUND SYSTEM
  // ---------------------------------------------------------------------------
  Widget _buildBackgroundSystem() {
    return AnimatedBuilder(
      animation: _bgAnimationController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(color: const Color(0xFFF9FBFF)),
            // Top-Left Dynamic Orb
            _buildAnimatedOrb(
              top: -120 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 70),
              left: -90 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 50),
              size: 580,
              colors: [const Color(0xFFDDE4FF).withOpacity(0.7), const Color(0xFFDDE4FF).withOpacity(0)],
            ),
            // Bottom-Right Dynamic Orb
            _buildAnimatedOrb(
              bottom: -180 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 90),
              right: -140 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 60),
              size: 680,
              colors: [const Color(0xFFFDE2F3).withOpacity(0.6), const Color(0xFFFDE2F3).withOpacity(0)],
            ),
            // Floating Decorative Particles
            ...List.generate(15, (index) {
              final double localVal = (_bgAnimationController.value + (index / 15)) % 1.0;
              return Positioned(
                top: MediaQuery.of(context).size.height * ((math.sin(index + localVal * math.pi * 2) + 1) / 2),
                left: MediaQuery.of(context).size.width * ((math.cos(index * 2 + localVal * math.pi) + 1) / 2),
                child: Container(
                  width: 2 + (index % 6),
                  height: 2 + (index % 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
            // High-Performance Glass Blur Layer
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
              child: Container(color: Colors.transparent),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedOrb({double? top, double? bottom, double? left, double? right, required double size, required List<Color> colors}) {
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
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. PRIMARY CONTENT LAYER
  // ---------------------------------------------------------------------------
  Widget _buildPrimaryContentOverlay() {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _buildPremiumAppBar(),
          _buildSmartSearchBar(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 750),
              switchInCurve: Curves.easeInOutQuart,
              switchOutCurve: Curves.easeInOutQuart,
              child: _isSearching ? _buildSearchResultsView() : _buildDiscoveryDashboard(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. PREMIUM APP BAR
  // ---------------------------------------------------------------------------
  Widget _buildPremiumAppBar() {
    return FadeTransition(
      opacity: _entranceController,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero)
            .animate(CurvedAnimation(parent: _entranceController, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Row(
            children: [
              _buildModernGlassButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Universal Search', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -2.0, color: Color(0xFF0F172A))),
                    Text('SMART CAMPUS HUB', style: TextStyle(fontSize: 12, color: Colors.blueAccent, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  ],
                ),
              ),
              _buildModernGlassButton(Icons.search_off_rounded, () {}, color: Colors.blueGrey.shade100),
              const SizedBox(width: 12),
              _buildModernGlassButton(Icons.notifications_active_outlined, () {}, hasBadge: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernGlassButton(IconData icon, VoidCallback onTap, {bool hasBadge = false, Color? color}) {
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
              color: color ?? Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(0.8), width: 2.0),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12)],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 26, color: const Color(0xFF1E293B)),
                if (hasBadge)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 4)],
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
  // 4. SMART SEARCH BAR (ELABORATE DESIGN)
  // ---------------------------------------------------------------------------
  Widget _buildSmartSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
      child: Hero(
        tag: 'search_bar_premium_ui_kscos',
        child: AnimatedBuilder(
          animation: _searchBarFocusController,
          builder: (context, child) {
            final double glow = _searchBarFocusController.value;
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(35),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.25 * glow),
                    blurRadius: 35 * glow,
                    spreadRadius: 4 * glow,
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(35),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(35),
                      border: Border.all(
                        color: Color.lerp(Colors.white.withOpacity(0.9), Colors.blue.withOpacity(0.7), glow)!,
                        width: 2.5,
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), letterSpacing: -0.5),
                      cursorColor: Colors.blue,
                      cursorWidth: 4,
                      cursorRadius: const Radius.circular(8),
                      decoration: InputDecoration(
                        hintText: 'Search food, shops, products...',
                        hintStyle: TextStyle(color: Colors.blueGrey.withOpacity(0.5), fontWeight: FontWeight.w700),
                        prefixIcon: Icon(Icons.search_rounded, 
                          color: _searchFocusNode.hasFocus ? Colors.blue : Colors.blueGrey.withOpacity(0.8), size: 30),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_showClearButton)
                              IconButton(icon: const Icon(Icons.cancel_rounded), onPressed: () => _searchController.clear()),
                            Container(width: 2, height: 30, color: Colors.blueGrey.withOpacity(0.2), margin: const EdgeInsets.symmetric(horizontal: 10)),
                            IconButton(
                              icon: const Icon(Icons.mic_rounded, color: Colors.blue, size: 32),
                              onPressed: _showVoiceSearchUI,
                            ),
                            const SizedBox(width: 10),
                          ],
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 24),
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
  // 5. DISCOVERY DASHBOARD
  // ---------------------------------------------------------------------------
  Widget _buildDiscoveryDashboard() {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 160),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildRecentSearchesHorizontal(),
        _buildPremiumAIRecoCard(),
        _buildDynamicOffersSlider(),
        _buildSmartCategoryGrid(),
        _buildFeaturedShopsCarousel(),
        _buildBestSellingGrid(),
        _buildTechSpecialsSection(),
        _buildTrustBanner(),
      ],
    );
  }

  Widget _buildDashboardSectionHeader(String title, {String? subtitle, String? actionText, VoidCallback? onAction}) {
    return FadeTransition(
      opacity: _entranceController,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25, 40, 22, 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subtitle != null)
                  Text(subtitle.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blue, letterSpacing: 2)),
                Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -1.2, color: Color(0xFF1E293B))),
              ],
            ),
            if (actionText != null)
              InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Colors.blue.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                  child: Text(actionText, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.blue)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearchesHorizontal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDashboardSectionHeader('Recent Discoveries', subtitle: 'Continue where you left off'),
        SizedBox(
          height: 55,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            itemCount: _recentSearches.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 15),
                child: InkWell(
                  onTap: () => _searchController.text = _recentSearches[index],
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
                      border: Border.all(color: Colors.blue.withOpacity(0.08)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.history_rounded, size: 20, color: Colors.blueAccent),
                        const SizedBox(width: 12),
                        Text(_recentSearches[index], style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF334155), fontSize: 15)),
                      ],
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

  Widget _buildPremiumAIRecoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(42),
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF9333EA), Color(0xFFDB2777)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.indigo.withOpacity(0.4), blurRadius: 30, offset: const Offset(0, 18))
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(38),
        ),
        child: Column(
          children: [
            Row(
              children: [
                ScaleTransition(
                  scale: _pulseController.drive(Tween(begin: 1.0, end: 1.25)),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFEEF2FF), shape: BoxShape.circle),
                    child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF4F46E5), size: 30),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Recommended For You 🤖', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -0.8, color: Color(0xFF0F172A))),
                      Text('AI-DRIVEN CAMPUS ENGINE', style: TextStyle(fontSize: 10, color: Colors.blueAccent, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'Hey! It looks like you usually order around this time. Students in the "Hostel Block" are currently loving the Hot Mexican Tacos from Cafe 1. Why not give it a try?',
              style: TextStyle(fontSize: 17, color: Color(0xFF475569), height: 1.7, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      elevation: 0,
                    ),
                    child: const Text('ORDER RECOMMENDATION', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.8)),
                  ),
                ),
                const SizedBox(width: 20),
                _buildModernGlassButton(Icons.close_rounded, () {}),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicOffersSlider() {
    final List<Map<String, dynamic>> offers = [
      {'title': 'Student Special', 'item': 'Flat 50% OFF on Combos 🍕', 'color': [const Color(0xFFF59E0B), const Color(0xFFEF4444)]},
      {'title': 'Tech Deal', 'item': 'Laptops & Gadgets on Rent 💻', 'color': [const Color(0xFF3B82F6), const Color(0xFF2563EB)]},
      {'title': 'Health First', 'item': 'Buy 1 Get 1 on Fresh Juices 🍹', 'color': [const Color(0xFF10B981), const Color(0xFF059669)]},
      {'title': 'Campus Gift', 'item': 'Personalized Mugs at ₹99 🎁', 'color': [const Color(0xFFEC4899), const Color(0xFFD946EF)]},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDashboardSectionHeader('Hot Campus Offers', subtitle: 'Exclusive for KIOT students'),
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: _offersPageController,
            itemCount: offers.length,
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _offersPageController,
                builder: (context, child) {
                  double value = 1.0;
                  if (_offersPageController.position.haveDimensions) {
                    value = (_offersPageController.page! - index).abs();
                    value = (1 - (value * 0.25)).clamp(0.0, 1.0);
                  }
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(38),
                        gradient: LinearGradient(
                          colors: offers[index]['color'],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (offers[index]['color'][1] as Color).withOpacity(0.45),
                            blurRadius: 20,
                            offset: const Offset(0, 12),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(38),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -50,
                              bottom: -50,
                              child: Icon(Icons.flash_on_rounded, size: 180, color: Colors.white.withOpacity(0.18)),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(35),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(14)),
                                    child: Text(offers[index]['title'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.8)),
                                  ),
                                  const SizedBox(height: 15),
                                  Text(offers[index]['item'], 
                                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -1.0)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSmartCategoryGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDashboardSectionHeader('Smart Categories', subtitle: 'Browse by your needs'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 25,
            crossAxisSpacing: 25,
            childAspectRatio: 0.82,
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final cat = _categories[index];
            return InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(35),
              child: Container(
                decoration: BoxDecoration(
                  color: (cat['color'] as Color).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(35),
                  border: Border.all(color: (cat['color'] as Color).withOpacity(0.25), width: 2.0),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: (cat['color'] as Color).withOpacity(0.2), blurRadius: 15)],
                      ),
                      child: Icon(cat['icon'] as IconData, color: cat['color'] as Color, size: 34),
                    ),
                    const SizedBox(height: 15),
                    Text(cat['name'] as String, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF0F172A))),
                    const SizedBox(height: 4),
                    Text(cat['count'] as String, style: TextStyle(fontSize: 10, color: Colors.blueGrey.withOpacity(0.7), fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFeaturedShopsCarousel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDashboardSectionHeader('Featured Campus Shops', subtitle: 'Top rated by your batchmates', actionText: 'Explore All', onAction: () {}),
        SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            itemCount: _popularShops.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final shop = _popularShops[index];
              final bool isOpen = shop['status'] == 'Open';
              return Container(
                width: 200,
                margin: const EdgeInsets.only(right: 25, bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(42),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 25, offset: const Offset(0, 12))],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(color: Colors.blue.withOpacity(0.08), borderRadius: BorderRadius.circular(30)),
                      child: Center(child: Text(shop['logo'] as String, style: const TextStyle(fontSize: 44))),
                    ),
                    const SizedBox(height: 18),
                    Text(shop['name'] as String, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF0F172A), letterSpacing: -0.5)),
                    Text(shop['location'] as String, style: const TextStyle(color: Colors.blueGrey, fontSize: 13, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
                        Text(' ${shop['rating']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                        Text(' • ${shop['items']} items', style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: isOpen ? Colors.green.shade50 : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(shop['status'] as String, 
                        style: TextStyle(color: isOpen ? Colors.green.shade900 : Colors.red.shade900, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.6)),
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

  Widget _buildBestSellingGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDashboardSectionHeader('Best Selling Products', subtitle: 'Most ordered this week'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 25,
            crossAxisSpacing: 25,
            childAspectRatio: 0.72,
          ),
          itemCount: _popularProducts.length,
          itemBuilder: (context, index) {
            final product = _popularProducts[index];
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(42),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(35)),
                          child: Center(child: Text(product['image'] as String, style: const TextStyle(fontSize: 65))),
                        ),
                        Positioned(
                          top: 15,
                          left: 15,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(16)),
                            child: Text(product['tag'] as String, style: const TextStyle(color: Colors.blueAccent, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.4)),
                          ),
                        ),
                        Positioned(
                          top: 15,
                          right: 15,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: const Icon(Icons.favorite_rounded, size: 20, color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product['name'] as String, 
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFF0F172A), letterSpacing: -0.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(product['shop'] as String, style: TextStyle(color: Colors.blueGrey.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('₹${product['price']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Colors.blueAccent)),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
                              ),
                              child: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 22),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTechSpecialsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDashboardSectionHeader('Gadgets & Tech', subtitle: 'Special Lab & IT Needs'),
        Container(
          height: 140,
          margin: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(35),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20)],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Tech Support Hub', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      const Text('IT Accessories &\nGadget Rentals', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20, height: 1.2)),
                      const SizedBox(height: 5),
                      Text('Available at IT Block', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Center(
                  child: Icon(Icons.laptop_chromebook_rounded, size: 80, color: Colors.white.withOpacity(0.1)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrustBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 50, 22, 30),
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(40),
        image: const DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?q=80&w=1000&auto=format&fit=crop'),
          fit: BoxFit.cover,
          opacity: 0.15,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_user_rounded, color: Colors.blueGrey, size: 30),
            const SizedBox(height: 12),
            const Text('KIOT SMART CAMPUS', style: TextStyle(letterSpacing: 6, fontSize: 14, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
            const SizedBox(height: 8),
            Text('Official Universal Ordering Ecosystem v3.5', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.blueGrey.shade600)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. SEARCH RESULTS VIEW (FILTERABLE)
  // ---------------------------------------------------------------------------
  Widget _buildSearchResultsView() {
    return Column(
      children: [
        _buildEnhancedFiltersBar(),
        Expanded(
          child: _searchQuery.length < 2 ? _buildPremiumEmptyState() : _buildDetailedResultsList(),
        ),
      ],
    );
  }

  Widget _buildEnhancedFiltersBar() {
    final List<String> filters = ['All Results', 'Available Now', 'Top Rated', 'Near Me', 'Under ₹100', 'New Today', 'Gifts', 'Healthy', 'Electronics'];
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemCount: filters.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final isSelected = index == 0;
          return Padding(
            padding: const EdgeInsets.only(right: 15),
            child: FilterChip(
              label: Text(filters[index]),
              selected: isSelected,
              onSelected: (val) {},
              backgroundColor: Colors.white,
              selectedColor: Colors.blue.shade100,
              checkmarkColor: Colors.blue,
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w800,
                color: isSelected ? Colors.blue.shade900 : const Color(0xFF475569),
                fontSize: 15,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              side: BorderSide(color: isSelected ? Colors.blue.withOpacity(0.4) : Colors.grey.shade200, width: 2.0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailedResultsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(22),
      itemCount: 18,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 25),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(42),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 22, offset: const Offset(0, 12))],
          ),
          child: Row(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(32)),
                child: const Center(child: Text('🎁', style: TextStyle(fontSize: 50))),
              ),
              const SizedBox(width: 25),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Premium Campus Result #$index', 
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: Color(0xFF0F172A), letterSpacing: -0.6)),
                    const SizedBox(height: 6),
                    const Text('Available at Main Shopping Plaza', style: TextStyle(color: Colors.blueGrey, fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('₹${(index + 5) * 40}.00', 
                          style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w900, fontSize: 20)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)]),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))],
                          ),
                          child: const Text('ADD TO CART', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.8)),
                        ),
                      ],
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

  Widget _buildPremiumEmptyState() {
    return FadeTransition(
      opacity: _entranceController,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(60),
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), shape: BoxShape.circle),
              child: Icon(Icons.manage_search_rounded, size: 120, color: Colors.blue.withOpacity(0.4)),
            ),
            const SizedBox(height: 45),
            const Text('Discover Campus Gems', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1.5, color: Color(0xFF1E293B))),
            const SizedBox(height: 15),
            Text(
              'Start typing to search across all shops, categories,\nand premium items in the KIOT Smart Campus.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 17, height: 1.7, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 50),
            Wrap(
              spacing: 15,
              runSpacing: 15,
              alignment: WrapAlignment.center,
              children: ['Burger', 'Notebook', 'Latte', 'Calculator', 'Juice', 'Gifts', 'Tech', 'Uniform', 'Stationery'].map((tag) {
                return ActionChip(
                  label: Text(tag, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  onPressed: () => _searchController.text = tag,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.blue.withOpacity(0.15), width: 2.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. VOICE SEARCH SYSTEM (ANIMATED OVERLAY)
  // ---------------------------------------------------------------------------
  void _showVoiceSearchUI() {
    setState(() => _isVoiceListening = true);
    _voiceRippleController.repeat();
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(60)),
            boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 60)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Listening...', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: -2.0, color: Color(0xFF0F172A))),
              const SizedBox(height: 15),
              const Text('KSCOS Smart AI Search is ready for your command', style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w900)),
              const SizedBox(height: 90),
              _buildVoiceVisualizerRipple(),
              const SizedBox(height: 90),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 22),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(30)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.tips_and_updates_rounded, color: Colors.blue, size: 26),
                    const SizedBox(width: 18),
                    Text('Try: "I want to buy a scientific calculator"', 
                      style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.w900, fontSize: 15, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
              const SizedBox(height: 45),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20)),
                child: const Text('CANCEL VOICE SEARCH', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900, letterSpacing: 2.5, fontSize: 13)),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      setState(() => _isVoiceListening = false);
      _voiceRippleController.stop();
    });
  }

  Widget _buildVoiceVisualizerRipple() {
    return AnimatedBuilder(
      animation: _voiceRippleController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: List.generate(6, (index) {
            final double progress = (_voiceRippleController.value + (index / 6)) % 1.0;
            return Container(
              width: 140 + (200 * progress),
              height: 140 + (200 * progress),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue.withOpacity((1 - progress) * 0.8), width: 4.0),
              ),
            );
          })..add(
            ScaleTransition(
              scale: _pulseController.drive(Tween(begin: 1.0, end: 1.2)),
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF3B82F6)]),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.blue.withOpacity(0.6), blurRadius: 50, spreadRadius: 10)
                  ],
                ),
                child: const Icon(Icons.mic_rounded, color: Colors.white, size: 65),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingVoiceAction() {
    return Positioned(
      bottom: 40,
      right: 30,
      child: FadeTransition(
        opacity: _scrollFadeController,
        child: ScaleTransition(
          scale: _scrollFadeController,
          child: FloatingActionButton.extended(
            onPressed: _showVoiceSearchUI,
            backgroundColor: const Color(0xFF0F172A),
            elevation: 20,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            icon: const Icon(Icons.mic_rounded, color: Colors.white, size: 28),
            label: const Text('SMART VOICE SEARCH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 13)),
          ),
        ),
      ),
    );
  }

  Widget _buildSmartBottomAIBanner() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: ReverseAnimation(_scrollFadeController),
        child: Container(
          height: 120,
          padding: const EdgeInsets.symmetric(horizontal: 30),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white.withOpacity(0), Colors.white],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _aiChipController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, -8 * _aiChipController.value),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 15, offset: const Offset(0, 8))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: Colors.blueAccent, size: 20),
                          const SizedBox(width: 12),
                          const Text('AI SEARCH ACTIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 2.0)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// END OF SEARCH SCREEN IMPLEMENTATION - KIOT SMART CAMPUS ECOSYSTEM
// ---------------------------------------------------------------------------
