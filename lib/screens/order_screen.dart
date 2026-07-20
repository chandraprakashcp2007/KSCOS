import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:badges/badges.dart' as badges;
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:animations/animations.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:percent_indicator/percent_indicator.dart';

// Internal Model Imports
import '../models/order_model.dart';
import '../models/order_status.dart';
import '../models/order_item_model.dart';
import '../models/delivery_partner_model.dart';

/// KSCOS (KSR Smart Campus Ordering System)
/// Premium Order Screen Implementation
/// Created by Senior Flutter Developer

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late ConfettiController _confettiController;
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  String _searchQuery = "";

  // Mock Data for the demonstration of premium features
  late List<OrderModel> _orders;
  
  @override
    void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    // Simulate initial loading
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _orders = _getMockOrders();
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _confettiController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<OrderModel> _getMockOrders() {
    final now = DateTime.now();
    return [
      OrderModel.empty().copyWith(
        id: "KSCOS-2024-8892",
        customerName: "Chandra",
        registerNumber: "21CSR021",
        department: "Computer Science",
        year: 3,
        paymentMethod: "Campus Wallet",
        paymentStatus: "Paid",
        deliveryType: "Classroom Delivery",
        pickupCounter: "N/A",
        deliveryBlock: "CSE Block",
        deliveryRoom: "CS-302",
        floor: 3,
        queueNumber: 12,
        orderPlacedAt: now,
        grandTotal: 245.50,
        orderStatus: OrderModel.preparingStatus,
        items: [
          OrderItemModel.sample().copyWith(id: "1", productName: "Paneer Butter Masala", unitPrice: 180, quantity: 1),
          OrderItemModel.sample().copyWith(id: "2", productName: "Butter Naan", unitPrice: 40, quantity: 2),
        ],
        partner: const DeliveryPartner(
          id: "DP-101",
          name: "Rahul Kumar",
          staffId: "ST-882",
          imageUrl: "https://example.com/rahul.jpg",
          rating: 4.8,
          phoneNumber: "+91 9876543210",
        ),
      ),
      OrderModel.empty().copyWith(
        id: "KSCOS-2024-8888",
        customerName: "Chandra",
        registerNumber: "21CSR021",
        department: "Computer Science",
        year: 3,
        paymentMethod: "UPI",
        paymentStatus: "Paid",
        deliveryType: "Hostel Delivery",
        pickupCounter: "N/A",
        deliveryBlock: "Godavari Hostel",
        deliveryRoom: "G-405",
        floor: 4,
        queueNumber: 5,
        orderPlacedAt: now.subtract(const Duration(hours: 2)),
        grandTotal: 120.00,
        orderStatus: OrderModel.deliveredStatus,
        items: [
          OrderItemModel.sample().copyWith(id: "3", productName: "Chicken Biryani", unitPrice: 120, quantity: 1),
        ],
      ),
      OrderModel.empty().copyWith(
        id: "KSCOS-2024-8701",
        customerName: "Chandra",
        registerNumber: "21CSR021",
        department: "Computer Science",
        year: 3,
        paymentMethod: "Campus Wallet",
        paymentStatus: "Paid",
        deliveryType: "Pickup",
        pickupCounter: "Counter 4",
        deliveryBlock: "Main Canteen",
        deliveryRoom: "N/A",
        floor: 0,
        queueNumber: 45,
        orderPlacedAt: now.subtract(const Duration(days: 1)),
        grandTotal: 85.00,
        orderStatus: OrderModel.cancelledStatus,
        items: [
          OrderItemModel.sample().copyWith(id: "4", productName: "Masala Dosa", unitPrice: 85, quantity: 1),
        ],
      ),
    ];
  }

  Future<void> _handleRefresh() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _orders = _getMockOrders();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Stack(
        children: [
          // Background Gradient Base
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF1B5E20).withOpacity(0.05),
                    const Color(0xFFF5F7FA),
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          LiquidPullToRefresh(
            onRefresh: _handleRefresh,
            color: const Color(0xFF1B5E20),
            backgroundColor: Colors.white,
            showChildOpacityTransition: false,
            springAnimationDurationInMilliseconds: 500,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(),
                _buildHeroSection(),
                _buildSearchBarSection(),
                _buildFilterTabs(),
                _buildMainContent(),
                _buildOrderHistoryHeader(),
                _buildOrderHistoryList(),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),

          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.orange, Colors.purple, Colors.blue],
            ),
          ),
          
          _buildFloatingAIButton(),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white.withOpacity(0.8),
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(color: Colors.transparent),
        ),
      ),
      centerTitle: false,
      title: Text(
        "Order Hub",
        style: GoogleFonts.poppins(
          color: const Color(0xFF1B5E20),
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2),
      actions: [
        IconButton(
          icon: const badges.Badge(
            badgeContent: Text('2', style: TextStyle(color: Colors.white, fontSize: 10)),
            child: Icon(Icons.notifications_none_rounded, color: Color(0xFF1B5E20), size: 28),
          ),
          onPressed: () {},
        ).animate().scale(delay: 200.ms),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () {},
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFF1B5E20).withOpacity(0.1),
              child: const Icon(Icons.person_outline_rounded, color: Color(0xFF1B5E20), size: 22),
            ),
          ),
        ).animate().scale(delay: 300.ms),
      ],
    );
  }

  Widget _buildHeroSection() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Column(
          children: [
            const OrderHeader(
              userName: "Chandra",
              todaySpending: 365.50,
              rewardPoints: 1250,
              activeOrdersCount: 1,
            ),
            const SizedBox(height: 20),
            const AIInsightCard(
              insight: "Students from ECE usually order Mango Lassi with this meal.",
              predictionType: "KSCOS Smart Insight",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBarSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: SearchSection(
          onChanged: (val) => setState(() => _searchQuery = val),
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _FilterTabsDelegate(
        child: Container(
          color: const Color(0xFFF5F7FA).withOpacity(0.95),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorSize: TabBarIndicatorSize.label,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B5E20).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            labelColor: Colors.white,
            labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelColor: Colors.grey[600],
            dividerColor: Colors.transparent,
            tabs: const [
              Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("All"))),
              Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Preparing"))),
              Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Cooking"))),
              Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Out For Delivery"))),
              Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Delivered"))),
              Tab(child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Cancelled"))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_isLoading) {
      return const SliverToBoxAdapter(child: LoadingWidget());
    }

    final filteredOrders = _orders.where((o) {
      final matchesSearch = o.items.any((i) => i.productName.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          o.id.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesTab = _tabController.index == 0 || _matchesStatusTab(o.status);
      return matchesSearch && matchesTab;
    }).toList();

    if (filteredOrders.isEmpty) {
      return const SliverToBoxAdapter(child: EmptyState());
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final order = filteredOrders[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 800),
            child: SlideAnimation(
              verticalOffset: 100.0,
              curve: Curves.easeOutQuart,
              child: FadeInAnimation(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: OrderCard(
                    order: order,
                    onTrack: () => _showTrackingDetails(order),
                  ),
                ),
              ),
            ),
          );
        },
        childCount: filteredOrders.length,
      ),
    );
  }

  bool _matchesStatusTab(OrderStatus status) {
    switch (_tabController.index) {
      case 1: // Preparing
        return status == OrderStatus.received || 
               status == OrderStatus.paymentVerified || 
               status == OrderStatus.kitchenAccepted ||
               status == OrderStatus.chefAssigned;
      case 2: // Cooking
        return status == OrderStatus.cooking || 
               status == OrderStatus.qualityCheck || 
               status == OrderStatus.packing;
      case 3: // Out For Delivery
        return status == OrderStatus.campusDispatch || 
               status == OrderStatus.nearBuilding || 
               status == OrderStatus.nearClassroom;
      case 4: // Delivered
        return status == OrderStatus.delivered;
      case 5: // Cancelled
        return status == OrderStatus.cancelled;
      default: return false;
    }
  }

  Widget _buildOrderHistoryHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Order History",
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            TextButton(
              onPressed: () {},
              child: Text("See All", style: GoogleFonts.poppins(color: const Color(0xFF1B5E20), fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderHistoryList() {
    final history = _orders.where((o) => o.status == OrderStatus.delivered).toList();
    
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final order = history[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 600),
            child: FadeInAnimation(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: OrderHistoryCard(order: order),
              ),
            ),
          );
        },
        childCount: history.length,
      ),
    );
  }

  Widget _buildFloatingAIButton() {
    return Positioned(
      bottom: 30,
      right: 20,
      child: OpenContainer(
        transitionDuration: const Duration(milliseconds: 800),
        openBuilder: (context, _) => const AISmartPredictionScreen(),
        closedElevation: 10,
        closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        closedColor: const Color(0xFF7B1FA2),
        closedBuilder: (context, openContainer) => FloatingActionButton.extended(
          onPressed: openContainer,
          backgroundColor: Colors.transparent,
          elevation: 0,
          label: Text("KSCOS AI", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
          icon: Lottie.network(
            'https://assets10.lottiefiles.com/packages/lf20_9n4mjY.json',
            height: 35,
            errorBuilder: (c, e, s) => const Icon(Icons.auto_awesome, color: Colors.white),
          ),
        ),
      ),
    ).animate().scale(delay: 1.5.seconds, curve: Curves.elasticOut);
  }

  void _showTrackingDetails(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        snap: true,
        builder: (context, scrollController) => TrackingDetailSheet(
          order: order,
          scrollController: scrollController,
        ),
      ),
    );
  }
}

