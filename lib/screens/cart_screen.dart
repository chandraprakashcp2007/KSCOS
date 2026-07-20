import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'checkout_screen.dart';

/**
 * ============================================================================
 * KSCOS - KIOT Smart Campus Ordering System
 * ============================================================================
 * 
 * File: cart_screen.dart
 * Description: A premium, production-level shopping cart screen for the 
 * KSCOS application. Built with Flutter Material 3, custom animations, 
 * and a campus-themed professional UI.
 * 
 * Architect: Senior Flutter Architect & UI/UX Designer
 * Version: 1.0.0
 * 
 * Features:
 * - Dynamic Cart Management
 * - Multi-tier Delivery Selection (Campus-specific)
 * - Intelligent Campus Location Mapping
 * - AI-powered Food Recommendations
 * - Advanced Coupon & Discount Engine
 * - Integrated Campus Wallet System
 * - Real-time Order Tracking Simulation
 * - Comprehensive Price Breakdown
 * - Modern Glassmorphism & Material 3 Components
 * 
 * Technical Stack:
 * - Flutter Latest Stable
 * - Material 3 Design
 * - Custom Animation Controllers
 * - Clean Component-based Architecture
 * ============================================================================
 */

/// The main Cart Screen for KSCOS Application.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> with TickerProviderStateMixin {
  
  // ---------------------------------------------------------------------------
  // STATE MANAGEMENT VARIABLES
  // ---------------------------------------------------------------------------
  
  // Core Cart Data
  late List<CartItem> _cartItems;
  late List<FoodItem> _aiRecommendations;
  
  // Selection States
  String _selectedDeliveryType = 'Classroom Delivery'; 
  String _selectedBlock = 'C Block';
  String _selectedFloor = '2nd Floor';
  
  // Controllers
  final TextEditingController _roomController = TextEditingController(text: 'C302');
  final TextEditingController _landmarkController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  
  // User Preferences
  final Set<String> _selectedInstructions = {};
  final Set<String> _selectedNotes = {};
  
  // Coupon Logic
  bool _isCouponApplied = false;
  double _couponDiscount = 0.0;
  String _appliedCouponCode = '';
  
  // Wallet Logic
  bool _isWalletUsed = false;
  final double _walletBalance = 450.0;
  double _walletDiscountValue = 0.0;

  // New Features State
  bool _isPriorityDelivery = false;
  final List<FoodItem> _favoriteItems = [];
  late List<FoodItem> _recentOrderItems;

  // Animation Controllers
  late AnimationController _checkoutButtonController;
  late AnimationController _timerController;
  late AnimationController _pulseController;
  
  // Layout Constants
  final double _horizontalPadding = 20.0;
  final Color _primaryGreen = const Color(0xFF0D4D28);
  final Color _accentGold = const Color(0xFFFFD700);
  final Color _bgLight = const Color(0xFFF8FAF8);

  // ---------------------------------------------------------------------------
  // INITIALIZATION & DISPOSAL
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _initializeData();
    _setupAnimations();
  }

  void _initializeData() {
    _cartItems = _getMockCartData();
    _aiRecommendations = _getMockAIRecommendations();
    _recentOrderItems = _getMockRecentOrderData();
  }

  void _setupAnimations() {
    // Continuous pulse for the checkout button to draw attention
    _checkoutButtonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Simulation for delivery timer
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1200), // 20 minutes
    )..forward();

    // Pulse for AI badge
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _checkoutButtonController.dispose();
    _timerController.dispose();
    _pulseController.dispose();
    _roomController.dispose();
    _landmarkController.dispose();
    _couponController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUSINESS LOGIC & CALCULATIONS
  // ---------------------------------------------------------------------------
  
  /// Calculates the raw subtotal of all items in the cart.
  double get _subtotal => _cartItems.fold(0, (sum, item) => sum + (item.food.price * item.quantity));
  
  /// Determines delivery charge based on user selection.
  double get _deliveryCharge {
    switch (_selectedDeliveryType) {
      case 'Self Pickup': return 0.0;
      case 'Classroom Delivery': return 30.0;
      case 'Hostel Delivery': return 40.0;
      default: return 0.0;
    }
  }
  
  /// GST Calculation (Fixed at 5% for campus food).
  double get _gst => _subtotal * 0.05;
  
  /// Platform fee for technology maintenance.
  double get _platformFee => 5.0;
  
  /// Final calculation for the total amount due.
  double get _grandTotal {
    double total = _subtotal + _gst + _deliveryCharge + _platformFee - _couponDiscount;
    if (_isPriorityDelivery) total += 10.0;
    if (_isWalletUsed) {
      // Logic: Max usage of 50 or balance, whichever is lower
      _walletDiscountValue = math.min(total, math.min(_walletBalance, 50.0));
      total -= _walletDiscountValue;
    } else {
      _walletDiscountValue = 0.0;
    }
    return total < 0 ? 0 : total;
  }

  /// Handles quantity updates for items in the cart.
  void _updateQuantity(int index, int delta) {
    setState(() {
      _cartItems[index].quantity += delta;
      if (_cartItems[index].quantity <= 0) {
        _cartItems.removeAt(index);
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    });
  }

  /// Processes coupon application logic.
  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    setState(() {
      if (code == 'SAVE20' && _subtotal > 100) {
        _couponDiscount = 20.0;
        _isCouponApplied = true;
        _appliedCouponCode = code;
      } else if (code == 'FRESH50' && _subtotal > 300) {
        _couponDiscount = 50.0;
        _isCouponApplied = true;
        _appliedCouponCode = code;
      } else if (code == 'WELCOME') {
        _couponDiscount = 100.0;
        _isCouponApplied = true;
        _appliedCouponCode = code;
      } else {
        _isCouponApplied = false;
        _couponDiscount = 0.0;
        _showErrorSnackBar(code.isEmpty ? 'Please enter a coupon code' : 'Coupon not applicable for this order');
      }
    });
    if (_isCouponApplied) {
      FocusScope.of(context).unfocus();
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MAIN BUILD METHOD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildModernAppBar(),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 20),
                    _buildStudentProfileSection(),
                    const SizedBox(height: 20),
                    _buildAISmartCartAssistant(),
                    const SizedBox(height: 30),
                    _buildSmartCartAnalysis(),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Delivery Selection', 'Choose how you want to receive food'),
                    _buildDeliveryTypeOptions(),
                    const SizedBox(height: 20),
                    _buildPriorityDeliveryToggle(),
                    const SizedBox(height: 30),
                    if (_selectedDeliveryType != 'Self Pickup') ...[
                      _buildSectionHeader('Campus Location', 'Precise delivery mapping'),
                      _buildLocationMappingCard(),
                      const SizedBox(height: 30),
                      _buildCampusCrowdStatus(),
                      const SizedBox(height: 30),
                      _buildSectionHeader('Delivery Instructions', 'Help us find you faster'),
                      _buildInstructionChips(),
                      const SizedBox(height: 30),
                    ],
                    _buildSmartDeliveryPrediction(),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Items in Cart', '${_cartItems.length} items added'),
                    _buildCartItemList(),
                    const SizedBox(height: 30),
                    _buildIntelligentComboGenerator(),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Order Again', 'From your previous favorites'),
                    _buildRecentOrderRepeat(),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Custom Notes', 'Any special requests?'),
                    _buildPreferenceNotes(),
                    const SizedBox(height: 30),
                    _buildCouponEngine(),
                    const SizedBox(height: 30),
                    _buildAIRecSection(),
                    const SizedBox(height: 30),
                    _buildCampusWalletIntegration(),
                    const SizedBox(height: 30),
                    _buildDeliveryEtaCard(),
                    const SizedBox(height: 30),
                    _buildComprehensiveBill(),
                    const SizedBox(height: 20),
                    _buildCartSecurityCard(),
                    const SizedBox(height: 30),
                    _buildDeliveryPartnerStatus(),
                    const SizedBox(height: 30),
                    _buildOrderRefCard(),
                    const SizedBox(height: 30),
                    _buildOtpVerification(),
                    const SizedBox(height: 30),
                    _buildPaymentModeSelector(),
                    const SizedBox(height: 30),
                    _buildLiveTrackingPreview(),
                    const SizedBox(height: 30),
                    _buildVendorReviews(),
                    const SizedBox(height: 140), // Spacer for sticky button
                  ]),
                ),
              ),
            ],
          ),
          _buildBottomActionPanel(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // COMPONENT BUILDERS (SUB-WIDGETS)
  // ---------------------------------------------------------------------------

  /// 1. APP BAR
  /// Custom SliverAppBar with badges and premium profile preview.
  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 140.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: _primaryGreen,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 20),
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Order Cart',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              'KS Smart Campus Ordering',
              style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_primaryGreen, const Color(0xFF1B5E20)],
                ),
              ),
            ),
            // Abstract decorative circles for premium feel
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(20),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        _buildAppBarBadge(Icons.shopping_bag_outlined, _cartItems.length.toString()),
        _buildAppBarBadge(Icons.notifications_none_rounded, '3'),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Hero(
            tag: 'profile_avatar',
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withAlpha(40),
              child: const Icon(Icons.person_3_outlined, color: Colors.white, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBarBadge(IconData icon, String count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(icon: Icon(icon, color: Colors.white), onPressed: () {}),
          if (count != '0')
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  count,
                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 2. STUDENT INFORMATION CARD
  /// Displays the logged-in student's details in a clean card.
  Widget _buildStudentProfileSection() {
    return Container(
      decoration: _glassDecoration(),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _primaryGreen.withAlpha(25),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(Icons.school_rounded, color: _primaryGreen, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chandra Prakash',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reg: 23ECE001 | 2nd Year ECE',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone_android_rounded, size: 14, color: _primaryGreen.withAlpha(150)),
                        const SizedBox(width: 4),
                        Text('+91 98765 43210', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.verified_user, color: Colors.blue.withAlpha(200), size: 20),
                onPressed: () {},
                tooltip: 'Verified Student ID',
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 3. DELIVERY TYPE SELECTION
  /// Interactive cards for selecting delivery mode.
  Widget _buildDeliveryTypeOptions() {
    return Column(
      children: [
        _buildDeliveryModeItem(
          'Self Pickup',
          'Free • Collect from counter',
          Icons.storefront_rounded,
          'Self Pickup',
        ),
        const SizedBox(height: 12),
        _buildDeliveryModeItem(
          'Classroom Delivery',
          '₹30 • Delivered to your desk',
          Icons.meeting_room_rounded,
          'Classroom Delivery',
        ),
        const SizedBox(height: 12),
        _buildDeliveryModeItem(
          'Hostel Delivery',
          '₹40 • Delivered to hostel gate',
          Icons.apartment_rounded,
          'Hostel Delivery',
        ),
      ],
    );
  }

  Widget _buildDeliveryModeItem(String title, String desc, IconData icon, String value) {
    bool isSelected = _selectedDeliveryType == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedDeliveryType = value);
        HapticFeedback.selectionClick();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? _primaryGreen.withAlpha(15) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _primaryGreen : Colors.grey.withAlpha(50),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [BoxShadow(color: _primaryGreen.withAlpha(20), blurRadius: 10, offset: const Offset(0, 4))] : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? _primaryGreen : Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: isSelected ? Colors.white : Colors.grey[600], size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isSelected ? _primaryGreen : Colors.black87,
                    ),
                  ),
                  Text(desc, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? _primaryGreen : Colors.grey[300],
            ),
          ],
        ),
      ),
    );
  }

  /// 4. CAMPUS DELIVERY LOCATION
  /// Comprehensive dropdowns and inputs for specific campus mapping.
  Widget _buildLocationMappingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _glassDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildLocationDropdown(
                  'BLOCK',
                  _selectedBlock,
                  [
                    'A Block', 'B Block', 'C Block', 'D Block', 'E Block', 
                    'F Block', 'G Block', 'Idea Lab', 'Library', 'Parking', 
                    'Auditorium', 'Placement Cell', 'Boys Hostel', 'Girls Hostel'
                  ],
                  (val) => setState(() => _selectedBlock = val!),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildLocationDropdown(
                  'FLOOR',
                  _selectedFloor,
                  ['Ground Floor', '1st Floor', '2nd Floor', '3rd Floor', '4th Floor'],
                  (val) => setState(() => _selectedFloor = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildLocationTextField(
            'ROOM / LAB',
            _roomController,
            'e.g. C302 or ECE Microprocessor Lab',
            Icons.door_front_door_outlined,
          ),
          const SizedBox(height: 20),
          _buildLocationTextField(
            'LANDMARK',
            _landmarkController,
            'e.g. Opposite to HOD Cabin',
            Icons.explore_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.w600),
              icon: Icon(Icons.expand_more_rounded, color: _primaryGreen, size: 20),
              items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationTextField(String label, TextEditingController controller, String hint, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1, color: Colors.grey)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.normal),
            prefixIcon: Icon(icon, color: _primaryGreen, size: 20),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey[200]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: _primaryGreen, width: 2)),
          ),
        ),
      ],
    );
  }

  /// 5. DELIVERY INSTRUCTIONS
  /// Selectable chips for delivery nuances.
  Widget _buildInstructionChips() {
    final list = ['Near Lift', 'Near Stairs', 'Call Before Delivery', 'Leave At Security', 'Wait Outside Class', 'Ring Bell'];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: list.map((text) {
        final isSelected = _selectedInstructions.contains(text);
        return InkWell(
          onTap: () => setState(() => isSelected ? _selectedInstructions.remove(text) : _selectedInstructions.add(text)),
          borderRadius: BorderRadius.circular(30),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? _primaryGreen : Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: isSelected ? _primaryGreen : Colors.grey[300]!),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 6. CART ITEMS SECTION
  /// Detailed list of products in the cart.
  Widget _buildCartItemList() {
    if (_cartItems.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 60, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text('Your cart is empty', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _cartItems.length,
      itemBuilder: (context, index) {
        final item = _cartItems[index];
        return _buildFoodCard(item, index);
      },
    );
  }

  Widget _buildFoodCard(CartItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: _glassDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openFoodDetailsSheet(item.food),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Food Image Placeholder
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(Icons.restaurant_menu_rounded, color: Colors.grey[300], size: 40),
                          ),
                          Positioned(
                            top: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: Icon(
                                item.food.isVeg ? Icons.radio_button_checked : Icons.radio_button_checked,
                                color: item.food.isVeg ? Colors.green : Colors.red,
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      // Food Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.food.name,
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: -0.2),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _favoriteItems.add(item.food);
                                          _cartItems.removeAt(index);
                                        });
                                        _showSuccessSnackBar('Moved to favorites');
                                      },
                                      child: Icon(Icons.bookmark_border_rounded, color: _primaryGreen, size: 22),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => setState(() => item.food.isFavorite = !item.food.isFavorite),
                                      child: Icon(
                                        item.food.isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                                        color: item.food.isFavorite ? Colors.redAccent : Colors.grey[400],
                                        size: 22,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Text(item.food.shopName, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.star_rounded, color: Colors.amber[700], size: 16),
                                Text(' ${item.food.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                const SizedBox(width: 12),
                                _buildAvailabilityTag(item.food.status),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '₹${item.food.price}',
                                  style: TextStyle(color: _primaryGreen, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                // Quantity Controller
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: _primaryGreen.withAlpha(8),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      _quantityBtn(Icons.remove_rounded, () => _updateQuantity(index, -1)),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(
                                          '${item.quantity}',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                      ),
                                      _quantityBtn(Icons.add_rounded, () => _updateQuantity(index, 1)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _foodStatusIndicator('Freshness', '98%', Icons.auto_awesome),
                      _foodStatusIndicator('Prep Time', '10m', Icons.timer_outlined),
                      _foodStatusIndicator('Kitchen', 'Preparing', Icons.restaurant),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _foodStatusIndicator(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: _primaryGreen.withAlpha(150)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
            Text(value, style: TextStyle(fontSize: 10, color: _primaryGreen, fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildAISmartCartAssistant() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [_primaryGreen, const Color(0xFF1B5E20)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _primaryGreen.withAlpha(50), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ScaleTransition(
                scale: _pulseController.drive(Tween(begin: 1.0, end: 1.2)),
                child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              const Text('AI Smart Cart Assistant', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                child: const Text('SMART SUGGESTION', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('You may like this combo!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('Fries match perfectly with your Burger. Add now and save ₹20!', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: _accentGold, foregroundColor: _primaryGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('ADD', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartCartAnalysis() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Smart Cart Analysis', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green.withAlpha(20), shape: BoxShape.circle),
                child: const Text('95%', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _analysisRow('Value for Money', 0.9),
          _analysisRow('Food Combination', 0.85),
          _analysisRow('Nutrition Balance', 0.7),
          _analysisRow('Delivery Efficiency', 0.95),
        ],
      ),
    );
  }

  Widget _analysisRow(String label, double val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
              Text('${(val * 100).toInt()}%', style: TextStyle(color: _primaryGreen, fontSize: 12, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(value: val, backgroundColor: Colors.grey[100], color: _primaryGreen, minHeight: 6),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityDeliveryToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.orange.withAlpha(10), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.orange.withAlpha(20))),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle), child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 20)),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Priority Delivery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text('Faster prep & priority queue (Extra ₹10)', style: TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: _isPriorityDelivery,
            onChanged: (v) => setState(() => _isPriorityDelivery = v),
            activeColor: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildCampusCrowdStatus() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _glassDecoration(),
      child: Row(
        children: [
          const Icon(Icons.groups_rounded, color: Colors.orange),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Campus Food Rush', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                Text('Lunch Rush: Medium 🟡', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Best delivery at', style: TextStyle(fontSize: 10, color: Colors.grey)),
              Text('12:45 PM', style: TextStyle(color: _primaryGreen, fontWeight: FontWeight.w900, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmartDeliveryPrediction() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: Colors.cyanAccent[400], size: 20),
              const SizedBox(width: 10),
              Text('AI DELIVERY PREDICTION', style: TextStyle(color: Colors.cyanAccent[400], fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estimated Arrival', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('18 minutes', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                ],
              ),
              const Icon(Icons.route_rounded, color: Colors.white24, size: 40),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white10),
          const SizedBox(height: 10),
          Text('Calculation based on current orders, kitchen load, and campus distance.', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildIntelligentComboGenerator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Complete Your Meal 🔥', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton(onPressed: () {}, child: Text('View Details', style: TextStyle(color: _primaryGreen))),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: _glassDecoration().copyWith(color: const Color(0xFFF1F8F4), border: Border.all(color: _primaryGreen.withAlpha(30))),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _comboItem(Icons.lunch_dining_rounded, 'Burger'),
                  const Icon(Icons.add, color: Colors.grey, size: 16),
                  _comboItem(Icons.bakery_dining_rounded, 'Fries'),
                  const Icon(Icons.add, color: Colors.grey, size: 16),
                  _comboItem(Icons.local_bar_rounded, 'Coffee'),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Combo Discount', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                      Text('Save ₹40', style: TextStyle(color: _primaryGreen, fontSize: 18, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: _primaryGreen, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                    child: const Text('CREATE COMBO', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _comboItem(IconData icon, String label) {
    return Column(
      children: [
        Container(padding: const EdgeInsets.all(12), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(icon, color: _primaryGreen, size: 24)),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildRecentOrderRepeat() {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _recentOrderItems.length,
        itemBuilder: (context, index) {
          final item = _recentOrderItems[index];
          return Container(
            width: 250,
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.all(16),
            decoration: _glassDecoration(),
            child: Row(
              children: [
                Container(width: 60, height: 60, decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.history_rounded, color: Colors.grey)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('Last ordered 2 days ago', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => setState(() => _cartItems.add(CartItem(food: item, quantity: 1))),
                        child: Text('Order Again', style: TextStyle(color: _primaryGreen, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCartSecurityCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[200]!)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_rounded, color: _primaryGreen, size: 16),
              const SizedBox(width: 8),
              const Text('Secure KSCOS Checkout', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _securityTag('Encrypted'),
              _securityTag('Verified Delivery'),
              _securityTag('Authentication'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _securityTag(String label) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded, color: Colors.green, size: 10),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildAvailabilityTag(String status) {
    Color color = Colors.green;
    if (status.contains('left')) color = Colors.orange;
    if (status.contains('Stock')) color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(6)),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _quantityBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4)],
        ),
        child: Icon(icon, size: 18, color: _primaryGreen),
      ),
    );
  }

  /// 7. FOOD DETAILS POPUP
  /// Bottom sheet showing rich content for food items.
  void _openFoodDetailsSheet(FoodItem food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FoodDetailSheet(food: food, primaryColor: _primaryGreen),
    );
  }

  /// 8. COUPON SYSTEM
  /// Modern input for discount codes.
  Widget _buildCouponEngine() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _glassDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_offer_rounded, color: Colors.orange[700]),
              const SizedBox(width: 8),
              const Text('Apply Coupon Code', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  decoration: InputDecoration(
                    hintText: 'Enter code (e.g. WELCOME)',
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _applyCoupon,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('APPLY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          if (_isCouponApplied) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.task_alt_rounded, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$_appliedCouponCode applied! Saved ₹${_couponDiscount.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel_rounded, color: Colors.green, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => setState(() { _isCouponApplied = false; _couponDiscount = 0; }),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 9. AI RECOMMENDATION SECTION
  /// Horizontal list of suggested items.
  Widget _buildAIRecSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('AI Recommended For You', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            const SizedBox(width: 8),
            ScaleTransition(
              scale: _pulseController.drive(Tween(begin: 1.0, end: 1.2)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.purple.withAlpha(20), borderRadius: BorderRadius.circular(4)),
                child: const Text('🤖 SMART', style: TextStyle(color: Colors.purple, fontSize: 8, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('Students who ordered this also liked:', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        const SizedBox(height: 20),
        SizedBox(
          height: 190,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _aiRecommendations.length,
            itemBuilder: (context, index) {
              final food = _aiRecommendations[index];
              return Container(
                width: 150,
                margin: const EdgeInsets.only(right: 16),
                decoration: _glassDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Icon(Icons.fastfood_rounded, color: Colors.grey[300], size: 40),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('₹${food.price}', style: TextStyle(fontWeight: FontWeight.bold, color: _primaryGreen)),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _cartItems.add(CartItem(food: food, quantity: 1));
                                    HapticFeedback.heavyImpact();
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: _primaryGreen, borderRadius: BorderRadius.circular(8)),
                                  child: const Icon(Icons.add, color: Colors.white, size: 16),
                                ),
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
        ),
      ],
    );
  }

  /// 10. PRICE BREAKDOWN
  /// Comprehensive bill summary.
  Widget _buildComprehensiveBill() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration().copyWith(
        border: Border.all(color: _primaryGreen.withAlpha(30)),
      ),
      child: Column(
        children: [
          _billRow('Item Total', _subtotal),
          _billRow('GST (5%)', _gst),
          _billRow('Delivery Partner Fee', _deliveryCharge),
          _billRow('Platform Services', _platformFee),
          if (_isCouponApplied) _billRow('Coupon Applied', -_couponDiscount, isDiscount: true),
          if (_isWalletUsed) _billRow('Wallet Redeemed', -_walletDiscountValue, isDiscount: true),
          const SizedBox(height: 16),
          const Divider(thickness: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Grand Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
              Text(
                '₹${_grandTotal.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _primaryGreen),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(color: Colors.green.withAlpha(15), borderRadius: BorderRadius.circular(10)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.savings_rounded, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Total savings on this order: ₹${(_couponDiscount + _walletDiscountValue).toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _billRow(String label, double value, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDiscount ? Colors.green : Colors.grey[700], fontWeight: isDiscount ? FontWeight.bold : FontWeight.normal)),
          Text(
            '${value < 0 ? '-' : ''}₹${value.abs().toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isDiscount ? FontWeight.bold : FontWeight.w600,
              color: isDiscount ? Colors.green : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  /// 11. ESTIMATED DELIVERY TIME
  /// Visual timer and breakdown for delivery logistics.
  Widget _buildDeliveryEtaCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryGreen, const Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: _primaryGreen.withAlpha(60), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: AnimatedBuilder(
                  animation: _timerController,
                  builder: (context, child) {
                    return CircularProgressIndicator(
                      value: 1 - _timerController.value,
                      strokeWidth: 5,
                      backgroundColor: Colors.white24,
                      color: _accentGold,
                    );
                  },
                ),
              ),
              const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('20', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                  Text('MINS', style: TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimated Time Arrival',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _etaSubInfo(Icons.restaurant_rounded, 'Prep: 12m'),
                    const SizedBox(width: 12),
                    _etaSubInfo(Icons.delivery_dining_rounded, 'Trip: 8m'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _etaSubInfo(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withAlpha(30), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// 12. DELIVERY PARTNER SECTION
  /// Status of the assigned partner.
  Widget _buildDeliveryPartnerStatus() {
    bool isAssigned = true;
    if (!isAssigned) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.orange[100]!)),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.orange),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'All delivery partners are currently busy. Expected delay of 10 mins.',
                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _glassDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                      child: const Icon(Icons.check, color: Colors.white, size: 10),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rajesh Kumar', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    Text('KIOT Delivery Expert | ID: 204', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                        const Text(' 4.9 (1.2k+ deliveries)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _actionIcon(Icons.call_rounded, Colors.blue),
                  const SizedBox(width: 10),
                  _actionIcon(Icons.chat_bubble_rounded, Colors.green),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withAlpha(20), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 20),
    );
  }

  /// 13. ORDER REFERENCE SYSTEM
  /// The code to be shown at pickup.
  Widget _buildOrderRefCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8F4),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _primaryGreen.withAlpha(40), width: 1.5),
      ),
      child: Column(
        children: [
          Text('ORDER IDENTIFIER', style: TextStyle(color: Colors.grey[600], fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 12),
          Text(
            'KSCOS 284 91',
            style: TextStyle(color: _primaryGreen, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 4),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.qr_code_2_rounded, color: _primaryGreen.withAlpha(150), size: 20),
              const SizedBox(width: 8),
              Text('Show this unique code at delivery', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  /// 14. OTP DELIVERY VERIFICATION
  /// Secure handoff confirmation.
  Widget _buildOtpVerification() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration(),
      child: Column(
        children: [
          const Text('Delivery Handoff OTP', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 8),
          Text('Partner will ask for this code', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) => _otpDigitBox()),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Resend Code (59s)', style: TextStyle(fontWeight: FontWeight.bold)),
            style: TextButton.styleFrom(foregroundColor: _primaryGreen),
          ),
        ],
      ),
    );
  }

  Widget _otpDigitBox() {
    return Container(
      width: 50,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: const Center(
        child: Text('•', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.grey)),
      ),
    );
  }

  /// 15. PAYMENT PREVIEW
  /// Horizontal selection of payment methods.
  Widget _buildPaymentModeSelector() {
    final modes = [
      {'name': 'Campus Wallet', 'icon': Icons.account_balance_wallet_rounded},
      {'name': 'UPI Apps', 'icon': Icons.qr_code_rounded},
      {'name': 'Debit/Credit', 'icon': Icons.credit_card_rounded},
      {'name': 'Cash', 'icon': Icons.payments_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Payment Mode', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: modes.map((m) => _paymentCard(m['name'] as String, m['icon'] as IconData)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _paymentCard(String name, IconData icon) {
    bool isSelected = name == 'Campus Wallet'; // Mock selection
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? _primaryGreen : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isSelected ? _primaryGreen : Colors.grey[200]!),
        boxShadow: isSelected ? [BoxShadow(color: _primaryGreen.withAlpha(30), blurRadius: 10, offset: const Offset(0, 4))] : [],
      ),
      child: Column(
        children: [
          Icon(icon, color: isSelected ? Colors.white : Colors.grey[600], size: 28),
          const SizedBox(height: 12),
          Text(
            name,
            style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 12, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 16. CAMPUS WALLET
  /// Quick access to balance and redeem logic.
  Widget _buildCampusWalletIntegration() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF0D4D28), const Color(0xFF2E7D32), const Color(0xFF388E3C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CAMPUS WALLET BALANCE', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                        const SizedBox(height: 4),
                        Text('₹${_walletBalance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                      ],
                    ),
                    Transform.scale(
                      scale: 1.2,
                      child: Switch(
                        value: _isWalletUsed,
                        onChanged: (val) => setState(() => _isWalletUsed = val),
                        activeThumbColor: Colors.orange,
                        activeTrackColor: Colors.orange.withAlpha(100),
                        inactiveThumbColor: Colors.white70,
                        inactiveTrackColor: Colors.white24,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      const Icon(Icons.stars_rounded, color: Colors.orange, size: 20),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'You have 120 KS-Coins! Use them to get extra discounts on your next meal.',
                          style: TextStyle(color: Colors.white, fontSize: 11, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(color: Colors.black.withAlpha(30), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Auto-recharge enabled', style: TextStyle(color: Colors.white60, fontSize: 10)),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                  child: const Text('Add Money', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 17. ORDER NOTES
  /// Chips for dietary preferences and cutlery.
  Widget _buildPreferenceNotes() {
    final options = ['No Onion', 'Extra Spicy', 'Less Sugar', 'No Ice', 'No Plastic Spoon', 'Extra Sauce', 'Well Cooked'];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((note) {
        final isSelected = _selectedNotes.contains(note);
        return InkWell(
          onTap: () => setState(() => isSelected ? _selectedNotes.remove(note) : _selectedNotes.add(note)),
          borderRadius: BorderRadius.circular(15),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? _primaryGreen.withAlpha(25) : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: isSelected ? _primaryGreen : Colors.grey[200]!),
            ),
            child: Text(
              note,
              style: TextStyle(color: isSelected ? _primaryGreen : Colors.black54, fontSize: 12, fontWeight: isSelected ? FontWeight.w900 : FontWeight.normal),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 18. ORDER TRACKING PREVIEW
  /// Vertical timeline for order lifecycle.
  Widget _buildLiveTrackingPreview() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Live Tracking Preview', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 24),
          _timelineNode('Order Received', '12:30 PM', true, false),
          _timelineNode('Chef Started Preparing', '12:35 PM', true, false),
          _timelineNode('Quality Check & Packing', '12:42 PM', true, true),
          _timelineNode('Partner Assigned', '--', false, false),
          _timelineNode('Delivered at C302', '--', false, false, isLast: true),
        ],
      ),
    );
  }

  Widget _timelineNode(String status, String time, bool isPast, bool isCurrent, {bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isPast ? _primaryGreen : Colors.grey[300],
                  shape: BoxShape.circle,
                  border: isCurrent ? Border.all(color: _primaryGreen.withAlpha(80), width: 4) : null,
                ),
              ),
              if (!isLast)
                Expanded(child: Container(width: 2, color: isPast ? _primaryGreen : Colors.grey[200])),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.w900 : FontWeight.bold,
                    color: isPast ? Colors.black87 : Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
                Text(time, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 19. REVIEWS SECTION
  /// Shop ratings and feedback summary.
  Widget _buildVendorReviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shop Ratings & Reviews', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            TextButton(onPressed: () {}, child: Text('See All', style: TextStyle(color: _primaryGreen, fontWeight: FontWeight.bold))),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: _glassDecoration(),
          child: Row(
            children: [
              Column(
                children: [
                  const Text('4.8', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
                  Row(children: List.generate(5, (i) => Icon(Icons.star_rounded, size: 16, color: i < 4 ? Colors.amber : Colors.grey[300]))),
                  const SizedBox(height: 4),
                  const Text('842 Reviews', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(width: 30),
              Expanded(
                child: Column(
                  children: [
                    _ratingRow(5, 0.9),
                    _ratingRow(4, 0.7),
                    _ratingRow(3, 0.2),
                    _ratingRow(2, 0.05),
                    _ratingRow(1, 0.02),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ratingRow(int star, double pct) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text('$star', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: Colors.grey[100],
                color: _primaryGreen,
                minHeight: 5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 20. CHECKOUT BUTTON
  /// Sticky bottom panel with total and action button.
  Widget _buildBottomActionPanel() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 34),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 30, offset: const Offset(0, -10)),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TOTAL PAYABLE', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text('₹${_grandTotal.toStringAsFixed(2)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _primaryGreen)),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: AnimatedBuilder(
                animation: _checkoutButtonController,
                builder: (context, child) {
                  return Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_primaryGreen, const Color(0xFF2E7D32)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryGreen.withAlpha(60),
                          blurRadius: 15 + (_checkoutButtonController.value * 10),
                          offset: const Offset(0, 5),
                          spreadRadius: _checkoutButtonController.value * 3,
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.heavyImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CheckoutScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.verified_user_rounded, color: Colors.white, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            'SECURE CHECKOUT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              shadows: [Shadow(color: Colors.black.withAlpha(50), blurRadius: 10)],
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
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER WIDGETS
  // ---------------------------------------------------------------------------

  Widget _buildSectionHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
        ],
      ),
    );
  }

  BoxDecoration _glassDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 20, offset: const Offset(0, 10)),
      ],
      border: Border.all(color: Colors.white.withAlpha(20), width: 1),
    );
  }
}

// -----------------------------------------------------------------------------
// SUB-COMPONENTS
// -----------------------------------------------------------------------------

/// Detailed sheet for food item breakdown.
class _FoodDetailSheet extends StatelessWidget {
  final FoodItem food;
  final Color primaryColor;

  const _FoodDetailSheet({required this.food, required this.primaryColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 50, height: 6, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(3))),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(28),
              children: [
                // Hero Image Area
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.fastfood_rounded, size: 100, color: Colors.grey[200]),
                      Positioned(
                        bottom: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: Icon(Icons.favorite_rounded, color: food.isFavorite ? Colors.red : Colors.grey[300]),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(food.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1)),
                          Text(food.shopName, style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                        ],
                      ),
                    ),
                    Text('₹${food.price}', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: primaryColor)),
                  ],
                ),
                const SizedBox(height: 32),
                const Text('Nutritional Index', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _nutriItem('Calories', '${food.calories}', 'kcal'),
                    _nutriItem('Protein', '${food.protein}', 'g'),
                    _nutriItem('Carbs', '${food.carbs}', 'g'),
                    _nutriItem('Fat', '${food.fat}', 'g'),
                  ],
                ),
                const SizedBox(height: 32),
                const Text('Key Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                Text(
                  food.ingredients,
                  style: TextStyle(color: Colors.grey[700], fontSize: 15, height: 1.6),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Top Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    TextButton(onPressed: () {}, child: const Text('Add Review')),
                  ],
                ),
                const SizedBox(height: 16),
                ...food.reviews.map((r) => _reviewTile(r)).toList(),
                const SizedBox(height: 40),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 40),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                minimumSize: const Size(double.infinity, 65),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('CONTINUE SHOPPING', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nutriItem(String label, String value, String unit) {
    return Container(
      width: 75,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: const Color(0xFFF1F8F4), borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          Text(unit, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _reviewTile(Review r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 15, backgroundColor: Colors.grey[200], child: const Icon(Icons.person, size: 18, color: Colors.grey)),
                  const SizedBox(width: 12),
                  Text(r.user, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              Row(children: List.generate(5, (i) => Icon(Icons.star_rounded, size: 14, color: i < r.rating ? Colors.amber : Colors.grey[300]))),
            ],
          ),
          const SizedBox(height: 12),
          Text(r.comment, style: TextStyle(color: Colors.grey[600], fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DATA MODELS
// -----------------------------------------------------------------------------

class FoodItem {
  final String id;
  final String name;
  final String shopName;
  final double price;
  final double rating;
  final String imageUrl;
  final String status;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String ingredients;
  final bool isVeg;
  final List<Review> reviews;
  bool isFavorite;

  FoodItem({
    required this.id,
    required this.name,
    required this.shopName,
    required this.price,
    required this.rating,
    required this.imageUrl,
    required this.status,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.ingredients,
    this.isVeg = true,
    required this.reviews,
    this.isFavorite = false,
  });
}

class CartItem {
  final FoodItem food;
  int quantity;

  CartItem({required this.food, required this.quantity});
}

class Review {
  final String user;
  final String comment;
  final int rating;

  Review({required this.user, required this.comment, required this.rating});
}

// -----------------------------------------------------------------------------
// MOCK DATA FACTORIES
// -----------------------------------------------------------------------------

List<CartItem> _getMockCartData() {
  return [
    CartItem(
      food: FoodItem(
        id: '1',
        name: 'Paneer Butter Masala',
        shopName: 'Central Campus Canteen',
        price: 180,
        rating: 4.8,
        imageUrl: '',
        status: 'Available',
        calories: 450,
        protein: 15,
        carbs: 12,
        fat: 38,
        ingredients: 'Fresh Paneer Cubes, Rich Tomato Gravy, Cashew Paste, Kasoori Methi, Fresh Cream, Butter',
        isVeg: true,
        reviews: [
          Review(user: 'Aravind S', comment: 'Authentic taste! The gravy is so creamy and rich.', rating: 5),
          Review(user: 'Meera K', comment: 'Perfect spice balance. Delivered hot.', rating: 4),
          Review(user: 'Rahul V', comment: 'Quantity is good for two people.', rating: 5),
        ],
      ),
      quantity: 1,
    ),
    CartItem(
      food: FoodItem(
        id: '2',
        name: 'Veg Fried Rice Combo',
        shopName: 'Block-C Food Court',
        price: 120,
        rating: 4.5,
        imageUrl: '',
        status: 'Only 2 left',
        calories: 520,
        protein: 10,
        carbs: 65,
        fat: 15,
        ingredients: 'Basmati Rice, Fine Chopped Carrots, French Beans, Spring Onions, Dark Soy Sauce, White Pepper',
        isVeg: true,
        reviews: [
          Review(user: 'Sneha P', comment: 'Little too much oil, but taste is great.', rating: 3),
          Review(user: 'Vijay D', comment: 'Best fried rice in campus!', rating: 5),
        ],
      ),
      quantity: 2,
    ),
  ];
}

List<FoodItem> _getMockRecentOrderData() {
  return [
    FoodItem(
      id: 'r1', name: 'Cold Coffee', shopName: 'Cafe Corner', price: 60, rating: 4.8, imageUrl: '', status: 'Available', 
      calories: 220, protein: 4, carbs: 30, fat: 12, ingredients: 'Milk, Roasted Beans, Ice Cream', reviews: [], isVeg: true
    ),
    FoodItem(
      id: 'r2', name: 'Masala Samosa', shopName: 'Main Canteen', price: 15, rating: 4.5, imageUrl: '', status: 'Hot', 
      calories: 180, protein: 2, carbs: 25, fat: 10, ingredients: 'Potato, Spices, Flour', reviews: [], isVeg: true
    ),
  ];
}

List<FoodItem> _getMockAIRecommendations() {
  return [
    FoodItem(
      id: 'ai1', name: 'Chilled Coke Can', shopName: 'Campus Chill', price: 40, rating: 4.9, imageUrl: '', status: 'Available', 
      calories: 140, protein: 0, carbs: 39, fat: 0, ingredients: 'Carbonated Water, Sugar, Caramel Color, Phosphoric Acid', 
      reviews: [], isVeg: true
    ),
    FoodItem(
      id: 'ai2', name: 'Peri Peri Fries', shopName: 'Crispy Cafe', price: 85, rating: 4.7, imageUrl: '', status: 'Hot Selling', 
      calories: 310, protein: 4, carbs: 45, fat: 12, ingredients: 'Golden Fried Potatoes, Spicy Peri Peri Seasoning, Salt', 
      reviews: [], isVeg: true
    ),
    FoodItem(
      id: 'ai3', name: 'Vanilla Sundae', shopName: 'Creamy Hub', price: 65, rating: 4.8, imageUrl: '', status: 'Available', 
      calories: 210, protein: 5, carbs: 28, fat: 9, ingredients: 'Milk Cream, Natural Vanilla, Chocolate Syrup, Nuts', 
      reviews: [], isVeg: true
    ),
    FoodItem(
      id: 'ai4', name: 'Cheese Garlic Bread', shopName: 'Pizza Corner', price: 95, rating: 4.6, imageUrl: '', status: 'Available', 
      calories: 280, protein: 8, carbs: 32, fat: 14, ingredients: 'Fresh Baked Bread, Garlic Butter, Mozzarella Cheese, Herbs', 
      reviews: [], isVeg: true
    ),
    FoodItem(
      id: 'ai5', name: 'Chicken Combo', shopName: 'Non-Veg Block', price: 250, rating: 4.9, imageUrl: '', status: 'Available', 
      calories: 750, protein: 45, carbs: 40, fat: 35, ingredients: 'Grilled Chicken, Spicy Gravy, Parotta (2 nos), Salad', 
      reviews: [], isVeg: false
    ),
  ];
}
