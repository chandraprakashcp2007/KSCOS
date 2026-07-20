import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:ui';

/**
 * ============================================================================
 * KSCOS - AI RECOMMENDATION SYSTEM
 * ============================================================================
 * 
 * This screen represents the peak of AI-driven personalized food ordering.
 * It integrates student behavior analysis, campus trends, weather data,
 * and nutritional advisory into a premium futuristic interface.
 * 
 * Key Visuals:
 * - Glassmorphism UI
 * - Pulsing AI highlights
 * - Real-time Match scores
 * - Interactive Chat Assistant
 * ============================================================================
 */

class AIRecommendationScreen extends StatefulWidget {
  const AIRecommendationScreen({super.key});

  @override
  State<AIRecommendationScreen> createState() => _AIRecommendationScreenState();
}

class _AIRecommendationScreenState extends State<AIRecommendationScreen>
    with TickerProviderStateMixin {
  
  // ---------------------------------------------------------------------------
  // ANIMATION CONTROLLERS
  // ---------------------------------------------------------------------------
  late AnimationController _mainEntranceController;
  late AnimationController _aiPulseController;
  late AnimationController _robotFloatController;
  late AnimationController _confidenceController;

  // ---------------------------------------------------------------------------
  // STATE VARIABLES
  // ---------------------------------------------------------------------------
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _chatController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  String _selectedTimeSlot = 'Afternoon';
  String _budgetTier = 'Balanced';
  double _budgetLimit = 200.0;
  bool _isAnalyzing = false;
  int _aiConfidence = 0;

  final List<String> _chatMessages = [
    "AI: Hello Chandra! I've analyzed your recent orders.",
    "AI: Since it's hot today, would you like a Cold Coffee?"
  ];

  // ---------------------------------------------------------------------------
  // THEME COLORS
  // ---------------------------------------------------------------------------
  final Color _primaryGreen = const Color(0xFF0D4D28);
  final Color _accentOrange = const Color(0xFFFF9800);
  final Color _aiPurple = const Color(0xFF6C63FF);
  final Color _bgLight = const Color(0xFFF8FAF8);
  final Color _glassWhite = Colors.white.withOpacity(0.85);

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _simulateAnalysis();
  }

  void _initializeAnimations() {
    _mainEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _aiPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _robotFloatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _confidenceController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _mainEntranceController.forward();
  }

  void _simulateAnalysis() async {
    setState(() => _isAnalyzing = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      _confidenceController.forward();
      for (int i = 0; i <= 98; i++) {
        await Future.delayed(const Duration(milliseconds: 20));
        if (mounted) setState(() => _aiConfidence = i);
      }
      setState(() => _isAnalyzing = false);
    }
  }

  @override
  void dispose() {
    _mainEntranceController.dispose();
    _aiPulseController.dispose();
    _robotFloatController.dispose();
    _confidenceController.dispose();
    _scrollController.dispose();
    _chatController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // MAIN BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      extendBodyBehindAppBar: true,
      appBar: _buildPremiumAppBar(),
      body: Stack(
        children: [
          _buildBackgroundGradients(),
          SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildWelcomeHeroCard(),
                  const SizedBox(height: 30),
                  _buildSmartSearch(),
                  const SizedBox(height: 30),
                  _buildSectionHeader("Recommended For You", "Based on your spicy food preference"),
                  _buildPersonalizedCarousel(),
                  const SizedBox(height: 30),
                  _buildSectionHeader("Smart Time Selection", "Optimization for ${DateTime.now().hour}:00"),
                  _buildTimeBasedSystem(),
                  const SizedBox(height: 30),
                  _buildStudentPersonalityCard(),
                  const SizedBox(height: 30),
                  _buildSectionHeader("Campus Trend Analysis", "Live from KIOT food court"),
                  _buildTrendingInCampus(),
                  const SizedBox(height: 30),
                  _buildHealthAdvisor(),
                  const SizedBox(height: 30),
                  _buildAIComboGenerator(),
                  const SizedBox(height: 30),
                  _buildBudgetAssistant(),
                  const SizedBox(height: 30),
                  _buildWeatherInsights(),
                  const SizedBox(height: 30),
                  _buildFriendGroupSection(),
                  const SizedBox(height: 30),
                  _buildFoodJourneySection(),
                  const SizedBox(height: 30),
                  _buildAIChatAssistant(),
                  const SizedBox(height: 120), // Bottom padding for sticky button
                ],
              ),
            ),
          ),
          _buildStickyBottomAction(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. PREMIUM APP BAR
  // ---------------------------------------------------------------------------

  PreferredSizeWidget _buildPremiumAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _aiPulseController,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [_aiPurple, Colors.cyan, _aiPurple],
                    transform: GradientRotation(_aiPulseController.value * 2 * math.pi),
                  ),
                ),
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.auto_awesome, color: _aiPurple, size: 16),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          const Text(
            "AI Food Assistant",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded, color: Colors.black),
          onPressed: () {},
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: _primaryGreen.withOpacity(0.1),
            child: const Icon(Icons.person_outline, color: Colors.black, size: 20),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. AI WELCOME CARD
  // ---------------------------------------------------------------------------

  Widget _buildWelcomeHeroCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [_primaryGreen, const Color(0xFF1B5E20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Opacity(
                opacity: 0.1,
                child: Icon(Icons.psychology_rounded, size: 200, color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Hello Chandra 👋",
                            style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Your AI Assistant\nis ready",
                            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, height: 1.2),
                          ),
                        ],
                      ),
                      const Spacer(),
                      _buildFloatingRobot(),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: _buildAIGauge("Confidence", "$_aiConfidence%", 0.98),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _simulateAnalysis,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accentOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            elevation: 5,
                          ),
                          child: const Text("Analyze My Taste", style: TextStyle(fontWeight: FontWeight.bold)),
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
    );
  }

  Widget _buildFloatingRobot() {
    return AnimatedBuilder(
      animation: _robotFloatController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 10 * math.sin(_robotFloatController.value * 2 * math.pi)),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 40),
          ),
        );
      },
    );
  }

  Widget _buildAIGauge(String label, String value, double pct) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  value: _aiConfidence / 100,
                  strokeWidth: 4,
                  backgroundColor: Colors.white10,
                  color: Colors.cyanAccent,
                ),
              ),
              const Icon(Icons.bolt, color: Colors.cyanAccent, size: 16),
            ],
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. PERSONALIZED RECOMMENDATION SECTION
  // ---------------------------------------------------------------------------

  Widget _buildPersonalizedCarousel() {
    final suggestions = MockAIData.personalizedItems;
    return SizedBox(
      height: 300,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final item = suggestions[index];
          return _buildPremiumFoodCard(item);
        },
      ),
    );
  }

  Widget _buildPremiumFoodCard(FoodItem item) {
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: const Center(child: Icon(Icons.fastfood_rounded, size: 50, color: Colors.grey)),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _aiPurple,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.white, size: 12),
                      const SizedBox(width: 4),
                      Text("${item.matchScore}% Match", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(item.shopName, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 8),
                Text(
                  "\"${item.aiReason}\"",
                  style: TextStyle(color: _primaryGreen, fontSize: 11, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("₹${item.price}", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _primaryGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. SMART TIME BASED RECOMMENDATIONS
  // ---------------------------------------------------------------------------

  Widget _buildTimeBasedSystem() {
    final times = ['Morning', 'Afternoon', 'Evening'];
    final items = _getTimeBasedItems();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: times.map((t) => _buildTimeChip(t)).toList(),
        ),
        const SizedBox(height: 20),
        _buildGlassContainer(
          child: Column(
            children: items.map((item) => _buildTimeItemRow(item)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeChip(String title) {
    bool isSelected = _selectedTimeSlot == title;
    IconData icon = title == 'Morning' ? Icons.wb_sunny_outlined : title == 'Afternoon' ? Icons.light_mode : Icons.nights_stay_outlined;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedTimeSlot = title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? _primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: isSelected ? [BoxShadow(color: _primaryGreen.withOpacity(0.3), blurRadius: 10)] : [],
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.black54, size: 18),
            const SizedBox(width: 8),
            Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeItemRow(FoodItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.restaurant_menu, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(item.shopName, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("₹${item.price}", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.black87)),
              Text("Popular choice", style: TextStyle(color: _accentOrange, fontSize: 9, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(width: 12),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  List<FoodItem> _getTimeBasedItems() {
    if (_selectedTimeSlot == 'Morning') return MockAIData.morningItems;
    if (_selectedTimeSlot == 'Afternoon') return MockAIData.afternoonItems;
    return MockAIData.eveningItems;
  }

  // ---------------------------------------------------------------------------
  // 6. STUDENT BEHAVIOR ANALYSIS CARD
  // ---------------------------------------------------------------------------

  Widget _buildStudentPersonalityCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _aiPurple.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: _aiPurple.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(Icons.analytics_outlined, color: _aiPurple, size: 24),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Your Food Personality", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                  Text("Spicy Lover 🌶️", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatMini("Favorite", "Fast Food", Icons.category_outlined),
              _buildStatMini("Spending", "₹150 avg", Icons.payments_outlined),
              _buildStatMini("Loyalty", "25 Orders", Icons.stars_rounded),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.lightbulb_outline, color: Colors.amber, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "You order 3x more spicy items than average ECE students.",
                  style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatMini(String label, String val, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey, size: 18),
        const SizedBox(height: 8),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 7. CAMPUS TREND ANALYSIS
  // ---------------------------------------------------------------------------

  Widget _buildTrendingInCampus() {
    final trends = MockAIData.campusTrends;
    return _buildGlassContainer(
      child: Column(
        children: trends.asMap().entries.map((entry) {
          int idx = entry.key;
          var item = entry.value;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Text("${idx + 1}.", style: TextStyle(fontWeight: FontWeight.w900, color: _primaryGreen, fontSize: 18)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          const Icon(Icons.people_alt_outlined, color: Colors.grey, size: 12),
                          const SizedBox(width: 4),
                          Text("${item.orderCount} students ordered", style: const TextStyle(color: Colors.grey, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(10)),
                  child: const Text("HOT 🔥", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 10)),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. AI COMBO GENERATOR
  // ---------------------------------------------------------------------------

  Widget _buildAIComboGenerator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange[800]!, _accentOrange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: _accentOrange.withOpacity(0.3), blurRadius: 15)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_fix_high, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              const Text("AI Combo Suggestion", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                child: const Text("Save ₹40", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ComboIcon(Icons.lunch_dining),
              Icon(Icons.add, color: Colors.white, size: 16),
              _ComboIcon(Icons.bakery_dining),
              Icon(Icons.add, color: Colors.white, size: 16),
              _ComboIcon(Icons.local_bar),
            ],
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              "Spicy Burger + Fries + Coke",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _accentOrange,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text("Create Combo", style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 9. HEALTH AI SECTION
  // ---------------------------------------------------------------------------

  Widget _buildHealthAdvisor() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.health_and_safety_rounded, color: Colors.green, size: 24),
              SizedBox(width: 12),
              Text("Smart Nutrition Advisor", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNutritionMetric("Calories", "450", 0.6, Colors.blue),
              _buildNutritionMetric("Protein", "12g", 0.4, Colors.red),
              _buildNutritionMetric("Carbs", "55g", 0.7, Colors.amber),
              _buildNutritionMetric("Fat", "18g", 0.3, Colors.purple),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.tips_and_updates, color: Colors.green, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "AI Suggestion: Add more protein to your lunch to sustain energy for afternoon labs.",
                    style: TextStyle(color: Colors.green[900], fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionMetric(String label, String val, double pct, Color color) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                value: pct,
                strokeWidth: 5,
                backgroundColor: color.withOpacity(0.1),
                color: color,
              ),
            ),
            Text(val, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 10. BUDGET AI ASSISTANT
  // ---------------------------------------------------------------------------

  Widget _buildBudgetAssistant() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Budget AI Assistant", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: _glassDecoration(color: Colors.white),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Today's Budget:", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  Text("₹${_budgetLimit.toInt()}", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.w900, fontSize: 20)),
                ],
              ),
              Slider(
                value: _budgetLimit,
                min: 50,
                max: 500,
                activeColor: _primaryGreen,
                inactiveColor: _primaryGreen.withOpacity(0.1),
                onChanged: (v) => setState(() => _budgetLimit = v),
              ),
              Row(
                children: [
                  _buildBudgetFilter("Cheap"),
                  const SizedBox(width: 10),
                  _buildBudgetFilter("Balanced"),
                  const SizedBox(width: 10),
                  _buildBudgetFilter("Premium"),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.savings_outlined, color: Colors.amber),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "AI Pick: Veg Thali at Main Canteen (₹80)",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetFilter(String title) {
    bool isSelected = _budgetTier == title;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _budgetTier = title),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? _accentOrange : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[200]!),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 11. FRIEND GROUP RECOMMENDATION
  // ---------------------------------------------------------------------------

  Widget _buildFriendGroupSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Your Friends Like", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: _glassDecoration(color: Colors.white),
          child: Column(
            children: [
              const Row(
                children: [
                  _AvatarStack(),
                  SizedBox(width: 12),
                  Text("Popular among ECE Students", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 20),
              _buildFriendFoodItem("Chicken Biryani", "7 friends ordered this week"),
              _buildFriendFoodItem("Samosa & Tea", "12 friends ordered today"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFriendFoodItem(String name, String sub) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.blue, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.favorite_border, color: Colors.grey, size: 18),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 12. AI CHAT ASSISTANT CARD
  // ---------------------------------------------------------------------------

  Widget _buildAIChatAssistant() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Ask AI Assistant", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        Container(
          height: 350,
          decoration: _glassDecoration(color: Colors.white),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _chatMessages.length,
                  itemBuilder: (context, index) {
                    bool isAI = _chatMessages[index].startsWith("AI:");
                    return _buildChatBubble(_chatMessages[index].replaceFirst(isAI ? "AI: " : "Me: ", ""), isAI);
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _chatController,
                        decoration: InputDecoration(
                          hintText: "Tell AI what you want to eat...",
                          border: InputBorder.none,
                          hintStyle: TextStyle(fontSize: 14, color: Colors.grey[400]),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send_rounded, color: _primaryGreen),
                      onPressed: () {
                        if (_chatController.text.isNotEmpty) {
                          setState(() {
                            _chatMessages.add("Me: ${_chatController.text}");
                            _chatMessages.add("AI: Analyzing... Try our Chicken Combo today.");
                            _chatController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChatBubble(String text, bool isAI) {
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color: isAI ? _primaryGreen.withOpacity(0.1) : _primaryGreen,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isAI ? 0 : 15),
            bottomRight: Radius.circular(isAI ? 15 : 0),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isAI ? Colors.black87 : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 13. WEATHER BASED FOOD
  // ---------------------------------------------------------------------------

  Widget _buildWeatherInsights() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.lightBlue[50],
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hot Weather Today", style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold, fontSize: 12)),
              Text("32°C KIOT Campus", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.icecream_rounded, color: Colors.blue),
              ),
              const SizedBox(height: 4),
              const Text("AI Pick: Ice Cream", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 14. SMART SEARCH
  // ---------------------------------------------------------------------------

  Widget _buildSmartSearch() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
          suffixIcon: Icon(Icons.mic_none_rounded, color: _primaryGreen),
          hintText: "Ask AI: 'I want something high protein'",
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 15. FAVORITE MEMORY SECTION
  // ---------------------------------------------------------------------------

  Widget _buildFoodJourneySection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration(color: Colors.black.withOpacity(0.02)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Your Food Journey", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildJourneyStat("25", "Orders", Colors.orange),
              _buildJourneyStat("560", "Coins", Colors.amber),
              _buildJourneyStat("4.2", "Rating", Colors.blue),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              "Favorite Item: Chicken Burger (Ordered 8 times)",
              style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyStat(String val, String label, Color color) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: color)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 17. PREMIUM BOTTOM ACTION
  // ---------------------------------------------------------------------------

  Widget _buildStickyBottomAction() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 65),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 8,
            shadowColor: _primaryGreen.withOpacity(0.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("EXPLORE AI SUGGESTIONS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2)),
              const SizedBox(width: 12),
              AnimatedBuilder(
                animation: _aiPulseController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(5 * _aiPulseController.value, 0),
                    child: const Icon(Icons.rocket_launch_rounded, size: 24),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER UI METHODS
  // ---------------------------------------------------------------------------

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5)),
        Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: child,
    );
  }

  BoxDecoration _glassDecoration({Color color = Colors.white}) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withOpacity(0.2)),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20)],
    );
  }

  Widget _buildBackgroundGradients() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primaryGreen.withOpacity(0.03),
            ),
          ),
        ),
        Positioned(
          bottom: 100,
          left: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _aiPurple.withOpacity(0.02),
            ),
          ),
        ),
      ],
    );
  }
  
  Color get _primaryColor => _primaryGreen;
}

// -----------------------------------------------------------------------------
// MODELS & MOCK DATA
// -----------------------------------------------------------------------------

class FoodItem {
  final String name;
  final String shopName;
  final double price;
  final int matchScore;
  final String aiReason;
  final int orderCount;

  FoodItem({
    required this.name,
    required this.shopName,
    required this.price,
    this.matchScore = 0,
    this.aiReason = "",
    this.orderCount = 0,
  });
}

class MockAIData {
  static final List<FoodItem> personalizedItems = [
    FoodItem(
      name: "Chicken Burger",
      shopName: "Central Canteen",
      price: 120.0,
      matchScore: 98,
      aiReason: "Because you ordered spicy snacks frequently last week.",
    ),
    FoodItem(
      name: "Peri Peri Fries",
      shopName: "KIOT Food Court",
      price: 80.0,
      matchScore: 94,
      aiReason: "Matches your preference for 'Crispy & Spicy'.",
    ),
    FoodItem(
      name: "Schezwan Noodles",
      shopName: "Wok Station",
      price: 150.0,
      matchScore: 89,
      aiReason: "Similar to your frequently ordered Chicken Fried Rice.",
    ),
  ];

  static final List<FoodItem> morningItems = [
    FoodItem(name: "Idly Sambar", shopName: "Main Canteen", price: 40),
    FoodItem(name: "Filter Coffee", shopName: "Cafe Corner", price: 20),
    FoodItem(name: "Cheese Sandwich", shopName: "Bakery Hub", price: 60),
  ];

  static final List<FoodItem> afternoonItems = [
    FoodItem(name: "Full Veg Meals", shopName: "Main Canteen", price: 80),
    FoodItem(name: "Chicken Biryani", shopName: "Biryani House", price: 180),
    FoodItem(name: "Fresh Watermelon Juice", shopName: "Juice Bar", price: 40),
  ];

  static final List<FoodItem> eveningItems = [
    FoodItem(name: "Onion Samosa", shopName: "Main Canteen", price: 15),
    FoodItem(name: "Paneer Pizza", shopName: "Pizza Station", price: 199),
    FoodItem(name: "Masala Chai", shopName: "Cafe Corner", price: 15),
  ];

  static final List<FoodItem> campusTrends = [
    FoodItem(name: "Zinger Burger", shopName: "KIOT Food Court", price: 130, orderCount: 450),
    FoodItem(name: "Egg Fried Rice", shopName: "Main Canteen", price: 90, orderCount: 320),
    FoodItem(name: "Cold Coffee", shopName: "Juice Bar", price: 60, orderCount: 280),
  ];
}

class _ComboIcon extends StatelessWidget {
  final IconData icon;
  const _ComboIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 30,
      child: Stack(
        children: List.generate(3, (index) {
          return Positioned(
            left: index * 20.0,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: Colors.grey[300],
                child: Icon(Icons.person, size: 12, color: Colors.white),
              ),
            ),
          );
        }),
      ),
    );
  }
}