// --- SUB-WIDGETS ---

class OrderHeader extends StatelessWidget {
  final String userName;
  final double todaySpending;
  final int rewardPoints;
  final int activeOrdersCount;

  const OrderHeader({
    super.key,
    required this.userName,
    required this.todaySpending,
    required this.rewardPoints,
    required this.activeOrdersCount,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      height: 220,
      width: double.infinity,
      blur: 25,
      alignment: Alignment.center,
      border: 1.5,
      linearGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF1B5E20).withOpacity(0.85),
          const Color(0xFF43A047).withOpacity(0.6),
        ],
      ),
      borderGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(0.5),
          Colors.white.withOpacity(0.1),
        ],
      ),
      borderRadius: 35.0,
      child: Stack(
        children: [
          // Premium Wave Background
          Positioned.fill(
            child: CustomPaint(
              painter: WavePainter(color: Colors.white.withOpacity(0.05)),
            ),
          ),
          
          // Floating Food Icons
          _buildFloatingIcon(Icons.fastfood_rounded, 40, -10, 0.1),
          _buildFloatingIcon(Icons.icecream_rounded, 160, 280, 0.05),
          _buildFloatingIcon(Icons.local_pizza_rounded, 20, 220, 0.08),

          Padding(
            padding: const EdgeInsets.all(28.0),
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
                          "Good Afternoon, $userName 👋",
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "You have $activeOrdersCount active orders",
                          style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.8), fontSize: 13),
                        ),
                      ],
                    ),
                    _buildAIBadge(),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildHeaderStat("Spending", "₹$todaySpending", Icons.payments_outlined),
                    _buildHeaderStat("Rewards", "$rewardPoints", Icons.stars_rounded),
                    _buildHeaderStat("Live ETA", "12m", Icons.timer_outlined),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 1.seconds).scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildFloatingIcon(IconData icon, double top, double left, double opacity) {
    return Positioned(
      top: top,
      left: left,
      child: Icon(icon, size: 80, color: Colors.white.withOpacity(opacity))
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: 15, duration: 3.seconds, curve: Curves.easeInOut)
          .rotate(begin: -0.1, end: 0.1),
    );
  }

  Widget _buildAIBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.amber, size: 16),
          const SizedBox(width: 6),
          Text(
            "PREMIUM",
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
          ),
        ],
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds, color: Colors.white24);
  }

  Widget _buildHeaderStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
        Text(label, style: GoogleFonts.poppins(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}

class SearchSection extends StatelessWidget {
  final Function(String) onChanged;

  const SearchSection({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GlassmorphicContainer(
            height: 60,
            width: double.infinity,
            blur: 10,
            border: 1,
            linearGradient: LinearGradient(colors: [Colors.white, Colors.white.withOpacity(0.8)]),
            borderGradient: LinearGradient(
              colors: [Colors.white.withOpacity(0.5), Colors.white.withOpacity(0.2)],
            ),
            borderRadius: 25.0,
            child: TextField(
              onChanged: onChanged,
              style: GoogleFonts.poppins(fontSize: 15),
              decoration: InputDecoration(
                hintText: "Search your food journey...",
                hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF1B5E20), size: 26),
                suffixIcon: Container(
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                  child: const Icon(Icons.mic_none_rounded, color: Color(0xFF1B5E20), size: 20),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF43A047)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: const Color(0xFF1B5E20).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 6)),
            ],
          ),
          child: const Icon(Icons.tune_rounded, color: Colors.white, size: 28),
        ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
      ],
    ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1);
  }
}

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTrack;

  const OrderCard({super.key, required this.order, required this.onTrack});

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      height: 320,
      width: double.infinity,
      blur: 20,
      border: 1.5,
      linearGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Colors.white.withOpacity(0.5)],
      ),
      borderGradient: LinearGradient(
        colors: [const Color(0xFF1B5E20).withOpacity(0.2), const Color(0xFF43A047).withOpacity(0.1)],
      ),
      borderRadius: 35.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTrack,
          borderRadius: BorderRadius.circular(35.0),
          splashColor: const Color(0xFF1B5E20).withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: 'order_img_${order.id}',
                      child: Container(
                        width: 85,
                        height: 85,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))],
                          image: const DecorationImage(
                            image: NetworkImage("https://images.unsplash.com/photo-1512621776951-a57141f2eefd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80"),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  order.items.first.productName,
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              _buildStatusChip(order.status),
                            ],
                          ),
                          Text(
                            "${order.items.length} Items • ${order.campusName}",
                            style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.qr_code_2_rounded, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(order.id, style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 11, fontWeight: FontWeight.w600)),
                              const Spacer(),
                              Text("₹${order.totalAmount}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: const Color(0xFF1B5E20))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(height: 1, thickness: 0.5),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildQuickInfo(Icons.auto_awesome_rounded, "${order.estimatedTimeMinutes}m", "AI ETA", const Color(0xFF7B1FA2)),
                    _buildQuickInfo(Icons.location_on_rounded, order.deliveryBlock, "Block", Colors.orange),
                    _buildQuickInfo(Icons.wallet_rounded, order.paymentMethod, "Wallet", Colors.blue),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildActionButton("Live Tracking", onTrack, true),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: _buildActionButton("Details", () {}, false),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1);
  }

  Widget _buildStatusChip(OrderStatus status) {
    final color = status == OrderStatus.delivered ? Colors.green : (status == OrderStatus.cooking ? Colors.orange : Colors.blue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        status.label.split(' ').first.toUpperCase(),
        style: GoogleFonts.poppins(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String value, String label, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[500])),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String text, VoidCallback onTap, bool isPrimary) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: isPrimary ? const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF43A047)]) : null,
        color: isPrimary ? null : Colors.grey[100],
        boxShadow: isPrimary ? [BoxShadow(color: const Color(0xFF1B5E20).withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))] : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Center(
            child: Text(
              text,
              style: GoogleFonts.poppins(color: isPrimary ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }
}

class OrderHistoryCard extends StatelessWidget {
  final OrderModel order;

  const OrderHistoryCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              image: const DecorationImage(
                image: NetworkImage("https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.items.first.productName, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)),
                Text("${order.items.length} Items • ₹${order.totalAmount}", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                Text(
                  "Delivered on ${order.orderDate.day} ${_getMonth(order.orderDate.month)}",
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          PremiumButton(
            text: "Reorder",
            onPressed: () {},
            height: 35,
            width: 90,
          ),
        ],
      ),
    );
  }

  String _getMonth(int m) {
    return ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m - 1];
  }
}

