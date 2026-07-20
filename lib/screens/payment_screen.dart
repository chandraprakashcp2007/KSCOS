import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glassmorphism/glassmorphism.dart';

import '../constants/app_constants.dart';
import '../providers/order_provider.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';
import 'order_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with TickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // STATE VARIABLES
  // ---------------------------------------------------------------------------
  String _selectedMethod = 'UPI';
  bool _isProcessing = false;
  double _processingProgress = 0.0;
  String _processingMessage = 'Connecting...';

  // Controllers
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _cardNoController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();

  @override
  void dispose() {
    _upiController.dispose();
    _cardNoController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // PAYMENT LOGIC
  // ---------------------------------------------------------------------------
  void _startPaymentProcess() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _processingProgress = 0.1;
      _processingMessage = 'Securing Connection...';
    });

    // Simulate Payment Steps
    await Future.delayed(800.ms);
    setState(() {
      _processingProgress = 0.4;
      _processingMessage = 'Verifying Credentials...';
    });

    await Future.delayed(1200.ms);
    setState(() {
      _processingProgress = 0.7;
      _processingMessage = 'Authorizing Transaction...';
    });

    await Future.delayed(1000.ms);
    setState(() {
      _processingProgress = 1.0;
      _processingMessage = 'Payment Successful!';
    });

    await Future.delayed(800.ms);

    if (mounted) {
      _handlePaymentSuccess();
    }
  }

  void _handlePaymentSuccess() {
    // Create a mock order to pass to the provider
    final now = DateTime.now();
    final mockOrder = OrderModel.empty().copyWith(
      id: 'KS-${Random().nextInt(1000000)}',
      customerName: 'Chandra Prakash',
      registerNumber: '23ECE001',
      department: 'ECE',
      year: 2,
      paymentMethod: _selectedMethod,
      paymentStatus: 'Paid',
      deliveryType: 'Classroom Delivery',
      pickupCounter: 'Counter 02',
      deliveryBlock: 'C Block',
      deliveryRoom: 'C302',
      floor: 2,
      queueNumber: 42,
      orderPlacedAt: now,
      grandTotal: 317.50,
      orderStatus: OrderModel.preparingStatus,
      campusName: 'KSR Campus',
      items: [
        OrderItemModel.sample().copyWith(
          id: 'item1',
          productName: 'Supreme Veggie Burger',
          unitPrice: 120.0,
          quantity: 2,
          totalPrice: 240.0,
        ),
        OrderItemModel.sample().copyWith(
          id: 'item2',
          productName: 'Crispy French Fries',
          unitPrice: 77.5,
          quantity: 1,
          totalPrice: 77.5,
        ),
      ],
      campusCoins: 50,
      xpEarned: 100,
    );

    // Set the order in provider
    context.read<OrderProvider>().setCurrentOrder(mockOrder);

    // Navigate to success screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
    );
  }

  // ---------------------------------------------------------------------------
  // UI BUILDERS
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: Stack(
        children: [
          _buildAnimatedBackground(isDark),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context, isDark),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        _buildSecurityHeader(isDark),
                        const SizedBox(height: 24),
                        _buildOrderSummary(isDark),
                        const SizedBox(height: 24),
                        _buildPaymentMethodSection(isDark),
                        const SizedBox(height: 24),
                        _buildDynamicPaymentFields(isDark),
                        const SizedBox(height: 24),
                        _buildCouponSection(isDark),
                        const SizedBox(height: 24),
                        _buildPaymentDetails(isDark),
                        const SizedBox(height: 24),
                        _buildSecurityBadges(isDark),
                        const SizedBox(height: 120), // Bottom padding
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildBottomActionPanel(isDark),
          if (_isProcessing) _buildProcessingOverlay(isDark),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. ANIMATED BACKGROUND
  // ---------------------------------------------------------------------------
  Widget _buildAnimatedBackground(bool isDark) {
    return Stack(
      children: [
        // Base gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                  : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)],
            ),
          ),
        ),
        // Floating Glowing Circles
        Positioned(
          top: -100,
          right: -100,
          child: _buildFloatingOrb(250, AppColors.primary.withOpacity(0.08)),
        ),
        Positioned(
          bottom: 200,
          left: -50,
          child: _buildFloatingOrb(300, AppColors.secondary.withOpacity(0.08)),
        ),
        // Subtle Particles
        ...List.generate(10, (i) => _buildParticle(i)),
      ],
    );
  }

  Widget _buildFloatingOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: 0, end: 50, duration: 5.seconds, curve: Curves.easeInOut)
        .blur(begin: const Offset(40, 40), end: const Offset(80, 80));
  }

  Widget _buildParticle(int i) {
    return Positioned(
      top: Random().nextDouble() * 800,
      left: Random().nextDouble() * 400,
      child: Container(
        width: 4,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .move(
            begin: Offset.zero,
            end: Offset(Random().nextDouble() * 60 - 30, Random().nextDouble() * 60 - 30),
            duration: (2 + i % 4).seconds,
          )
          .fadeIn(),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. APP BAR
  // ---------------------------------------------------------------------------
  Widget _buildAppBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildCircleIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.pop(context),
            isDark: isDark,
          ),
          Column(
            children: [
              Text(
                'SECURE PAYMENT',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: isDark ? Colors.white : AppColors.bgDark,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 12, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    '256-bit SSL Encryption',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _buildCircleIconButton(
            icon: Icons.help_outline_rounded,
            onTap: () {},
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildCircleIconButton({required IconData icon, required VoidCallback onTap, required bool isDark}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        shape: BoxShape.circle,
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: IconButton(
        icon: Icon(icon, color: isDark ? Colors.white : AppColors.primary, size: 20),
        onPressed: onTap,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. SECURITY HEADER
  // ---------------------------------------------------------------------------
  Widget _buildSecurityHeader(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Secure Checkout',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.bgDark,
              ),
            ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0),
            const SizedBox(width: 10),
            const Icon(Icons.verified_user_rounded, color: Colors.blue, size: 20)
                .animate(onPlay: (c) => c.repeat())
                .shimmer(duration: 2.seconds),
          ],
        ),
        Text(
          'Complete your payment safely within the campus network.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isDark ? Colors.white60 : Colors.black54,
          ),
        ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideX(begin: -0.1, end: 0),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. ORDER SUMMARY
  // ---------------------------------------------------------------------------
  Widget _buildOrderSummary(bool isDark) {
    return GlassmorphicContainer(
      width: double.infinity,
      height: 140,
      borderRadius: 24,
      blur: 20,
      alignment: Alignment.center,
      border: 1,
      linearGradient: LinearGradient(
        colors: isDark
            ? [Colors.white.withOpacity(0.05), Colors.white.withOpacity(0.02)]
            : [Colors.white.withOpacity(0.8), Colors.white.withOpacity(0.4)],
      ),
      borderGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.1)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Floating Images
            SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                children: [
                  _buildSummaryImage('https://img.freepik.com/free-photo/delicious-burger-with-fresh-ingredients_23-2150857908.jpg', 0),
                  _buildSummaryImage('https://img.freepik.com/free-photo/crispy-french-fries-with-ketchup-mayonnaise_1150-26588.jpg', 1),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order Total',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  Text(
                    '₹317.50',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    '2 Items from Main Canteen',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.info_outline_rounded, color: Colors.grey, size: 20),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 400.ms).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1));
  }

  Widget _buildSummaryImage(String url, int index) {
    return Positioned(
      left: index * 20.0,
      top: index * 10.0,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
          image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
        ),
      ),
    ).animate().slideX(begin: 1, end: 0, duration: 800.ms, delay: (500 + index * 100).ms);
  }

  // ---------------------------------------------------------------------------
  // 5. PAYMENT METHOD SELECTION
  // ---------------------------------------------------------------------------
  Widget _buildPaymentMethodSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Payment Method',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.bgDark,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildMethodCard('UPI', Icons.qr_code_rounded, isDark),
              _buildMethodCard('Card', Icons.credit_card_rounded, isDark),
              _buildMethodCard('Wallet', Icons.account_balance_wallet_rounded, isDark),
              _buildMethodCard('Banking', Icons.account_balance_rounded, isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMethodCard(String id, IconData icon, bool isDark) {
    bool isSelected = _selectedMethod == id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedMethod = id);
        HapticFeedback.lightImpact();
      },
      child: AnimatedContainer(
        duration: 300.ms,
        width: 100,
        height: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : (isDark ? Colors.white.withOpacity(0.05) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.2)),
            width: 1,
          ),
          boxShadow: isSelected ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))] : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.white : (isDark ? Colors.white60 : Colors.black54), size: 28),
            const SizedBox(height: 8),
            Text(
              id,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : (isDark ? Colors.white60 : Colors.black54),
              ),
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 4,
                height: 4,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              ).animate().scale(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. DYNAMIC PAYMENT FIELDS
  // ---------------------------------------------------------------------------
  Widget _buildDynamicPaymentFields(bool isDark) {
    return AnimatedSwitcher(
      duration: 400.ms,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: animation.drive(Tween(begin: const Offset(0, 0.1), end: Offset.zero)),
            child: child,
          ),
        );
      },
      child: _selectedMethod == 'UPI'
          ? _buildUPIFields(isDark)
          : (_selectedMethod == 'Card' ? _buildCardFields(isDark) : _buildComingSoon(isDark)),
    );
  }

  Widget _buildUPIFields(bool isDark) {
    return Column(
      key: const ValueKey('UPI'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Recent UPI IDs', isDark),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildRecentUPI('rahul@okaxis', isDark),
              _buildRecentUPI('chandra@paytm', isDark),
              _buildRecentUPI('kiot@ybl', isDark),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildSectionTitle('Enter UPI ID', isDark),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _upiController,
          hint: 'example@upi',
          icon: Icons.alternate_email_rounded,
          isDark: isDark,
          suffix: TextButton(
            onPressed: () {},
            child: const Text('Verify', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildCardFields(bool isDark) {
    return Column(
      key: const ValueKey('Card'),
      children: [
        // Premium Card Preview
        _buildPremiumCardPreview(isDark),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _cardNoController,
          hint: 'Card Number',
          icon: Icons.credit_card_rounded,
          isDark: isDark,
          keyboard: TextInputType.number,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _expiryController,
                hint: 'MM/YY',
                icon: Icons.calendar_today_rounded,
                isDark: isDark,
                keyboard: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                controller: _cvvController,
                hint: 'CVV',
                icon: Icons.lock_outline_rounded,
                isDark: isDark,
                keyboard: TextInputType.number,
                isPassword: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _cardHolderController,
          hint: 'Card Holder Name',
          icon: Icons.person_outline_rounded,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildPremiumCardPreview(bool isDark) {
    return GlassmorphicContainer(
      width: double.infinity,
      height: 200,
      borderRadius: 24,
      blur: 20,
      alignment: Alignment.center,
      border: 1,
      linearGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
      ),
      borderGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.05)],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(Icons.credit_card_rounded, size: 150, color: Colors.white.withOpacity(0.05)),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.network('https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/Visa_Inc._logo.svg/2560px-Visa_Inc._logo.svg.png', height: 20, color: Colors.white),
                    const Icon(Icons.nfc_rounded, color: Colors.white70, size: 24),
                  ],
                ),
                Text(
                  _cardNoController.text.isEmpty ? '**** **** **** 1234' : _cardNoController.text,
                  style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 22, letterSpacing: 2),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CARD HOLDER', style: TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold)),
                        Text(_cardHolderController.text.isEmpty ? 'CHANDRA PRAKASH' : _cardHolderController.text.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('EXPIRES', style: TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold)),
                        Text(_expiryController.text.isEmpty ? '12/28' : _expiryController.text, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().flip(duration: 800.ms);
  }

  Widget _buildComingSoon(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.construction_rounded, size: 50, color: Colors.amber.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('Coming Soon!', style: GoogleFonts.poppins(color: isDark ? Colors.white54 : Colors.black54, fontSize: 16, fontWeight: FontWeight.bold)),
          Text('This payment method will be available shortly.', textAlign: TextAlign.center, style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. COUPON SECTION
  // ---------------------------------------------------------------------------
  Widget _buildCouponSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.local_offer_rounded, color: Colors.orange, size: 20),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Coupon Applied', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text('SAVE20: ₹20 discount added', style: TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. PAYMENT DETAILS (RECIPIENT)
  // ---------------------------------------------------------------------------
  Widget _buildPaymentDetails(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Transaction Details', isDark),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _buildDetailRow('Recipient', 'KIOT Main Canteen', isDark),
              _buildDetailRow('Student ID', '23ECE001', isDark),
              _buildDetailRow('Transaction Fee', '₹0.00', isDark, isGreen: true),
              _buildDetailRow('Payment Mode', _selectedMethod, isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
          Text(value, style: TextStyle(color: isGreen ? Colors.green : (isDark ? Colors.white : Colors.black), fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 9. SECURITY BADGES
  // ---------------------------------------------------------------------------
  Widget _buildSecurityBadges(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBadge(Icons.security_rounded, 'PCI DSS', isDark),
        const SizedBox(width: 20),
        _buildBadge(Icons.verified_rounded, 'Verified', isDark),
        const SizedBox(width: 20),
        _buildBadge(Icons.api_rounded, 'Encrypted', isDark),
      ],
    );
  }

  Widget _buildBadge(IconData icon, String label, bool isDark) {
    return Column(
      children: [
        Icon(icon, size: 24, color: isDark ? Colors.white24 : Colors.black12),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: isDark ? Colors.white24 : Colors.black26, fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 10. BOTTOM ACTION PANEL
  // ---------------------------------------------------------------------------
  Widget _buildBottomActionPanel(bool isDark) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TOTAL AMOUNT', style: GoogleFonts.poppins(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1)),
                Text('₹317.50', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primary)),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildPayButton(isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayButton(bool isDark) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: AppColors.premiumGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: ElevatedButton(
        onPressed: _startPaymentProcess,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shield_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              'PAY SECURELY',
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
          ],
        ),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 3.seconds);
  }

  // ---------------------------------------------------------------------------
  // 11. PROCESSING OVERLAY
  // ---------------------------------------------------------------------------
  Widget _buildProcessingOverlay(bool isDark) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        color: (isDark ? Colors.black : Colors.white).withOpacity(0.8),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Lock
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: _processingProgress,
                      strokeWidth: 8,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  ),
                  const Icon(Icons.lock_rounded, size: 40, color: AppColors.primary)
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 1.seconds),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                _processingMessage,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.bgDark,
                ),
              ).animate().fadeIn().scale(),
              const SizedBox(height: 8),
              Text(
                'Please do not close the app or go back.',
                style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------
  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white70 : Colors.black87,
      ),
    );
  }

  Widget _buildRecentUPI(String id, bool isDark) {
    return GestureDetector(
      onTap: () => setState(() => _upiController.text = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Text(id, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    TextInputType keyboard = TextInputType.text,
    bool isPassword = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      obscureText: isPassword,
      onChanged: (v) => setState(() {}),
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: isDark ? Colors.white24 : Colors.black26),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
      ),
    );
  }
}
