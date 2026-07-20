import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:math' as math;

/// QrPickupScreen - A premium startup-quality QR pickup verification experience for KSCOS.
/// Features high-end animations, glassmorphism, and a sophisticated design system.
class QrPickupScreen extends StatefulWidget {
  const QrPickupScreen({super.key});

  @override
  State<QrPickupScreen> createState() => _QrPickupScreenState();
}

class _QrPickupScreenState extends State<QrPickupScreen>
    with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _bgAnimationController;
  late final AnimationController _entranceController;
  late final AnimationController _qrPulseController;
  late final AnimationController _qrGlowController;
  late final ScrollController _scrollController;
  late final AnimationController _timerAnimationController;

  // Timer State
  late Timer _timer;
  int _secondsRemaining = 300; // 5 minutes
  final int _totalSeconds = 300;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // 1. Background Particle Animation Controller
    _bgAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // 2. Entrance Staggered Animation Controller
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    // 3. QR Card Pulse Animation Controller
    _qrPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // 4. QR Glow Rotation Animation Controller
    _qrGlowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // 5. Timer Progress Controller
    _timerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 300),
    )..reverse(from: 1.0);

    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer.cancel();
        _showExpiredDialog();
      }
    });
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    _entranceController.dispose();
    _qrPulseController.dispose();
    _qrGlowController.dispose();
    _scrollController.dispose();
    _timerAnimationController.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildBackground(),
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildQrCard()),
              SliverToBoxAdapter(child: _buildCountdown()),
              SliverToBoxAdapter(child: _buildOrderInfo()),
              SliverToBoxAdapter(child: _buildStudentInfo()),
              SliverToBoxAdapter(child: _buildInstructions()),
              SliverToBoxAdapter(child: _buildShopInfo()),
              SliverToBoxAdapter(child: _buildActions()),
              const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
            ],
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  // 1. Premium Animated Background
  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _bgAnimationController,
      builder: (context, child) {
        return Stack(
          children: [
            // Base Deep Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F0C29),
                    Color(0xFF302B63),
                    Color(0xFF24243E),
                  ],
                ),
              ),
            ),
            // Floating Glow Circles
            Positioned(
              top: -100 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 50),
              left: -50 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 30),
              child: _buildBlurCircle(400, const Color(0xFF6A11CB).withValues(alpha: 0.2)),
            ),
            Positioned(
              bottom: 100 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 60),
              right: -100 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 40),
              child: _buildBlurCircle(500, const Color(0xFF2575FC).withValues(alpha: 0.15)),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              left: MediaQuery.of(context).size.width * 0.3,
              child: _buildBlurCircle(300, const Color(0xFFFF0080).withValues(alpha: 0.1)),
            ),
            // Glassmorphism Overlay
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBlurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }

  // 2. Premium Animated AppBar
  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.black.withValues(alpha: 0.7),
      expandedHeight: 0,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(color: Colors.transparent),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Pickup QR',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 20,
          letterSpacing: -0.5,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.help_outline_rounded, color: Colors.white),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // 3. Welcome Header
  Widget _buildHeader() {
    return FadeTransition(
      opacity: _entranceController,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
            .animate(CurvedAnimation(
          parent: _entranceController,
          curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
        )),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: [
              const Text(
                'Pickup Ready 🎉',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your order is ready. Proceed to the pickup counter.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 4. Large Premium QR Card
  Widget _buildQrCard() {
    return AnimatedBuilder(
      animation: Listenable.merge([_qrPulseController, _qrGlowController]),
      builder: (context, child) {
        final pulse = 1.0 + (_qrPulseController.value * 0.03);
        return ScaleTransition(
          scale: AlwaysStoppedAnimation(pulse),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Hero(
              tag: 'qr_card_hero',
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(35),
                  gradient: SweepGradient(
                    center: Alignment.center,
                    startAngle: 0.0,
                    endAngle: math.pi * 2,
                    colors: const [
                      Colors.transparent,
                      Color(0xFFFF0080),
                      Colors.transparent,
                    ],
                    transform: GradientRotation(_qrGlowController.value * 2 * math.pi),
                  ),
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Column(
                          children: [
                            // QR Image Placeholder
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF0080).withValues(alpha: 0.2),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: Column(
                                children: List.generate(12, (y) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(12, (x) {
                                      final active = math.Random(x + y * 12).nextBool();
                                      return Container(
                                        width: 14,
                                        height: 14,
                                        margin: const EdgeInsets.all(1.5),
                                        decoration: BoxDecoration(
                                          color: active ? Colors.black : Colors.white,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      );
                                    }),
                                  );
                                }),
                              ),
                            ),
                            const SizedBox(height: 32),
                            _buildInfoRow('Order ID', '#KSC-9982-12', Colors.white),
                            const SizedBox(height: 12),
                            _buildInfoRow('Pickup Code', '4492', Colors.amber, isLarge: true),
                            const Divider(height: 40, color: Colors.white10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildDetailItem('Student', 'Aditya Vardhan'),
                                _buildDetailItem('Queue No', '#08', isRight: true),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildDetailItem('Shop', 'Campus Canteen A'),
                                _buildDetailItem('Counter', 'C-02', isRight: true),
                              ],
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
      },
    );
  }

  Widget _buildInfoRow(String label, String value, Color color, {bool isLarge = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14, fontWeight: FontWeight.w600),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: isLarge ? 28 : 16,
            fontWeight: isLarge ? FontWeight.w900 : FontWeight.w800,
            letterSpacing: isLarge ? 4 : 0,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value, {bool isRight = false}) {
    return Column(
      crossAxisAlignment: isRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  // 5. Circular Countdown Timer
  Widget _buildCountdown() {
    final progress = _secondsRemaining / _totalSeconds;
    final color = _secondsRemaining < 60 ? Colors.redAccent : Colors.greenAccent;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                backgroundColor: Colors.white10,
                color: color,
              ),
            ),
            // Inner Pulse Glow
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 1),
              curve: Curves.easeInOut,
              builder: (context, value, child) {
                return Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.1 * value),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                );
              },
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(_secondsRemaining ~/ 60).toString().padLeft(2, '0')}:${(_secondsRemaining % 60).toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: color,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Remaining',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 6. Order Information Card
  Widget _buildOrderInfo() {
    return _buildGlassCard(
      title: 'Order Information',
      child: Column(
        children: [
          _buildOrderItem('Classic Veggie Wrap', '02', '₹180'),
          _buildOrderItem('Lemon Iced Tea', '01', '₹45'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Colors.white10),
          ),
          _buildOrderSummaryRow('Subtotal', '₹225'),
          _buildOrderSummaryRow('Taxes', '₹15'),
          _buildOrderSummaryRow('Total Amount', '₹240', isBold: true),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 16),
                SizedBox(width: 8),
                Text(
                  'Paid via Campus Wallet',
                  style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(String name, String qty, String price) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${qty}x',
              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 12),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          Text(price, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isBold ? 18 : 14,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // 7. Student Information Card
  Widget _buildStudentInfo() {
    return _buildGlassCard(
      title: 'Student Information',
      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              image: const DecorationImage(
                image: NetworkImage('https://picsum.photos/seed/student_42/200/200'),
                fit: BoxFit.cover,
              ),
              border: Border.all(color: Colors.white24, width: 2),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text('Aditya Vardhan', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    SizedBox(width: 8),
                    Icon(Icons.verified_rounded, color: Colors.blueAccent, size: 18),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Roll: 21CSR001 • CSE Dept', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13)),
                Text('3rd Year • Semester VI', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 8. Pickup Instructions Timeline
  Widget _buildInstructions() {
    return _buildGlassCard(
      title: 'Pickup Instructions',
      child: Column(
        children: [
          _buildTimelineStep(1, 'Show QR Code', 'Present your screen at the shop counter.', Icons.qr_code_scanner_rounded),
          _buildTimelineStep(2, 'Shop Scans QR', 'The shop owner will verify your order.', Icons.camera_alt_rounded),
          _buildTimelineStep(3, 'Verify & Collect', 'Collect your items after instant verification.', Icons.shopping_bag_rounded),
          _buildTimelineStep(4, 'Confirm Pickup', 'Mark as collected to complete the order.', Icons.done_all_rounded, isLast: true),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(int step, String title, String desc, IconData icon, {bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF0080).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFF0080).withValues(alpha: 0.5)),
                ),
                child: Center(
                  child: Text(
                    step.toString(),
                    style: const TextStyle(color: Color(0xFFFF0080), fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.white10,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: Colors.white70, size: 18),
                      const SizedBox(width: 8),
                      Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(desc, style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 9. Shop Information Card
  Widget _buildShopInfo() {
    return _buildGlassCard(
      title: 'Shop Information',
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              image: const DecorationImage(
                image: NetworkImage('https://picsum.photos/seed/shop_12/300/300'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Campus Canteen A', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                    const Text(' 4.8 • ', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w700)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('OPEN', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Counter #02 • Main Block', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.phone_rounded, color: Colors.blueAccent, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // 10. Quick Action Buttons
  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildActionBtn(Icons.share_rounded, 'Share QR')),
              const SizedBox(width: 16),
              Expanded(child: _buildActionBtn(Icons.file_download_outlined, 'Download')),
            ],
          ),
          const SizedBox(height: 16),
          _buildActionBtn(Icons.refresh_rounded, 'Refresh Pickup QR', isFull: true),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {},
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('View Full Order Details', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w700)),
                Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, String label, {bool isFull = false}) {
    return Container(
      width: isFull ? double.infinity : null,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  // 11. Sticky Bottom Button
  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
            ),
            child: Container(
              height: 65,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6A11CB).withValues(alpha: 0.3),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _showSuccessDialog,
                  borderRadius: BorderRadius.circular(22),
                  child: const Center(
                    child: Text(
                      'I\'VE COLLECTED MY ORDER',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 1.2,
                      ),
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

  // Helper: Glass Card Builder
  Widget _buildGlassCard({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 12),
            child: Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Success',
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        final curve = Curves.elasticOut.transform(anim1.value);
        return Transform.scale(
          scale: curve,
          child: Opacity(
            opacity: anim1.value,
            child: AlertDialog(
              backgroundColor: Colors.transparent,
              contentPadding: EdgeInsets.zero,
              content: ClipRRect(
                borderRadius: BorderRadius.circular(35),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(35),
                      border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.greenAccent.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 50),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Verified Successfully',
                          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Thank you for ordering with KSCOS. Your order has been successfully picked up.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white60, fontSize: 14),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.greenAccent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('BACK TO HOME', style: TextStyle(fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showExpiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              SizedBox(width: 12),
              Text('QR Expired', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            ],
          ),
          content: const Text(
            'The pickup QR code has expired for security reasons. Please generate a new one.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('GO BACK', style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _secondsRemaining = 300);
                _startCountdown();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('REFRESH QR', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        );
      },
    );
  }
}