class TrackingDetailSheet extends StatelessWidget {
  final OrderModel order;
  final ScrollController scrollController;

  const TrackingDetailSheet({super.key, required this.order, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(45)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30)],
      ),
      child: Stack(
        children: [
          ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(28),
            children: [
              const SizedBox(height: 10),
              Center(child: Container(width: 45, height: 5, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Estimated Delivery", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13)),
                      Text("12:45 PM Today", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
                    ],
                  ),
                  _buildAITag(),
                ],
              ),
              const SizedBox(height: 30),
              const LiveDeliveryMapCard(),
              const SizedBox(height: 40),
              Text("Order Journey", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 25),
              StatusTimeline(currentStatus: order.status),
              const SizedBox(height: 40),
              if (order.partner != null) DeliveryPartnerSection(partner: order.partner!),
              const SizedBox(height: 40),
              PaymentBreakdownCard(order: order),
              const SizedBox(height: 40),
              _buildActionButtons(),
              const SizedBox(height: 50),
            ],
          ),
          // Top Sticky Gradient for drag handle area if needed
        ],
      ),
    );
  }

  Widget _buildAITag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFF7B1FA2).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Color(0xFF7B1FA2), size: 14),
          const SizedBox(width: 6),
          Text("AI PRECISE", style: GoogleFonts.poppins(color: const Color(0xFF7B1FA2), fontWeight: FontWeight.bold, fontSize: 10)),
        ],
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds);
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: PremiumButton(text: "Call Partner", onPressed: () {}, isPrimary: false, icon: Icons.call_rounded)),
            const SizedBox(width: 15),
            Expanded(child: PremiumButton(text: "Live Chat", onPressed: () {}, icon: Icons.chat_bubble_rounded)),
          ],
        ),
        const SizedBox(height: 15),
        PremiumButton(text: "Cancel Order", onPressed: () {}, isPrimary: false, color: Colors.red[50], textColor: Colors.red),
      ],
    );
  }
}

