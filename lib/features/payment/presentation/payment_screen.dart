import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// KSCOS (KIOT Smart Campus Ordering System) - Payment Screen
/// A premium, FinTech-grade payment experience with high-end animations and Material 3 design.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with TickerProviderStateMixin {
  // Animation Controllers
  late final AnimationController _backgroundController;
  late final AnimationController _entranceController;
  late final AnimationController _cardFlipController;
  late final AnimationController _successController;
  late final AnimationController _pulseController;

  // UI Controllers
  late final ScrollController _scrollController;
  late final PageController _offerPageController;
  late final TextEditingController _noteController;
  late final TextEditingController _upiController;

  // State Variables
  int _selectedMethodIndex = 0;
  bool _isCardFlipped = false;
  bool _isDonating = false;
  bool _isUpiExpanded = false;
  String _selectedUpiId = 'student@okaxis';

  // Dummy Data
  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': 'Google Pay', 'icon': Icons.account_balance_wallet_rounded, 'type': 'UPI', 'color': Colors.blue},
    {'name': 'PhonePe', 'icon': Icons.payment_rounded, 'type': 'UPI', 'color': Colors.purple},
    {'name': 'Campus Wallet', 'icon': Icons.school_rounded, 'type': 'Wallet', 'color': Colors.orange},
    {'name': 'Credit Card', 'icon': Icons.credit_card_rounded, 'type': 'Card', 'color': Colors.indigo},
    {'name': 'Net Banking', 'icon': Icons.account_balance_rounded, 'type': 'Bank', 'color': Colors.teal},
  ];

  final List<String> _savedUpiIds = ['student@okaxis', '2021cs045@ybl', 'kscos.pay@upi'];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _offerPageController = PageController(viewportFraction: 0.9);
    _noteController = TextEditingController();
    _upiController = TextEditingController();

    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _cardFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _entranceController.dispose();
    _cardFlipController.dispose();
    _successController.dispose();
    _pulseController.dispose();
    _scrollController.dispose();
    _offerPageController.dispose();
    _noteController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  // Calculated Values
  double get _subtotal => 240.0;
  double get _discount => 40.0;
  double get _tax => 12.0;
  double get _platformFee => 5.0;
  double get _donation => _isDonating ? 1.0 : 0.0;
  double get _total => _subtotal - _discount + _tax + _platformFee + _donation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          _buildBackground(),
          _buildContent(),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(color: Theme.of(context).colorScheme.surface),
            Positioned(
              top: -150 + (math.sin(_backgroundController.value * 2 * math.pi) * 50),
              left: -100 + (math.cos(_backgroundController.value * 2 * math.pi) * 30),
              child: _buildBlurCircle(300, Theme.of(context).colorScheme.primary.withOpacity(0.12)),
            ),
            Positioned(
              bottom: 100 + (math.cos(_backgroundController.value * 2 * math.pi) * 60),
              right: -50 + (math.sin(_backgroundController.value * 2 * math.pi) * 40),
              child: _buildBlurCircle(250, Theme.of(context).colorScheme.secondary.withOpacity(0.1)),
            ),
            Positioned(
              top: 300 + (math.sin(_backgroundController.value * 2 * math.pi) * 80),
              right: 100,
              child: _buildBlurCircle(150, Theme.of(context).colorScheme.tertiary.withOpacity(0.08)),
            ),
            ...List.generate(15, (index) => _buildParticle(index)),
          ],
        );
      },
    );
  }

  Widget _buildBlurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60), child: Container(color: Colors.transparent)),
    );
  }

  Widget _buildParticle(int index) {
    final random = math.Random(index);
    final speed = random.nextDouble() * 0.2 + 0.1;
    final size = random.nextDouble() * 4 + 2;
    final opacity = 0.1 + (random.nextDouble() * 0.2);
    
    return Positioned(
      top: (random.nextDouble() * 1000 + (_backgroundController.value * 500 * speed)) % 1000,
      left: random.nextDouble() * MediaQuery.of(context).size.width,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primary.withOpacity(opacity),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SafeArea(
      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _entranceController,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
                  CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildProgressIndicator(),
                    const SizedBox(height: 24),
                    _buildOrderSummary(),
                    const SizedBox(height: 24),
                    _buildOfferCarousel(),
                    const SizedBox(height: 24),
                    _buildPaymentMethods(),
                    const SizedBox(height: 24),
                    _buildSecuritySection(),
                    const SizedBox(height: 24),
                    _buildDonationSection(),
                    const SizedBox(height: 24),
                    _buildOrderNote(),
                    const SizedBox(height: 24),
                    _buildBillingSection(),
                    const SizedBox(height: 24),
                    _buildReceiptPreview(),
                    const SizedBox(height: 140),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: _buildGlassIconButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
      title: Hero(
        tag: 'payment_title',
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              Text(
                'SECURE PAYMENT',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      letterSpacing: 2,
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_user_rounded, size: 12, color: Colors.green.shade400),
                  const SizedBox(width: 4),
                  Text(
                    '256-BIT SSL ENCRYPTED',
                    style: TextStyle(fontSize: 8, color: Colors.green.shade400, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        _buildGlassIconButton(Icons.help_outline_rounded, () {}),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildGlassIconButton(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
            child: IconButton(
              icon: Icon(icon, size: 20),
              onPressed: onTap,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStep('Cart', true, true),
          _buildProgressLine(true),
          _buildStep('Checkout', true, true),
          _buildProgressLine(true),
          _buildStep('Payment', false, true),
          _buildProgressLine(false),
          _buildStep('Success', false, false),
        ],
      ),
    );
  }

  Widget _buildStep(String label, bool isDone, bool isCurrent) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isCurrent ? Theme.of(context).colorScheme.primary : (isDone ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : Colors.transparent),
            shape: BoxShape.circle,
            border: Border.all(color: isCurrent ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant, width: 2),
          ),
          child: Icon(
            isDone ? Icons.check : Icons.circle,
            size: 16,
            color: isCurrent ? Colors.white : (isDone ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressLine(bool active) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: active 
              ? [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withOpacity(0.5)]
              : [Theme.of(context).colorScheme.outlineVariant, Theme.of(context).colorScheme.outlineVariant],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: _glassDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: ExpansionTile(
          initiallyExpanded: false,
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.receipt_long_rounded, color: Theme.of(context).colorScheme.primary),
          ),
          title: const Text('Order #KS45920', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('Main Canteen • 2 Items', style: TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.keyboard_arrow_down_rounded),
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildSummaryItem('Paneer Butter Masala', '1', '₹180.00'),
                  _buildSummaryItem('Garlic Naan (2 pcs)', '2', '₹60.00'),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pickup: Counter 04', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Text('Estimated: 12:45 PM', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: const Text('PREPARING', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10)),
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

  Widget _buildSummaryItem(String name, String qty, String price) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(child: Text(name, style: const TextStyle(fontSize: 13))),
          Text('x$qty', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(width: 16),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildOfferCarousel() {
    final offers = [
      {'title': 'Student Special', 'desc': 'Get ₹40 OFF on orders above ₹200', 'code': 'STUDENT40', 'color': Colors.blue},
      {'title': 'Campus Wallet', 'desc': '5% Extra Cashback on using Wallet', 'code': 'WALLET5', 'color': Colors.orange},
      {'title': 'Festival Feast', 'desc': 'Free Dessert with Main Course', 'code': 'FESTIVE', 'color': Colors.red},
    ];

    return SizedBox(
      height: 120,
      child: PageView.builder(
        controller: _offerPageController,
        itemCount: offers.length,
        itemBuilder: (context, index) {
          final offer = offers[index];
          return AnimatedBuilder(
            animation: _offerPageController,
            builder: (context, child) {
              double value = 1.0;
              if (_offerPageController.position.haveDimensions) {
                value = _offerPageController.page! - index;
                value = (1 - (value.abs() * 0.2)).clamp(0.0, 1.0);
              }
              return Center(
                child: SizedBox(
                  height: Curves.easeInOut.transform(value) * 120,
                  width: Curves.easeInOut.transform(value) * 400,
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [(offer['color'] as Color).withOpacity(0.8), (offer['color'] as Color)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: (offer['color'] as Color).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars_rounded, color: Colors.white, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(offer['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(offer['desc'] as String, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                    child: Text(offer['code'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text('Select Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        const SizedBox(height: 16),
        ..._paymentMethods.asMap().entries.map((entry) {
          final index = entry.key;
          final method = entry.value;
          final isSelected = _selectedMethodIndex == index;

          return _buildPaymentCard(index, method, isSelected);
        }),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: _selectedMethodIndex == 0 || _selectedMethodIndex == 1 
            ? _buildUPISection() 
            : (_selectedMethodIndex == 3 ? _buildCardSection() : const SizedBox.shrink()),
        ),
      ],
    );
  }

  Widget _buildPaymentCard(int index, Map<String, dynamic> method, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _selectedMethodIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface.withOpacity(0.6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant, width: 2),
          boxShadow: isSelected ? [BoxShadow(color: Theme.of(context).colorScheme.primary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))] : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : (method['color'] as Color).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(method['icon'] as IconData, color: isSelected ? Colors.white : (method['color'] as Color)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method['name'] as String,
                    style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface),
                  ),
                  Text(
                    method['type'] as String,
                    style: TextStyle(fontSize: 12, color: isSelected ? Colors.white70 : Colors.grey),
                  ),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.white)
            else Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Theme.of(context).colorScheme.outlineVariant, width: 2))),
          ],
        ),
      ),
    );
  }

  Widget _buildUPISection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      padding: const EdgeInsets.all(20),
      decoration: _glassDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Saved UPI IDs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 16),
          ..._savedUpiIds.map((id) => _buildUpiItem(id)),
          const Divider(height: 32),
          GestureDetector(
            onTap: () => setState(() => _isUpiExpanded = !_isUpiExpanded),
            child: Row(
              children: [
                const Icon(Icons.add_circle_outline_rounded, color: Colors.blue, size: 20),
                const SizedBox(width: 12),
                const Text('Add New UPI ID', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13)),
                const Spacer(),
                Icon(_isUpiExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: Colors.blue),
              ],
            ),
          ),
          if (_isUpiExpanded) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _upiController,
              decoration: InputDecoration(
                hintText: 'Enter UPI ID (e.g. name@bank)',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                suffixIcon: TextButton(onPressed: () {}, child: const Text('VERIFY')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpiItem(String id) {
    final isSelected = _selectedUpiId == id;
    return InkWell(
      onTap: () => setState(() => _selectedUpiId = id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Radio<String>(
              value: id,
              groupValue: _selectedUpiId,
              onChanged: (val) => setState(() => _selectedUpiId = val!),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            Text(id, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            const Spacer(),
            if (isSelected) const Icon(Icons.verified_rounded, color: Colors.blue, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCardSection() {
    return Column(
      children: [
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () {
            if (_isCardFlipped) {
              _cardFlipController.reverse();
            } else {
              _cardFlipController.forward();
            }
            setState(() => _isCardFlipped = !_isCardFlipped);
          },
          child: AnimatedBuilder(
            animation: _cardFlipController,
            builder: (context, child) {
              final angle = _cardFlipController.value * math.pi;
              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                alignment: Alignment.center,
                child: angle < math.pi / 2 ? _buildCardFront() : _buildCardBack(),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: _cardInputDecoration('MM/YY', Icons.calendar_today_rounded),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  decoration: _cardInputDecoration('CVV', Icons.lock_outline_rounded),
                  obscureText: true,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardFront() {
    return Container(
      width: double.infinity,
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Campus Platinum', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              Image.network('https://img.icons8.com/color/48/visa.png', width: 40),
            ],
          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('4582 1254 9632 0458', style: TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 2, fontWeight: FontWeight.w500)),
              SizedBox(height: 4),
              Text('CARD NUMBER', style: TextStyle(color: Colors.white38, fontSize: 8, letterSpacing: 1)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ADITYA KUMAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('CARD HOLDER', style: TextStyle(color: Colors.white38, fontSize: 8)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('12/28', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const Text('EXPIRES', style: TextStyle(color: Colors.white38, fontSize: 8)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardBack() {
    return Transform(
      transform: Matrix4.identity()..rotateY(math.pi),
      alignment: Alignment.center,
      child: Container(
        width: double.infinity,
        height: 200,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF2C5364), Color(0xFF203A43), Color(0xFF0F2027)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            const SizedBox(height: 30),
            Container(height: 40, color: Colors.black),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(width: 150, height: 35, color: Colors.white.withOpacity(0.8)),
                  const SizedBox(width: 10),
                  const Text('123', style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'This card is property of KIOT Smart Campus. Secure use only.',
                style: TextStyle(color: Colors.white24, fontSize: 8),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _cardInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 18),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
    );
  }

  Widget _buildSecuritySection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration(),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green.withOpacity(0.1 + (_pulseController.value * 0.1)),
                  border: Border.all(color: Colors.green.withOpacity(0.3), width: 2),
                ),
                child: const Icon(Icons.verified_user_rounded, color: Colors.green, size: 40),
              );
            },
          ),
          const SizedBox(height: 16),
          const Text('Your Payment is Protected', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          const Text(
            'We use industry-standard encryption to protect your data. KSCOS never stores your full card or UPI details.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTrustBadge(Icons.lock_rounded, 'Encrypted'),
              _buildTrustBadge(Icons.verified_rounded, 'Verified'),
              _buildTrustBadge(Icons.policy_rounded, 'RBI Compliant'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrustBadge(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildDonationSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.orange.shade50, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.orange.shade100),
      ),
      child: Row(
        children: [
          const Icon(Icons.volunteer_activism_rounded, color: Colors.orange, size: 30),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Support Campus Welfare', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Donate ₹1 to help student initiatives.', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Switch.adaptive(
            value: _isDonating,
            onChanged: (val) => setState(() => _isDonating = val),
            activeColor: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderNote() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: _noteController,
        maxLines: 2,
        decoration: InputDecoration(
          hintText: 'Add a payment note (optional)',
          hintStyle: const TextStyle(fontSize: 13),
          prefixIcon: const Icon(Icons.note_alt_outlined),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
        ),
      ),
    );
  }

  Widget _buildBillingSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: _glassDecoration(),
      child: Column(
        children: [
          _buildBillRow('Subtotal', '₹${_subtotal.toStringAsFixed(2)}', false),
          _buildBillRow('Coupon (STUDENT40)', '-₹${_discount.toStringAsFixed(2)}', true),
          _buildBillRow('Platform Fee', '₹${_platformFee.toStringAsFixed(2)}', false),
          _buildBillRow('GST & Taxes', '₹${_tax.toStringAsFixed(2)}', false),
          if (_isDonating) _buildBillRow('Campus Donation', '₹1.00', false),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _total),
                duration: const Duration(milliseconds: 500),
                builder: (context, value, child) {
                  return Text(
                    '₹${value.toStringAsFixed(2)}',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Theme.of(context).colorScheme.primary),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: const Text('You are saving ₹40.00 on this order!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(String label, String val, bool isDiscount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(val, style: TextStyle(fontWeight: FontWeight.bold, color: isDiscount ? Colors.green : null, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildReceiptPreview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant, style: BorderStyle.none),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          const Text('View Detailed Receipt', style: TextStyle(color: Colors.grey, fontSize: 12, decoration: TextDecoration.underline)),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Payable', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text('₹${_total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary]),
                      boxShadow: [BoxShadow(color: Theme.of(context).colorScheme.primary.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))],
                    ),
                    child: ElevatedButton(
                      onPressed: () => _buildProcessingDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('PAY NOW', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
                          SizedBox(width: 12),
                          Icon(Icons.lock_rounded, size: 18),
                        ],
                      ),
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

  void _buildProcessingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final navigator = Navigator.of(dialogContext);
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            navigator.pop();
            _buildSuccessDialog();
          }
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                child: Column(
                  children: [
                    const SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(strokeWidth: 8, strokeCap: StrokeCap.round),
                    ),
                    const SizedBox(height: 32),
                    const Text('Processing Payment...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                    const SizedBox(height: 12),
                    const Text('Please do not close the app or press back button.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _buildSuccessDialog() {
    _successController.forward(from: 0);
    HapticFeedback.heavyImpact();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 60),
                  ),
                  const SizedBox(height: 24),
                  const Text('Payment Successful!', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.green)),
                  const SizedBox(height: 12),
                  const Text('Order #KS45920 has been placed.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('You will receive a notification when your order is ready for pickup.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context); // Go back to main
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('TRACK ORDER', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _buildFailureDialog() {
    HapticFeedback.vibrate();
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 60),
                ),
                const SizedBox(height: 24),
                const Text('Payment Failed', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.red)),
                const SizedBox(height: 12),
                const Text('Something went wrong during the transaction. Please try again or use a different method.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('CANCEL', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('RETRY', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _glassDecoration() {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5)),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10))],
    );
  }
}
