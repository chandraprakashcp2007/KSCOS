import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:ui';
import 'payment_screen.dart';

// -----------------------------------------------------------------------------
// DESIGN SYSTEM CONSTANTS
// -----------------------------------------------------------------------------

class KSCOSColors {
  static const Color primary = Color(0xFF0D4D28); // Dark Green
  static const Color primaryLight = Color(0xFF1B5E20);
  static const Color accent = Color(0xFFFF9800); // Orange
  static const Color surface = Color(0xFFF8FAF8);
  static const Color textMain = Color(0xFF2D3436);
  static const Color textSub = Color(0xFF636E72);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassBackground = Color(0x1AFFFFFF);
  static const Color success = Color(0xFF4CAF50);
  static const Color shadow = Color(0x1F000000);
}

class KSCOSSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double screenPadding = 20.0;
  static const double radiusLarge = 28.0;
  static const double radiusMedium = 20.0;
  static const double radiusSmall = 12.0;
}

// -----------------------------------------------------------------------------
// MAIN SCREEN: CHECKOUT SCREEN
// -----------------------------------------------------------------------------

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> with TickerProviderStateMixin {
  
  // ---------------------------------------------------------------------------
  // STATE MANAGEMENT
  // ---------------------------------------------------------------------------
  
  // Selection States
  String _selectedDeliveryMode = 'CLASSROOM DELIVERY';
  String _selectedBlock = 'C Block';
  String _selectedFloor = '2nd Floor';
  bool _isScheduleLater = false;
  bool _isWalletUsed = false;
  bool _isCoinsUsed = false;
  bool _isSummaryExpanded = true;
  bool _isPriorityDelivery = false;

  // Controllers
  final TextEditingController _roomController = TextEditingController(text: 'C302');
  final TextEditingController _landmarkController = TextEditingController();
  
  // Set for multiple selections
  final Set<String> _selectedInstructions = {};
  
  // Animated Values
  double _currentTotal = 317.50; 
  
  // Animation Controllers
  late AnimationController _entranceController;
  late AnimationController _buttonPulseController;
  late AnimationController _stepperController;
  late AnimationController _aiPulseController;
  late AnimationController _mapMarkerController;

  // Mock Data
  final List<Map<String, dynamic>> _orderItems = [
    {
      'name': 'Supreme Veggie Burger',
      'qty': 2,
      'price': 240.0,
      'image': 'https://img.freepik.com/free-photo/delicious-burger-with-fresh-ingredients_23-2150857908.jpg',
      'nutrition': '450 kcal | High Protein'
    },
    {
      'name': 'Crispy French Fries',
      'qty': 1,
      'price': 80.0,
      'image': 'https://img.freepik.com/free-photo/crispy-french-fries-with-ketchup-mayonnaise_1150-26588.jpg',
      'nutrition': '320 kcal | Low Fat'
    }
  ];

  // ---------------------------------------------------------------------------
  // LIFECYCLE
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _updateTotal();
  }

  void _setupAnimations() {
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _buttonPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _stepperController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _aiPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _mapMarkerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _buttonPulseController.dispose();
    _stepperController.dispose();
    _aiPulseController.dispose();
    _mapMarkerController.dispose();
    _roomController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUSINESS LOGIC
  // ---------------------------------------------------------------------------

  double _calculateDeliveryCharge() {
    if (_selectedDeliveryMode == 'SELF PICKUP') return 0.0;
    if (_selectedDeliveryMode == 'CLASSROOM DELIVERY') return 30.0;
    return 40.0;
  }

  void _updateTotal() {
    setState(() {
      double base = 320.0; // Total from Cart
      double gst = base * 0.05;
      double delivery = _calculateDeliveryCharge();
      double platform = 5.0;
      double coupon = 20.0; 
      double wallet = _isWalletUsed ? 50.0 : 0.0;
      double priority = _isPriorityDelivery ? 10.0 : 0.0;
      
      _currentTotal = base + gst + delivery + platform + priority - coupon - wallet;
    });
  }

  // ---------------------------------------------------------------------------
  // UI BUILDER
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KSCOSColors.surface,
      body: Stack(
        children: [
          _buildBackgroundGradient(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildPremiumAppBar(),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: KSCOSSpacing.screenPadding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 10),
                    _buildOrderProgressStepper(),
                    const SizedBox(height: 25),
                    
                    _buildHeroTransitionSection(
                      child: _buildStudentProfileCard(),
                      delay: 100,
                    ),
                    
                    const SizedBox(height: 30),
                    _buildSectionHeader('Confirm Delivery Mode'),
                    _buildHeroTransitionSection(
                      child: _buildDeliveryConfirmationCard(),
                      delay: 200,
                    ),
                    
                    const SizedBox(height: 15),
                    _buildHeroTransitionSection(
                      child: _buildDeliveryModeGrid(),
                      delay: 250,
                    ),

                    const SizedBox(height: 30),
                    _buildSectionHeader('Smart Campus Location'),
                    _buildHeroTransitionSection(
                      child: _buildSmartCampusMapPreview(),
                      delay: 300,
                    ),
                    
                    const SizedBox(height: 15),
                    _buildHeroTransitionSection(
                      child: _buildLocationSelectorCard(),
                      delay: 350,
                    ),

                    const SizedBox(height: 30),
                    _buildSectionHeader('Delivery Timing'),
                    _buildHeroTransitionSection(
                      child: _buildScheduleDeliveryCard(),
                      delay: 400,
                    ),

                    const SizedBox(height: 30),
                    _buildHeroTransitionSection(
                      child: _buildSmartAiAssistantCard(),
                      delay: 500,
                    ),

                    const SizedBox(height: 30),
                    _buildSectionHeader('Food Quality & Safety'),
                    _buildHeroTransitionSection(
                      child: _buildFoodQualityInfoCard(),
                      delay: 600,
                    ),

                    const SizedBox(height: 30),
                    _buildSectionHeader('Delivery Nuances'),
                    _buildHeroTransitionSection(
                      child: _buildInstructionChips(),
                      delay: 700,
                    ),

                    const SizedBox(height: 30),
                    _buildHeroTransitionSection(
                      child: _buildOrderSecuritySection(),
                      delay: 800,
                    ),

                    const SizedBox(height: 30),
                    _buildHeroTransitionSection(
                      child: _buildPremiumOrderSummary(),
                      delay: 900,
                    ),

                    const SizedBox(height: 30),
                    _buildHeroTransitionSection(
                      child: _buildCampusWalletIntegration(),
                      delay: 1000,
                    ),

                    const SizedBox(height: 30),
                    _buildHeroTransitionSection(
                      child: _buildPriceBreakdownCard(),
                      delay: 1100,
                    ),

                    const SizedBox(height: 30),
                    _buildHeroTransitionSection(
                      child: _buildSupportCenterCard(),
                      delay: 1200,
                    ),
                    
                    const SizedBox(height: 160), 
                  ]),
                ),
              ),
            ],
          ),
          _buildStickyActionPanel(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. PREMIUM APP BAR
  // ---------------------------------------------------------------------------

  Widget _buildPremiumAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: _buildCircleAction(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () => Navigator.pop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Hero(
          tag: 'screen_title_checkout',
          child: Material(
            color: Colors.transparent,
            child: Text(
              'Checkout',
              style: TextStyle(
                color: KSCOSColors.textMain,
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: -1,
              ),
            ),
          ),
        ),
        background: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: KSCOSColors.surface.withAlpha(150)),
          ),
        ),
      ),
      actions: [
        _buildCircleAction(icon: Icons.help_outline_rounded, onTap: () {}),
        const SizedBox(width: 8),
        _buildCircleAction(icon: Icons.notifications_none_rounded, onTap: () {}),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildCircleAction({required IconData icon, required VoidCallback onTap}) {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: KSCOSColors.primary.withAlpha(15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(50),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: KSCOSColors.primary, size: 20),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. ORDER PROGRESS INDICATOR
  // ---------------------------------------------------------------------------

  Widget _buildOrderProgressStepper() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 20, offset: Offset(0, 5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStepNode(label: 'Cart', isDone: true, isCurrent: false),
          _buildStepConnector(isDone: true),
          _buildStepNode(label: 'Checkout', isDone: false, isCurrent: true),
          _buildStepConnector(isDone: false),
          _buildStepNode(label: 'Payment', isDone: false, isCurrent: false),
          _buildStepConnector(isDone: false),
          _buildStepNode(label: 'Delivery', isDone: false, isCurrent: false),
        ],
      ),
    );
  }

  Widget _buildStepNode({required String label, required bool isDone, required bool isCurrent}) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: isDone ? KSCOSColors.primary : (isCurrent ? KSCOSColors.accent : Colors.grey[200]),
            shape: BoxShape.circle,
            border: isCurrent ? Border.all(color: KSCOSColors.accent.withAlpha(100), width: 4) : null,
          ),
          child: Icon(
            isDone ? Icons.check_rounded : (isCurrent ? Icons.radio_button_checked_rounded : Icons.lock_rounded),
            color: (isDone || isCurrent) ? Colors.white : Colors.grey[400],
            size: 18,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.w900 : FontWeight.bold,
            color: isCurrent ? KSCOSColors.accent : (isDone ? KSCOSColors.primary : Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildStepConnector({required bool isDone}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18),
        color: isDone ? KSCOSColors.primary : Colors.grey[200],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. STUDENT PROFILE CARD
  // ---------------------------------------------------------------------------

  Widget _buildStudentProfileCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.white.withAlpha(150)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        border: Border.all(color: KSCOSColors.glassBorder, width: 1.5),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 30, offset: Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Stack(
                  children: [
                    const CircleAvatar(
                      radius: 35,
                      backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=kscos_student'),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.stars_rounded, color: KSCOSColors.accent, size: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chandra Prakash',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '23ECE001 • 2nd Year ECE',
                        style: TextStyle(color: KSCOSColors.textSub, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.phone_rounded, size: 12, color: KSCOSColors.primary),
                          const SizedBox(width: 4),
                          Text('+91 98765 43210', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildEditButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditButton() {
    return Container(
      decoration: BoxDecoration(
        color: KSCOSColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: const Icon(Icons.edit_note_rounded, color: KSCOSColors.primary),
        onPressed: () {},
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. SMART DELIVERY CONFIRMATION CARD
  // ---------------------------------------------------------------------------

  Widget _buildDeliveryConfirmationCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 20, offset: Offset(0, 5))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: KSCOSColors.primary.withAlpha(10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.delivery_dining_rounded, color: KSCOSColors.primary, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedDeliveryMode,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: KSCOSColors.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Charge: ₹${_calculateDeliveryCharge().toInt()} • Expected in 20 mins',
                  style: const TextStyle(color: KSCOSColors.textSub, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_rounded, color: Colors.blue, size: 24),
        ],
      ),
    );
  }

  Widget _buildDeliveryModeGrid() {
    return Row(
      children: [
        Expanded(child: _buildMiniModeCard('SELF PICKUP', '🚶', 'Free')),
        const SizedBox(width: 12),
        Expanded(child: _buildMiniModeCard('CLASSROOM DELIVERY', '🚴', '₹30')),
        const SizedBox(width: 12),
        Expanded(child: _buildMiniModeCard('HOSTEL DELIVERY', '🏠', '₹40')),
      ],
    );
  }

  Widget _buildMiniModeCard(String id, String icon, String charge) {
    bool isSelected = _selectedDeliveryMode == id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedDeliveryMode = id);
        _updateTotal();
        HapticFeedback.mediumImpact();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? KSCOSColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[200]!, width: 1.5),
          boxShadow: isSelected ? [BoxShadow(color: KSCOSColors.primary.withAlpha(30), blurRadius: 10)] : [],
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(charge, style: TextStyle(color: isSelected ? Colors.white : KSCOSColors.textMain, fontWeight: FontWeight.w900, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. SMART CAMPUS MAP PREVIEW
  // ---------------------------------------------------------------------------

  Widget _buildSmartCampusMapPreview() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        image: const DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1526778548025-fa2f459cd5c1?ixlib=rb-1.2.1&auto=format&fit=crop&w=1350&q=80'),
          fit: BoxFit.cover,
          opacity: 0.4,
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _mapMarkerController.drive(Tween(begin: 1.0, end: 1.2)),
                  child: const Icon(Icons.location_on_rounded, color: Colors.red, size: 40),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                  child: Text(
                    '$_selectedBlock • $_selectedFloor',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 15,
            right: 15,
            child: FloatingActionButton.small(
              onPressed: () {},
              backgroundColor: Colors.white,
              child: const Icon(Icons.my_location_rounded, color: KSCOSColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSelectorCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 30, offset: Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildSmartDropdown(
                  label: 'BLOCK / ZONE',
                  value: _selectedBlock,
                  items: ['A Block', 'B Block', 'C Block', 'D Block', 'E Block', 'Idea Lab', 'Library', 'Hostel'],
                  onChanged: (v) => setState(() => _selectedBlock = v!),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSmartDropdown(
                  label: 'FLOOR',
                  value: _selectedFloor,
                  items: ['Ground Floor', '1st Floor', '2nd Floor', '3rd Floor', '4th Floor'],
                  onChanged: (v) => setState(() => _selectedFloor = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSmartTextField(
            label: 'ROOM / LAB ID',
            controller: _roomController,
            hint: 'e.g. C302 or ECE Lab',
            icon: Icons.meeting_room_outlined,
          ),
          const SizedBox(height: 20),
          _buildSmartTextField(
            label: 'LANDMARK (OPTIONAL)',
            controller: _landmarkController,
            hint: 'e.g. Near Water Cooler',
            icon: Icons.map_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildSmartDropdown({required String label, required String value, required List<String> items, required ValueChanged<String?> onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: KSCOSColors.textSub)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: KSCOSColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.expand_more_rounded, color: KSCOSColors.primary),
              style: const TextStyle(color: KSCOSColors.textMain, fontWeight: FontWeight.bold, fontSize: 14),
              items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartTextField({required String label, required TextEditingController controller, required String hint, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: KSCOSColors.textSub)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            prefixIcon: Icon(icon, color: KSCOSColors.primary, size: 20),
            filled: true,
            fillColor: KSCOSColors.surface,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.grey[200]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: KSCOSColors.primary, width: 2)),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 6. SMART SCHEDULE DELIVERY
  // ---------------------------------------------------------------------------

  Widget _buildScheduleDeliveryCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 20, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(child: _buildTimeOption(label: 'Deliver Now', active: !_isScheduleLater, icon: Icons.bolt_rounded, onTap: () => setState(() => _isScheduleLater = false))),
                Expanded(child: _buildTimeOption(label: 'Schedule Later', active: _isScheduleLater, icon: Icons.event_note_rounded, onTap: () => setState(() => _isScheduleLater = true))),
              ],
            ),
          ),
          if (_isScheduleLater) 
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(child: _buildPickerButton(label: 'Date', sub: 'Today', icon: Icons.calendar_month_rounded)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildPickerButton(label: 'Time', sub: '12:30 PM', icon: Icons.access_time_filled_rounded)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeOption({required String label, required bool active, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: active ? KSCOSColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? Colors.white : KSCOSColors.textSub, size: 20),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(color: active ? Colors.white : KSCOSColors.textSub, fontWeight: FontWeight.w900, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerButton({required String label, required String sub, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: KSCOSColors.surface, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(icon, color: KSCOSColors.primary, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: KSCOSColors.textSub, fontWeight: FontWeight.bold)),
              Text(sub, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: KSCOSColors.textMain)),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. AI DELIVERY ASSISTANT CARD (UPGRADED)
  // ---------------------------------------------------------------------------

  Widget _buildSmartAiAssistantCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: [BoxShadow(color: Colors.blue.withAlpha(30), blurRadius: 25, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        child: Stack(
          children: [
            Positioned(right: -20, top: -20, child: Opacity(opacity: 0.1, child: Icon(Icons.auto_awesome_rounded, size: 150, color: Colors.white))),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ScaleTransition(
                        scale: _aiPulseController.drive(Tween(begin: 1.0, end: 1.1)),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                          child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text('KSCOS Smart Delivery AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.greenAccent, borderRadius: BorderRadius.circular(20)),
                        child: const Text('LIVE', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildAiStat(label: 'Preparation', value: '12 Mins', icon: Icons.restaurant_rounded),
                      _buildAiStat(label: 'Traffic', value: 'Low', icon: Icons.traffic_rounded),
                      _buildAiStat(label: 'Delay Prediction', value: '0 Mins', icon: Icons.timer_off_rounded),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 32),
                  Row(
                    children: [
                      const Icon(Icons.route_rounded, color: Colors.white70, size: 14),
                      const SizedBox(width: 8),
                      Text('Best Route: Canteen -> Main Library Path -> $_selectedBlock', style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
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

  Widget _buildAiStat({required String label, required String value, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 8. FOOD QUALITY INFORMATION
  // ---------------------------------------------------------------------------

  Widget _buildFoodQualityInfoCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 20, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.green.withAlpha(20), shape: BoxShape.circle),
                child: const Icon(Icons.health_and_safety_rounded, color: Colors.green),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kitchen Status: Preparing', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    Text('ISO 22000 Certified Hygiene', style: TextStyle(color: KSCOSColors.textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const Icon(Icons.verified_user_rounded, color: Colors.blue, size: 24),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildQualityMetric('Food Safety Score', '98%', Colors.green),
              _buildQualityMetric('Prep Time', '10m', Colors.orange),
              _buildQualityMetric('Freshness', 'Guaranteed', Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQualityMetric(String l, String v, Color c) {
    return Column(
      children: [
        Text(l, style: const TextStyle(fontSize: 9, color: KSCOSColors.textSub, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(v, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: c)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 9. DELIVERY NUANCES (INSTRUCTIONS)
  // ---------------------------------------------------------------------------

  Widget _buildInstructionChips() {
    final instructions = ['Call Before Arrival', 'Near Lift', 'Near Stairs', 'Leave At Security', 'Wait Outside Class', 'Ring Bell', 'Handle Carefully'];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: instructions.map((ins) {
        bool isSelected = _selectedInstructions.contains(ins);
        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedInstructions.remove(ins);
              } else {
                _selectedInstructions.add(ins);
              }
            });
            HapticFeedback.lightImpact();
          },
          borderRadius: BorderRadius.circular(15),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? KSCOSColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[300]!),
              boxShadow: isSelected ? [BoxShadow(color: KSCOSColors.primary.withAlpha(30), blurRadius: 10)] : [],
            ),
            child: Text(
              ins,
              style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold, color: isSelected ? Colors.white : KSCOSColors.textSub),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // 10. ORDER SECURITY SECTION
  // ---------------------------------------------------------------------------

  Widget _buildOrderSecuritySection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_rounded, color: Colors.orange, size: 20),
              SizedBox(width: 10),
              Text('KSCOS SECURE ORDER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSecurityFeature(Icons.check_circle_rounded, 'Student Verification via KIOT ID'),
          _buildSecurityFeature(Icons.verified_user_rounded, 'Campus Verified Delivery Partners'),
          _buildSecurityFeature(Icons.password_rounded, 'OTP Based Delivery Handoff'),
          const SizedBox(height: 20),
          const Divider(color: Colors.white24),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ORDER REFERENCE ID:', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
              Text('KSCOS-284-91', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityFeature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.greenAccent, size: 16),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 11. PREMIUM ORDER SUMMARY
  // ---------------------------------------------------------------------------

  Widget _buildPremiumOrderSummary() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 20, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isSummaryExpanded = !_isSummaryExpanded),
            borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded, color: KSCOSColors.primary),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order Summary', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        Text('2 Items from KIOT Main Canteen', style: TextStyle(color: KSCOSColors.textSub, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Icon(_isSummaryExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: KSCOSColors.primary),
                ],
              ),
            ),
          ),
          if (_isSummaryExpanded) 
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                children: _orderItems.map((item) => _buildOrderSummaryItem(item)).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryItem(Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(item['image'], width: 60, height: 60, fit: BoxFit.cover),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                const SizedBox(height: 4),
                Text('Qty: ${item['qty']} • ₹${item['price'].toInt()}', style: const TextStyle(color: KSCOSColors.textSub, fontSize: 12, fontWeight: FontWeight.bold)),
                Text(item['nutrition'], style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Icon(Icons.info_outline_rounded, color: Colors.grey, size: 18),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 12. CAMPUS WALLET INTEGRATION
  // ---------------------------------------------------------------------------

  Widget _buildCampusWalletIntegration() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0D4D28), Color(0xFF1B5E20)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: [BoxShadow(color: KSCOSColors.primary.withAlpha(40), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CAMPUS WALLET', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  SizedBox(height: 4),
                  Text('₹250.00', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                ],
              ),
              Switch(
                value: _isWalletUsed,
                onChanged: (v) {
                  setState(() => _isWalletUsed = v);
                  _updateTotal();
                },
                activeThumbColor: KSCOSColors.accent,
                activeTrackColor: Colors.white24,
                inactiveThumbColor: Colors.white70,
                inactiveTrackColor: Colors.white10,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildWalletAction(icon: Icons.stars_rounded, label: '560 Coins', sub: 'Use 100 for ₹10', onTap: () {
                setState(() => _isCoinsUsed = !_isCoinsUsed);
                _updateTotal();
              }),
              const SizedBox(width: 12),
              _buildWalletAction(icon: Icons.history_rounded, label: 'History', sub: 'Recent usage', onTap: () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalletAction({required IconData icon, required String label, required String sub, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(15)),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                  Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 13. PRICE BREAKDOWN
  // ---------------------------------------------------------------------------

  Widget _buildPriceBreakdownCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 40, offset: Offset(0, 15))],
        border: Border.all(color: KSCOSColors.primary.withAlpha(20)),
      ),
      child: Column(
        children: [
          _buildBillRow('Subtotal', 320.0),
          _buildBillRow('GST (5%)', 16.0),
          _buildBillRow('Delivery Partner Fee', _calculateDeliveryCharge()),
          _buildBillRow('Secure Platform Fee', 5.0),
          _buildBillRow('Applied Coupon (SAVE20)', -20.0, isDiscount: true),
          if (_isWalletUsed) _buildBillRow('Wallet Redeemed', -50.0, isDiscount: true),
          if (_isPriorityDelivery) _buildBillRow('Priority Queue Fee', 10.0),
          const SizedBox(height: 20),
          const Divider(thickness: 1.5),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5)),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _currentTotal),
                duration: const Duration(seconds: 1),
                builder: (context, val, child) {
                  return Text('₹${val.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: KSCOSColors.primary));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(String label, double val, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDiscount ? Colors.green : KSCOSColors.textSub, fontWeight: isDiscount ? FontWeight.w900 : FontWeight.w500)),
          Text('${val < 0 ? '-' : ''}₹${val.abs().toStringAsFixed(2)}', style: TextStyle(fontWeight: isDiscount ? FontWeight.w900 : FontWeight.w700, color: isDiscount ? Colors.green : KSCOSColors.textMain)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 14. SUPPORT CENTER CARD
  // ---------------------------------------------------------------------------

  Widget _buildSupportCenterCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KSCOSSpacing.radiusLarge),
        boxShadow: const [BoxShadow(color: KSCOSColors.shadow, blurRadius: 20, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.withAlpha(20), shape: BoxShape.circle), child: const Icon(Icons.support_agent_rounded, color: Colors.blue)),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Need Assistance?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text('24/7 Campus Support Desk', style: TextStyle(color: KSCOSColors.textSub, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildSupportAction('Call Helpline', Icons.phone_enabled_rounded, Colors.green),
              const SizedBox(width: 12),
              _buildSupportAction('Chat With AI', Icons.chat_bubble_rounded, Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSupportAction(String l, IconData i, Color c) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: c.withAlpha(15), borderRadius: BorderRadius.circular(15), border: Border.all(color: c.withAlpha(30))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(i, color: c, size: 16),
            const SizedBox(width: 8),
            Text(l, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 17. PREMIUM CHECKOUT BUTTON
  // ---------------------------------------------------------------------------

  Widget _buildStickyActionPanel() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 40, offset: const Offset(0, -10))],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TOTAL PAYABLE', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text('₹${_currentTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: KSCOSColors.primary)),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: AnimatedBuilder(
                animation: _buttonPulseController,
                builder: (context, child) {
                  return Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF0D4D28), Color(0xFF2E7D32)]),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: KSCOSColors.primary.withAlpha(70),
                          blurRadius: 15 + (_buttonPulseController.value * 10),
                          spreadRadius: _buttonPulseController.value * 5,
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.heavyImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PaymentScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                          SizedBox(width: 12),
                          Text('PROCEED TO PAYMENT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER WIDGETS
  // ---------------------------------------------------------------------------

  Widget _buildBackgroundGradient() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF1F8F4)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(width: 4, height: 20, decoration: BoxDecoration(color: KSCOSColors.accent, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5)),
        ],
      ),
    );
  }

  Widget _buildHeroTransitionSection({required Widget child, required int delay}) {
    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, _) {
        final start = delay / 1200;
        final anim = CurvedAnimation(
          parent: _entranceController,
          curve: Interval(start, math.min(start + 0.4, 1.0), curve: Curves.easeOutCubic),
        );
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - anim.value)),
            child: child,
          ),
        );
      },
    );
  }
}