class LiveDeliveryMapCard extends StatelessWidget {
  const LiveDeliveryMapCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35.0),
        boxShadow: [BoxShadow(color: const Color(0xFF1B5E20).withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 15))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35.0),
        child: Stack(
          children: [
            // Mock Map View
            Image.network(
              "https://api.mapbox.com/styles/v1/mapbox/streets-v11/static/-122.4241,37.78,14.25,0,60/600x400?access_token=mock", // Mock URL
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (c, e, s) => Container(color: Colors.grey[200], child: const Icon(Icons.map_rounded, size: 50, color: Colors.grey)),
            ),
            
            // Map Overlay
            Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.5)]))),
            
            // Animated Delivery Icon
            Center(
              child: Lottie.network(
                'https://assets5.lottiefiles.com/packages/lf20_tll0j4bb.json',
                height: 140,
              ),
            ),

            // Live Stats Overlay
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: GlassmorphicContainer(
                height: 70,
                width: double.infinity,
                blur: 15,
                border: 0,
                linearGradient: LinearGradient(colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.7)]),
                borderGradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.5), Colors.white.withOpacity(0.2)],
                ),
                borderRadius: 20.0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMapStat("Distance", "0.8 KM", Icons.route_rounded),
                    _buildMapStat("Speed", "22 KM/H", Icons.speed_rounded),
                    _buildMapStat("Rider", "4.9 ⭐", Icons.stars_rounded),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapStat(String label, String value, IconData icon) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: const Color(0xFF1B5E20)),
            const SizedBox(width: 4),
            Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600])),
      ],
    );
  }
}

