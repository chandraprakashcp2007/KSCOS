import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// MARK: - Models & Constants

/// Model representing a Support Ticket
class SupportTicket {
  final String id;
  final String category;
  final String status;
  final String priority;
  final DateTime date;
  final String description;

  SupportTicket({
    required this.id,
    required this.category,
    required this.status,
    required this.priority,
    required this.date,
    required this.description,
  });
}

/// Model representing an FAQ Item
class FAQItem {
  final String question;
  final String answer;
  bool isExpanded;

  FAQItem({
    required this.question,
    required this.answer,
    this.isExpanded = false,
  });
}

/// Model representing a Help Category
class HelpCategory {
  final String title;
  final IconData icon;
  final Color color;

  HelpCategory({
    required this.title,
    required this.icon,
    required this.color,
  });
}

/// Model representing a Quick Help action
class QuickHelpItem {
  final String title;
  final IconData icon;
  final Color color;

  QuickHelpItem({
    required this.title,
    required this.icon,
    required this.color,
  });
}

// MARK: - HelpSupportScreen

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> with TickerProviderStateMixin {
  // Animation Controllers
  late final AnimationController _backgroundController;
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final AnimationController _waveController;
  late final AnimationController _floatingActionController;
  
  // Interaction Controllers
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  late final PageController _categoryPageController;

  // State Variables
  int _selectedRating = 0;
  String _searchQuery = "";
  bool _isSearching = false;

  // Dummy Data for Backend Integration Preparation
  final List<FAQItem> _faqs = [
    FAQItem(
      question: "How to place an order?",
      answer: "Navigate to the home screen, browse through various campus stalls, add items to your basket, and click 'Checkout'. You can choose between instant pickup or scheduled pickup.",
    ),
    FAQItem(
      question: "How to cancel an order?",
      answer: "Orders can be cancelled from the 'Recent Orders' section within 2 minutes of placement. Once the vendor accepts the order, cancellation is subject to approval.",
    ),
    FAQItem(
      question: "How to get a refund?",
      answer: "If an order is cancelled or payment fails, the amount will be automatically credited to your KSCOS Wallet within 24 hours. For bank accounts, it may take 3-5 business days.",
    ),
    FAQItem(
      question: "How to track my order?",
      answer: "Go to the 'Activity' tab or click on the active order banner on the home screen to see real-time status updates from the kitchen.",
    ),
    FAQItem(
      question: "Payment failed but amount deducted?",
      answer: "This usually happens due to network issues. Our system audits such transactions every 4 hours and initiates automatic refunds. Check your wallet balance after some time.",
    ),
    FAQItem(
      question: "Coupon not working?",
      answer: "Ensure the minimum order value is met and the coupon is not expired. Some coupons are valid only for specific departments or time slots.",
    ),
    FAQItem(
      question: "Wallet balance not updating?",
      answer: "Pull down to refresh the wallet screen. If it still doesn't update, wait for 10 minutes as there might be a minor delay in ledger syncing.",
    ),
    FAQItem(
      question: "QR Code pickup issue?",
      answer: "Ensure your brightness is at maximum and the screen is clean. If the scanner fails, you can provide the 4-digit order PIN to the vendor.",
    ),
  ];

  final List<SupportTicket> _recentTickets = [
    SupportTicket(
      id: "#KS-99281",
      category: "Payments",
      status: "Resolved",
      priority: "High",
      date: DateTime.now().subtract(const Duration(days: 1)),
      description: "Double deduction during canteen payment.",
    ),
    SupportTicket(
      id: "#KS-99045",
      category: "Order Issue",
      status: "In Progress",
      priority: "Medium",
      date: DateTime.now().subtract(const Duration(days: 3)),
      description: "Received incorrect item from Juice Junction.",
    ),
    SupportTicket(
      id: "#KS-98722",
      category: "App Bug",
      status: "Open",
      priority: "Low",
      date: DateTime.now().subtract(const Duration(days: 5)),
      description: "Dark mode transition flicker on settings page.",
    ),
  ];

  final List<HelpCategory> _categories = [
    HelpCategory(title: "Orders", icon: Icons.shopping_bag_outlined, color: Colors.blue),
    HelpCategory(title: "Payments", icon: Icons.account_balance_wallet_outlined, color: Colors.green),
    HelpCategory(title: "Coupons", icon: Icons.local_offer_outlined, color: Colors.orange),
    HelpCategory(title: "Wallet", icon: Icons.account_balance_outlined, color: Colors.purple),
    HelpCategory(title: "Profile", icon: Icons.person_outline_rounded, color: Colors.indigo),
    HelpCategory(title: "Food Court", icon: Icons.fastfood_outlined, color: Colors.red),
    HelpCategory(title: "Stationery", icon: Icons.edit_note_rounded, color: Colors.teal),
    HelpCategory(title: "Gift Shop", icon: Icons.card_giftcard_rounded, color: Colors.pink),
  ];

  final List<QuickHelpItem> _quickHelpItems = [
    QuickHelpItem(title: "Live Chat", icon: Icons.chat_bubble_outline_rounded, color: Colors.blue),
    QuickHelpItem(title: "Call Support", icon: Icons.phone_outlined, color: Colors.green),
    QuickHelpItem(title: "WhatsApp", icon: Icons.message_outlined, color: const Color(0xFF25D366)),
    QuickHelpItem(title: "Email Support", icon: Icons.alternate_email_rounded, color: Colors.orange),
    QuickHelpItem(title: "Raise Ticket", icon: Icons.confirmation_number_outlined, color: Colors.purple),
    QuickHelpItem(title: "Campus Office", icon: Icons.business_outlined, color: Colors.teal),
    QuickHelpItem(title: "Report Bug", icon: Icons.bug_report_outlined, color: Colors.redAccent),
    QuickHelpItem(title: "Emergency", icon: Icons.emergency_outlined, color: Colors.red),
  ];

  @override
  void initState() {
    super.initState();
    
    // Background Particle Animation
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    // Entrance Animation for entire screen
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();

    // Pulse animation for badges and indicators
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Wave animation for background effect
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    // Floating action button specific animation
    _floatingActionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scrollController = ScrollController();
    _searchController = TextEditingController();
    _categoryPageController = PageController(viewportFraction: 0.85);

    _searchController.addListener(() {
      setState(() {
        _isSearching = _searchController.text.isNotEmpty;
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _entranceController.dispose();
    _pulseController.dispose();
    _waveController.dispose();
    _floatingActionController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _categoryPageController.dispose();
    super.dispose();
  }

  // MARK: - Private Builder Methods

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: Listenable.merge([_backgroundController, _waveController]),
      builder: (context, child) {
        return Stack(
          children: [
            // Base Gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).colorScheme.primary.withOpacity(0.05),
                    Theme.of(context).colorScheme.secondary.withOpacity(0.05),
                    Theme.of(context).colorScheme.surface,
                  ],
                ),
              ),
            ),
            // Wave Effect
            CustomPaint(
              painter: WavePainter(_waveController.value),
              size: Size.infinite,
            ),
            // Floating Particles
            CustomPaint(
              painter: ParticlePainter(_backgroundController.value),
              size: Size.infinite,
            ),
            // Glass Blur Layers
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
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
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.6),
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        "Help & Support",
        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _entranceController,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(_entranceController),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: GlassCard(
              borderRadius: 30,
              child: Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Help Center",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "How can we help you today?",
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.flash_on_rounded, color: Colors.green, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  "Avg. response: 2 mins",
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildSupportIllustration(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSupportIllustration() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 10 * math.sin(_pulseController.value * math.pi)),
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1 * _pulseController.value),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Icon(
              Icons.support_agent_rounded,
              size: 50,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: GlassCard(
          borderRadius: 20,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: "Search help articles...",
              hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
              prefixIcon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.primary),
              suffixIcon: Icon(Icons.mic_none_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickHelp() {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = _quickHelpItems[index];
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
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(item.icon, color: item.color, size: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          childCount: _quickHelpItems.length,
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              "Help Categories",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: GlassCard(
                    width: 110,
                    borderRadius: 20,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(cat.icon, color: cat.color, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            cat.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 16),
              child: Text(
                "Frequently Asked Questions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ..._faqs.map((faq) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    borderRadius: 20,
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        iconColor: Theme.of(context).colorScheme.primary,
                        title: Text(
                          faq.question,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            child: Text(
                              faq.answer,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                height: 1.6,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportTickets() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Text(
                    "Support Activity",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text("View History"),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._recentTickets.map((ticket) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    borderRadius: 20,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      title: Row(
                        children: [
                          Text(
                            ticket.id,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(ticket.status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              ticket.status.toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(ticket.status),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            ticket.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.category_outlined, size: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                              const SizedBox(width: 4),
                              Text(ticket.category, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
                              const SizedBox(width: 12),
                              Icon(Icons.calendar_today_rounded, size: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                              const SizedBox(width: 4),
                              Text("${ticket.date.day}/${ticket.date.month}/${ticket.date.year}", style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
                            ],
                          ),
                        ],
                      ),
                      onTap: () {},
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Resolved": return Colors.green;
      case "In Progress": return Colors.blue;
      case "Open": return Colors.orange;
      default: return Colors.grey;
    }
  }

  Widget _buildContactCard() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GlassCard(
          borderRadius: 24,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  Theme.of(context).colorScheme.secondary.withOpacity(0.05),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Campus Help Desk",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                _buildContactInfoRow(Icons.location_on_rounded, "Main Admin Block, KIOT", "Visit us personally for faster resolution."),
                const SizedBox(height: 16),
                _buildContactInfoRow(Icons.alternate_email_rounded, "support@kiot.ac.in", "Expected response time: 2-4 hours."),
                const SizedBox(height: 16),
                _buildContactInfoRow(Icons.phone_iphone_rounded, "+91 427 2482888", "Available Mon-Sat, 9:00 AM - 5:00 PM."),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactInfoRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeedback() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 16),
              child: Text(
                "How was your experience?",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            GlassCard(
              borderRadius: 24,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          onPressed: () => setState(() => _selectedRating = index + 1),
                          icon: AnimatedScale(
                            scale: _selectedRating == index + 1 ? 1.2 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              index < _selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: Colors.amber,
                              size: 40,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                      ),
                      child: const TextField(
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: "Share your feedback...",
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _showFeedbackSuccess,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 0,
                        ),
                        child: const Text("SUBMIT FEEDBACK", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeedbackSuccess() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Feedback",
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: AlertDialog(
              backgroundColor: Colors.transparent,
              contentPadding: EdgeInsets.zero,
              content: GlassCard(
                borderRadius: 30,
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 60),
                      ),
                      const SizedBox(height: 24),
                      const Text("Feedback Received!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(
                        "Thank you for helping us improve KSCOS. Your input is valuable to our team.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("GREAT"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(onPressed: () {}, child: const Text("Privacy Policy")),
                Text(" • ", style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2))),
                TextButton(onPressed: () {}, child: const Text("Terms & Conditions")),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              "App Version: 3.2.1-PRO",
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 11),
            ),
            const SizedBox(height: 4),
            Text(
              "Powered by KSCOS Enterprise Solutions",
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 11),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingButton() {
    return AnimatedBuilder(
      animation: _floatingActionController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.4 * _floatingActionController.value),
                blurRadius: 20 * _floatingActionController.value,
                spreadRadius: 8 * _floatingActionController.value,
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.secondary,
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text(
                "AI ASSISTANT",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 13,
                ),
              ),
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
              _buildQuickHelp(),
              _buildCategories(),
              _buildFaqSection(),
              _buildSupportTickets(),
              _buildContactCard(),
              _buildFeedback(),
              _buildBottomSection(),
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

class GlassCard extends StatelessWidget {
  final Widget child;
  final double? height;
  final double? width;
  final double borderRadius;

  const GlassCard({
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
            color: Theme.of(context).colorScheme.surface.withOpacity(0.4),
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
  final List<Particle> particles = List.generate(20, (index) => Particle());

  ParticlePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blue.withOpacity(0.05);

    for (var particle in particles) {
      final x = (particle.baseX + math.sin(animationValue * 2 * math.pi + particle.offset) * 100) % size.width;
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
  final double size = math.Random().nextDouble() * 8 + 3;
  final double speed = math.Random().nextDouble() * 0.1 + 0.05;
  final double offset = math.Random().nextDouble() * 2 * math.pi;
}

class WavePainter extends CustomPainter {
  final double animationValue;
  WavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.03)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.8);

    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        size.height * 0.8 + 25 * math.sin((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)),
      );
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
    
    // Secondary wave
    paint.color = Colors.purple.withOpacity(0.02);
    final path2 = Path();
    path2.moveTo(0, size.height * 0.75);
    for (double i = 0; i <= size.width; i++) {
      path2.lineTo(
        i,
        size.height * 0.75 + 30 * math.cos((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)),
      );
    }
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) => true;
}
