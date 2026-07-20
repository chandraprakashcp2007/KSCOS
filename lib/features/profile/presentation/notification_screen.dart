import 'dart:ui';
import 'package:flutter/material.dart';

/// A premium, production-quality notification screen featuring Material 3,
/// Glassmorphism design, and extensive animations.
/// 
/// This screen follows a clean architecture style for the presentation layer,
/// utilizing private methods for modular UI building.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with TickerProviderStateMixin {
  // Animation Controllers
  late final AnimationController _mainEntranceController;
  late final AnimationController _backgroundGradientController;
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;

  // State Variables
  bool _isLoading = false;
  bool _hasError = false;
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Orders', 'Payments', 'Offers', 'System'];
  
  // Internal State for Demo
  List<Map<String, dynamic>> _notifications = [];
  final List<Map<String, dynamic>> _rawDummyData = [
    {
      'id': '1',
      'title': 'Order Delivered',
      'desc': 'Your order #KS-9921 from "Spicy Kitchen" has been delivered to your hostel block.',
      'time': 'Just now',
      'category': 'Orders',
      'priority': 'High',
      'isRead': false,
      'isFavorite': false,
      'icon': Icons.delivery_dining_rounded,
      'color': Colors.greenAccent,
    },
    {
      'id': '2',
      'title': 'Subscription Renewal',
      'desc': 'Your Premium Gold membership was successfully renewed for 12 months.',
      'time': '12m ago',
      'category': 'Payments',
      'priority': 'Normal',
      'isRead': true,
      'isFavorite': true,
      'icon': Icons.stars_rounded,
      'color': Colors.amberAccent,
    },
    {
      'id': '3',
      'title': 'Flash Sale Alert!',
      'desc': 'Exclusive 40% OFF on all beverages at the Central Plaza. Valid for 2 hours.',
      'time': '45m ago',
      'category': 'Offers',
      'priority': 'Medium',
      'isRead': false,
      'isFavorite': false,
      'icon': Icons.bolt_rounded,
      'color': Colors.orangeAccent,
    },
    {
      'id': '4',
      'title': 'System Maintenance',
      'desc': 'The kscos app will undergo scheduled maintenance from 2 AM to 4 AM tonight.',
      'time': '2h ago',
      'category': 'System',
      'priority': 'High',
      'isRead': false,
      'isFavorite': false,
      'icon': Icons.settings_suggest_rounded,
      'color': Colors.lightBlueAccent,
    },
    {
      'id': '5',
      'title': 'Payment Failed',
      'desc': 'The transaction for order #KS-9905 failed. Please check your wallet balance.',
      'time': '5h ago',
      'category': 'Payments',
      'priority': 'High',
      'isRead': false,
      'isFavorite': false,
      'icon': Icons.error_outline_rounded,
      'color': Colors.redAccent,
    },
    {
      'id': '6',
      'title': 'New Feedback Request',
      'desc': 'How was your experience with "Quick Bites"? Share your thoughts.',
      'time': '1d ago',
      'category': 'System',
      'priority': 'Normal',
      'isRead': true,
      'isFavorite': false,
      'icon': Icons.rate_review_rounded,
      'color': Colors.purpleAccent,
    },
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _searchController = TextEditingController();

    _mainEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _backgroundGradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);

    _loadInitialData();
  }

  void _loadInitialData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _notifications = List.from(_rawDummyData);
        _isLoading = false;
      });
      _mainEntranceController.forward();
    }
  }

  @override
  void dispose() {
    _mainEntranceController.dispose();
    _backgroundGradientController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _notifications = List.from(_rawDummyData);
      _isLoading = false;
    });
  }

  void _deleteNotification(String id) {
    setState(() {
      _notifications.removeWhere((element) => element['id'] == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          _buildAnimatedBackground(isDark, size),
          RefreshIndicator(
            onRefresh: () async => _onRefresh(),
            displacement: 100,
            color: Colors.blueAccent,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                _buildAppBar(isDark),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(isDark),
                        const SizedBox(height: 24),
                        _buildSearchBar(isDark),
                        const SizedBox(height: 24),
                        _buildFilterChips(isDark),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                if (_isLoading)
                  _buildLoadingState(isDark)
                else if (_hasError)
                  _buildErrorState()
                else if (_notifications.isEmpty)
                  _buildEmptyState(isDark)
                else
                  _buildNotificationList(isDark),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFAB(isDark),
    );
  }

  // --- Private UI Builders ---

  Widget _buildAnimatedBackground(bool isDark, Size size) {
    return AnimatedBuilder(
      animation: _backgroundGradientController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F0F0F) : Colors.grey[50],
              ),
            ),
            Positioned(
              top: -size.height * 0.2 + (_backgroundGradientController.value * 50),
              right: -size.width * 0.2,
              child: Container(
                width: size.width * 0.8,
                height: size.width * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.blueAccent.withValues(alpha: isDark ? 0.15 : 0.08),

                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: size.height * 0.1 - (_backgroundGradientController.value * 30),
              left: -size.width * 0.3,
              child: Container(
                width: size.width,
                height: size.width,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF6A11CB).withValues(alpha: isDark ? 0.12 : 0.06),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.transparent),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 0,
      collapsedHeight: 70,
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      centerTitle: false,
      leadingWidth: 70,
      leading: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: _buildBlurIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () => Navigator.pop(context),
          isDark: isDark,
        ),
      ),
      title: Text(
        "Notifications",
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w800,
          fontSize: 22,
          letterSpacing: -0.5,
        ),
      ),
      actions: [
        _buildBlurIconButton(
          icon: Icons.search_rounded,
          onTap: () {},
          isDark: isDark,
        ),
        const SizedBox(width: 12),
        _buildBlurIconButton(
          icon: Icons.tune_rounded,
          onTap: () => _showFilterBottomSheet(isDark),
          isDark: isDark,
        ),
        const SizedBox(width: 12),
        _buildBlurIconButton(
          icon: Icons.more_horiz_rounded,
          onTap: () {},
          isDark: isDark,
        ),
        const SizedBox(width: 20),
      ],
    );
  }

  Widget _buildBlurIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
              ),
            ),
            child: Icon(icon, size: 20, color: isDark ? Colors.white : Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    int unreadCount = _notifications.where((n) => !n['isRead']).length;

    return FadeTransition(
      opacity: _mainEntranceController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _mainEntranceController,
          curve: Curves.easeOutCubic,
        )),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Recent Activity",
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    "$unreadCount New Updates Today",
                    style: const TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            Hero(
              tag: 'notif_icon',
              child: Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.blueAccent, Color(0xFF6A11CB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
        ),
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          hintText: "Search your updates...",
          hintStyle: TextStyle(
            color: isDark ? Colors.white38 : Colors.black38,
            fontSize: 15,
          ),
          prefixIcon: Icon(Icons.search_rounded, color: isDark ? Colors.white38 : Colors.black38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildFilterChips(bool isDark) {
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = filter),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Colors.blueAccent 
                      : (isDark ? Colors.white.withOpacity(0.05) : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected 
                        ? Colors.blueAccent 
                        : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: Colors.blueAccent.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ] : [],
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : (isDark ? Colors.white60 : Colors.black54),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationList(bool isDark) {
    // Filter dummy data based on selected category
    final filteredList = _selectedFilter == 'All' 
        ? _notifications 
        : _notifications.where((n) => n['category'] == _selectedFilter).toList();

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final notification = filteredList[index];
            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 600 + (index * 100)),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 40 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: _buildNotificationCard(notification, isDark),
            );
          },
          childCount: filteredList.length,
        ),
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> data, bool isDark) {
    return Dismissible(
      key: Key(data['id']),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) => _deleteNotification(data['id']),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 30),
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent.withOpacity(0.8),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 32),
            SizedBox(height: 4),
            Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: isDark ? [] : [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: isDark 
                    ? Colors.white.withOpacity(data['isRead'] ? 0.04 : 0.08)
                    : Colors.white.withOpacity(data['isRead'] ? 0.8 : 1.0),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: !data['isRead'] 
                      ? Colors.blueAccent.withOpacity(0.4) 
                      : (isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05)),
                  width: !data['isRead'] ? 1.5 : 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => setState(() => data['isRead'] = true),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCardIcon(data, isDark),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildCategoryChip(data),
                                  const Spacer(),
                                  Text(
                                    data['time'],
                                    style: TextStyle(
                                      color: isDark ? Colors.white38 : Colors.black38,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                data['title'],
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontSize: 17,
                                  fontWeight: !data['isRead'] ? FontWeight.w800 : FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                data['desc'],
                                style: TextStyle(
                                  color: isDark ? Colors.white60 : Colors.black54,
                                  fontSize: 14,
                                  height: 1.5,
                                  letterSpacing: 0.1,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  if (data['priority'] == 'High')
                                    _buildPriorityBadge(Colors.redAccent, "URGENT"),
                                  if (data['priority'] == 'Medium')
                                    _buildPriorityBadge(Colors.orangeAccent, "IMPORTANT"),
                                  const Spacer(),
                                  _buildActionButtons(data, isDark),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardIcon(Map<String, dynamic> data, bool isDark) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: data['color'].withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: data['color'].withOpacity(0.2)),
          ),
          child: Icon(data['icon'], color: data['color'], size: 28),
        ),
        if (!data['isRead'])
          Positioned(
            top: -2,
            right: -2,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: isDark ? Colors.black : Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueAccent.withOpacity(0.5),
                          blurRadius: 4,
                        )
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

  Widget _buildCategoryChip(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: data['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        data['category'].toUpperCase(),
        style: TextStyle(
          color: data['color'],
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(Color color, String label) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 4, height: 4, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> data, bool isDark) {
    return Row(
      children: [
        _buildMicroIconButton(
          icon: data['isFavorite'] ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: data['isFavorite'] ? Colors.amber : (isDark ? Colors.white24 : Colors.black.withOpacity(0.24)),
          onTap: () => setState(() => data['isFavorite'] = !data['isFavorite']),
        ),
        const SizedBox(width: 8),
        _buildMicroIconButton(
          icon: Icons.share_outlined,
          color: isDark ? Colors.white24 : Colors.black.withOpacity(0.24),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildMicroIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: FadeTransition(
        opacity: _mainEntranceController,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.0),
              duration: const Duration(seconds: 2),
              curve: Curves.easeInOutSine,
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
              child: Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_off_outlined,
                  size: 100,
                  color: Colors.blueAccent.withOpacity(0.2),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "All Caught Up!",
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: Text(
                "You have no new notifications. Check back later for campus updates.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _onRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text("Refresh Stream", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _ShimmerCard(isDark: isDark),
          childCount: 5,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 80, color: Colors.redAccent),
            const SizedBox(height: 20),
            const Text("Connection Interrupted", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("We couldn't fetch your notifications.", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            OutlinedButton(
              onPressed: () => setState(() => _hasError = false),
              child: const Text("Try Again"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(bool isDark) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 500),
      offset: _scrollController.hasClients && _scrollController.offset > 100 ? Offset.zero : const Offset(0, 0),
      child: FloatingActionButton.extended(
        onPressed: () {
          setState(() {
            for (var n in _notifications) {
              n['isRead'] = true;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("All marked as read"),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.blueAccent,
            ),
          );
        },
        backgroundColor: Colors.blueAccent,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.done_all_rounded, color: Colors.white),
        label: const Text(
          "Clear All",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  void _showFilterBottomSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white12 : Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                "Filter & Sort",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 24),
              const Text("Category", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _filters.map((f) => _buildBottomSheetChip(f, _selectedFilter == f, isDark)).toList(),
              ),
              const SizedBox(height: 24),
              const Text("Status", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                children: [
                  _buildBottomSheetChip("Unread Only", false, isDark),
                  _buildBottomSheetChip("Starred", false, isDark),
                ],
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text(
                    "Apply Changes",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetChip(String label, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blueAccent.withOpacity(0.1) : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? Colors.blueAccent : Colors.transparent),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.blueAccent : (isDark ? Colors.white70 : Colors.black87),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Shimmer effect widget for loading states
class _ShimmerCard extends StatefulWidget {
  final bool isDark;
  const _ShimmerCard({required this.isDark});

  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          height: 130,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: widget.isDark ? Colors.white.withOpacity(0.03) : Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  alignment: Alignment(_shimmerController.value * 3 - 1.5, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          (widget.isDark ? Colors.white : Colors.black).withOpacity(0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(width: 58, height: 58, decoration: BoxDecoration(color: widget.isDark ? Colors.white10 : Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(20))),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(width: 60, height: 12, decoration: BoxDecoration(color: widget.isDark ? Colors.white10 : Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(4))),
                          const SizedBox(height: 12),
                          Container(width: double.infinity, height: 16, decoration: BoxDecoration(color: widget.isDark ? Colors.white10 : Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(4))),
                          const SizedBox(height: 8),
                          Container(width: 150, height: 14, decoration: BoxDecoration(color: widget.isDark ? Colors.white10 : Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(4))),
                        ],
                      ),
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
}