class StatusTimeline extends StatelessWidget {
  final OrderStatus currentStatus;

  const StatusTimeline({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    final displayStatuses = [
      OrderStatus.received,
      OrderStatus.kitchenAccepted,
      OrderStatus.cooking,
      OrderStatus.packing,
      OrderStatus.campusDispatch,
      OrderStatus.nearClassroom,
      OrderStatus.delivered
    ];

    return Column(
      children: List.generate(displayStatuses.length, (index) {
        final status = displayStatuses[index];
        final isCompleted = _isCompleted(status);
        final isCurrent = status == currentStatus;
        
        return IntrinsicHeight(
          child: Row(
            children: [
              Column(
                children: [
                  _buildStatusNode(isCompleted, isCurrent),
                  if (index != displayStatuses.length - 1)
                    Expanded(
                      child: Container(
                        width: 3,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: isCompleted ? const Color(0xFF1B5E20) : Colors.grey[200],
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ).animate(onPlay: isCurrent ? (c) => c.repeat() : null).shimmer(duration: 2.seconds),
                    ),
                ],
              ),
              const SizedBox(width: 25),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status.label,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                          color: isCurrent ? const Color(0xFF1B5E20) : (isCompleted ? Colors.black87 : Colors.grey[400]),
                        ),
                      ),
                      Text(
                        status.description,
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              ),
              if (isCurrent)
                Lottie.network(
                  'https://assets2.lottiefiles.com/packages/lf20_m6cuL6.json', // Pulse
                  height: 30,
                ),
            ],
          ),
        );
      }),
    );
  }

  bool _isCompleted(OrderStatus status) {
    return status.index < currentStatus.index;
  }

  Widget _buildStatusNode(bool isCompleted, bool isCurrent) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isCompleted || isCurrent ? const Color(0xFF1B5E20) : Colors.white,
        border: Border.all(color: isCompleted || isCurrent ? const Color(0xFF1B5E20) : Colors.grey[300]!, width: 2),
        boxShadow: isCurrent ? [BoxShadow(color: const Color(0xFF1B5E20).withOpacity(0.3), blurRadius: 12, spreadRadius: 4)] : null,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : (isCurrent ? Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)) : null),
      ),
    ).animate(onPlay: isCurrent ? (c) => c.repeat() : null).scale(duration: 1.seconds, begin: const Offset(1, 1), end: const Offset(1.15, 1.15));
  }
}

class DeliveryPartnerSection extends StatelessWidget {
  final DeliveryPartner partner;

  const DeliveryPartnerSection({super.key, required this.partner});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.white, Colors.grey[50]!]),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: [
          badges.Badge(
            position: badges.BadgePosition.bottomEnd(bottom: 0, end: 0),
            badgeStyle: const badges.BadgeStyle(badgeColor: Colors.green),
            child: CircleAvatar(
              radius: 35,
              backgroundImage: NetworkImage(partner.imageUrl.isEmpty ? "https://ui-avatars.com/api/?name=${partner.name}&background=random" : partner.imageUrl),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(partner.name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
                Text("Campus Hero • ${partner.staffId}", style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                    Text(" ${partner.rating}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(width: 10),
                    Text("500+ Deliveries", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentBreakdownCard extends StatelessWidget {
  final OrderModel order;

  const PaymentBreakdownCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      height: 350,
      width: double.infinity,
      blur: 10,
      border: 1,
      linearGradient: LinearGradient(colors: [Colors.grey[50]!, Colors.white]),
      borderGradient: LinearGradient(
        colors: [const Color(0xFF1B5E20).withOpacity(0.2), const Color(0xFF43A047).withOpacity(0.1)],
      ),
      borderRadius: 35.0,
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Payment Details", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 25),
            _row("Subtotal", "₹${order.totalAmount - 15}"),
            _row("Taxes & GST", "₹10.00"),
            _row("Platform Fee", "₹5.00"),
            _row("Delivery Charge", "FREE", isHighlight: true),
            const Divider(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total Paid", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20)),
                Text("₹${order.totalAmount}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 22, color: const Color(0xFF1B5E20))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String l, String v, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 14)),
          Text(v, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: isHighlight ? Colors.green : Colors.black87)),
        ],
      ),
    );
  }
}

class PremiumButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;
  final IconData? icon;
  final Color? color;
  final Color? textColor;
  final double? width;
  final double height;

  const PremiumButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.icon,
    this.color,
    this.textColor,
    this.width,
    this.height = 55,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isPrimary && color == null ? const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF43A047)]) : null,
        color: color ?? (isPrimary ? null : Colors.white),
        border: !isPrimary ? Border.all(color: Colors.grey[200]!) : null,
        boxShadow: isPrimary ? [BoxShadow(color: (color ?? const Color(0xFF1B5E20)).withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6))] : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, color: textColor ?? (isPrimary ? Colors.white : Colors.black87), size: 18), const SizedBox(width: 8)],
              Text(
                text,
                style: GoogleFonts.poppins(color: textColor ?? (isPrimary ? Colors.white : Colors.black87), fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AISmartPredictionScreen extends StatelessWidget {
  const AISmartPredictionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text("KSCOS AI", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            Lottie.network('https://assets10.lottiefiles.com/packages/lf20_9n4mjY.json', height: 250),
            Text("Smart Campus Insights", style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _buildMetric("Kitchen Load", "Low", Colors.green, 0.3),
            _buildMetric("Crowd Probability", "High (Class Break)", Colors.red, 0.85),
            _buildMetric("Avg. Delivery Time", "14 mins", Colors.blue, 0.5),
            const SizedBox(height: 40),
            _buildRecommendedTomorrow(),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String l, String v, Color c, double p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              Text(v, style: GoogleFonts.poppins(color: c, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          LinearPercentIndicator(
            lineHeight: 10.0,
            percent: p,
            backgroundColor: c.withOpacity(0.1),
            progressColor: c,
            barRadius: const Radius.circular(10),
            animation: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedTomorrow() {
    return GlassmorphicContainer(
      height: 180,
      width: double.infinity,
      blur: 10,
      border: 1,
      linearGradient: LinearGradient(colors: [const Color(0xFF7B1FA2).withOpacity(0.1), Colors.white]),
      borderGradient: LinearGradient(
        colors: [const Color(0xFF7B1FA2).withOpacity(0.2), Colors.white.withOpacity(0.1)],
      ),
      borderRadius: 30.0,
      child: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Color(0xFF7B1FA2), size: 30),
            const SizedBox(height: 10),
            Text("AI Recommended for Tomorrow", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Text(
              "Based on your 11 AM break, we suggest the 'Campus Power Combo' - High protein for your lab session.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class AIInsightCard extends StatelessWidget {
  final String insight;
  final String predictionType;

  const AIInsightCard({super.key, required this.insight, required this.predictionType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF7B1FA2).withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF7B1FA2).withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Lottie.network('https://assets10.lottiefiles.com/packages/lf20_9n4mjY.json', height: 40),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(predictionType, style: GoogleFonts.poppins(color: const Color(0xFF7B1FA2), fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1)),
                Text(insight, style: GoogleFonts.poppins(fontSize: 13, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: List.generate(
            3,
            (i) => Shimmer.fromColors(
              baseColor: Colors.grey[200]!,
              highlightColor: Colors.white,
              child: Container(
                height: 250,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(35)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 60),
        Lottie.network('https://assets10.lottiefiles.com/packages/lf20_ygiu5nqt.json', height: 280),
        Text("Your Cravings are waiting!", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 10),
        Text("Start ordering from your favorite campus shops.", style: GoogleFonts.poppins(color: Colors.grey[500])),
        const SizedBox(height: 35),
        PremiumButton(text: "Explore Canteens", onPressed: () {}, width: 220),
      ],
    ).animate().fadeIn();
  }
}

class WavePainter extends CustomPainter {
  final Color color;
  WavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(size.width * 0.25, size.height * 0.6, size.width * 0.5, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.75, size.height * 1.0, size.width, size.height * 0.7);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _FilterTabsDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _FilterTabsDelegate({required this.child});

  @override
  double get minExtent => 70.0;
  @override
  double get maxExtent => 70.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_FilterTabsDelegate oldDelegate) => false;
}
