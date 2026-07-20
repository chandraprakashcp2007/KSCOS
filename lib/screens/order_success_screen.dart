import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:timelines_plus/timelines_plus.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../providers/order_provider.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';
import '../constants/app_constants.dart';

class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 4));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orderProvider = Provider.of<OrderProvider>(context);
    final order = orderProvider.currentOrder;

    if (order == null) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Order data not found.",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Return Home"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: Stack(
        children: [
          _buildAnimatedBackground(isDark),
          _buildConfettiOverlay(),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSuccessHeader(order, isDark),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Column(
                      children: [
                        _buildOrderInfoCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildQRTokenCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildOrderItemsSection(order, isDark),
                        const SizedBox(height: 24),
                        _buildPaymentSummaryCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildRewardCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildOrderStatusTimeline(order, isDark),
                        const SizedBox(height: 24),
                        _buildSmartInfoCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildSupportCard(isDark),
                        const SizedBox(height: 40),
                        _buildBottomButtons(context, isDark),
                        const SizedBox(height: 60),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BACKGROUND
  // ---------------------------------------------------------------------------

  Widget _buildAnimatedBackground(bool isDark) {
    return Stack(
      children: [
        // Base animated gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF0F172A),
                      const Color(0xFF1E293B),
                      const Color(0xFF0F172A),
                    ]
                  : [
                      const Color(0xFFF8FAFC),
                      const Color(0xFFF1F5F9),
                      const Color(0xFFF8FAFC),
                    ],
            ),
          ),
        ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
              duration: 10.seconds,
              color: AppColors.primary.withOpacity(0.05),
            ),

        // Floating Circles
        Positioned(
          top: -100,
          right: -50,
          child: _buildFloatingCircle(200, AppColors.primary.withOpacity(0.1)),
        ),
        Positioned(
          bottom: 100,
          left: -80,
          child: _buildFloatingCircle(300, AppColors.secondary.withOpacity(0.1)),
        ),

        // Floating Particles
        ...List.generate(15, (index) {
          final random = Random();
          return Positioned(
            top: random.nextDouble() * 800,
            left: random.nextDouble() * 400,
            child: _buildParticle(index),
          );
        }),
      ],
    );
  }

  Widget _buildFloatingCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: 0, end: 50, duration: 4.seconds, curve: Curves.easeInOut)
        .blur(begin: const Offset(40, 40), end: const Offset(80, 80));
  }

  Widget _buildParticle(int index) {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .move(
          begin: const Offset(0, 0),
          end: Offset(Random().nextDouble() * 50 - 25, Random().nextDouble() * 50 - 25),
          duration: (2 + index % 3).seconds,
          curve: Curves.easeInOut,
        )
        .fadeIn(duration: 1.seconds);
  }

  // ---------------------------------------------------------------------------
  // HEADER & SUCCESS ICON
  // ---------------------------------------------------------------------------

  Widget _buildSuccessHeader(OrderModel order, bool isDark) {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          const SizedBox(height: 40),
          _buildAnimatedSuccessIcon(),
          const SizedBox(height: 24),
          Text(
            "Order Successfully Placed",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.bgDark,
              letterSpacing: -0.5,
            ),
          )
              .animate()
              .fadeIn(duration: 800.ms, delay: 400.ms)
              .moveY(begin: 20, end: 0, curve: Curves.easeOutQuad),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Thank you for ordering with KSCOS.\nYour delicious meal is now being prepared.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black54,
                height: 1.5,
              ),
            )
                .animate()
                .fadeIn(duration: 800.ms, delay: 600.ms)
                .moveY(begin: 20, end: 0, curve: Curves.easeOutQuad),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildAnimatedSuccessIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Success Ring Ripple
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withOpacity(0.1),
          ),
        )
            .animate(onPlay: (c) => c.repeat())
            .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.5, 1.5), duration: 2.seconds, curve: Curves.easeOut)
            .fadeOut(duration: 2.seconds),

        // Static Ring
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withOpacity(0.2), width: 4),
          ),
        ).animate().scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 600.ms, curve: Curves.elasticOut),

        // Main Icon
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.premiumGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 50),
        )
            .animate()
            .scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 800.ms, curve: Curves.elasticOut)
            .shimmer(delay: 1.seconds, duration: 2.seconds),

        // Floating Sparks
        ...List.generate(8, (i) {
          final angle = (i * 45) * pi / 180;
          return _buildSpark(angle);
        }),
      ],
    );
  }

  Widget _buildSpark(double angle) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        height: 140,
        alignment: Alignment.topCenter,
        child: Container(
          width: 4,
          height: 15,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.6),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: 400.ms)
        .scaleY(begin: 0, end: 1, duration: 400.ms)
        .moveY(begin: 0, end: -20, duration: 800.ms)
        .fadeOut(delay: 400.ms);
  }

  // ---------------------------------------------------------------------------
  // CARDS
  // ---------------------------------------------------------------------------

  Widget _buildOrderInfoCard(OrderModel order, bool isDark) {
    return _buildPremiumCard(
      isDark: isDark,
      child: Column(
        children: [
          _buildInfoRow("Order ID", "#${order.id.toUpperCase().substring(0, min(8, order.id.length))}", isDark),
          _buildDivider(isDark),
          _buildInfoRow("Token Number", order.queueNumber.toString().padLeft(3, '0'), isDark, isHighlight: true),
          _buildDivider(isDark),
          _buildInfoRow("Order Time", DateFormat('hh:mm a').format(order.orderDate), isDark),
          _buildDivider(isDark),
          _buildInfoRow("Canteen", order.campusName, isDark),
          _buildDivider(isDark),
          _buildInfoRow("Pickup Counter", order.pickupCounter, isDark),
        ],
      ),
    ).animate().slideY(begin: 0.2, end: 0, duration: 800.ms, delay: 800.ms).fadeIn(duration: 800.ms, delay: 800.ms);
  }

  Widget _buildQRTokenCard(OrderModel order, bool isDark) {
    return GlassmorphicContainer(
      width: double.infinity,
      height: 320,
      borderRadius: 24,
      blur: 20,
      alignment: Alignment.center,
      border: 2,
      linearGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]
            : [Colors.black.withOpacity(0.05), Colors.black.withOpacity(0.02)],
      ),
      borderGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary.withOpacity(0.5), AppColors.secondary.withOpacity(0.5)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "DIGITAL PICKUP TOKEN",
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: isDark ? Colors.white60 : Colors.black45,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppShadows.soft,
            ),
            child: const Icon(Icons.qr_code_2_rounded, size: 140, color: Colors.black),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds, color: AppColors.primary.withOpacity(0.1)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Scan this QR code at the counter to collect your food.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
        ],
      ),
    ).animate().scale(delay: 1.seconds, duration: 800.ms, curve: Curves.easeOutBack).fadeIn(delay: 1.seconds);
  }

  Widget _buildOrderItemsSection(OrderModel order, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            "Order Items",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.bgDark,
            ),
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: order.items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = order.items[index];
            return _buildItemTile(item, isDark);
          },
        ),
      ],
    ).animate().fadeIn(delay: 1.2.seconds).slideX(begin: 0.1, end: 0);
  }

  Widget _buildItemTile(OrderItemModel item, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey[300]),
              errorWidget: (context, url, error) => Container(
                color: AppColors.primary.withOpacity(0.1),
                child: const Icon(Icons.fastfood_rounded, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.bgDark,
                  ),
                ),
                Text(
                  "Qty: ${item.quantity} x ₹${item.price.toStringAsFixed(2)}",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "₹${(item.price * item.quantity).toStringAsFixed(2)}",
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryCard(OrderModel order, bool isDark) {
    return _buildPremiumCard(
      isDark: isDark,
      child: Column(
        children: [
          _buildInfoRow("Subtotal", "₹${(order.totalAmount * 0.9).toStringAsFixed(2)}", isDark),
          _buildInfoRow("Platform Fee", "₹2.00", isDark),
          _buildInfoRow("Taxes (GST)", "₹${(order.totalAmount * 0.05).toStringAsFixed(2)}", isDark),
          _buildDivider(isDark),
          _buildInfoRow("Grand Total", "₹${order.totalAmount.toStringAsFixed(2)}", isDark, isHighlight: true, highlightColor: AppColors.primary),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_rounded, color: AppColors.success, size: 16),
                const SizedBox(width: 6),
                Text(
                  "Paid via ${order.paymentMethod}",
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.success),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1.4.seconds).slideY(begin: 0.1, end: 0);
  }

  Widget _buildRewardCard(OrderModel order, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFAB00), Color(0xFFFFD600)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFAB00).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(Icons.stars_rounded, size: 100, color: Colors.white.withOpacity(0.2)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Congratulations!",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                "You earned ${order.campusCoins} Campus Coins & ${order.xpEarned} XP",
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.white.withOpacity(0.9)),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.military_tech_rounded, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      "Level Up: Silver Canteener",
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1.6.seconds).scale(delay: 1.6.seconds);
  }

  Widget _buildOrderStatusTimeline(OrderModel order, bool isDark) {
    return _buildPremiumCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Order Status",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.bgDark,
            ),
          ),
          const SizedBox(height: 20),
          FixedTimeline.tileBuilder(
            theme: TimelineThemeData(
              nodePosition: 0,
              indicatorTheme: const IndicatorThemeData(size: 20),
              connectorTheme: const ConnectorThemeData(thickness: 3),
            ),
            builder: TimelineTileBuilder.connected(
              connectionDirection: ConnectionDirection.before,
              itemCount: 4,
              contentsBuilder: (context, index) {
                final labels = ["Order Confirmed", "Kitchen Accepted", "Preparing", "Ready For Pickup"];
                final isCompleted = index <= 1; // Simulated
                return Padding(
                  padding: const EdgeInsets.only(left: 12, bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        labels[index],
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: isCompleted ? FontWeight.bold : FontWeight.w500,
                          color: isCompleted ? AppColors.primary : (isDark ? Colors.white38 : Colors.black38),
                        ),
                      ),
                    ],
                  ),
                );
              },
              indicatorBuilder: (context, index) {
                final isCompleted = index <= 1;
                return DotIndicator(
                  color: isCompleted ? AppColors.primary : (isDark ? Colors.white.withOpacity(0.1) : Colors.black12),
                  child: isCompleted ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                );
              },
              connectorBuilder: (context, index, type) {
                final isCompleted = index <= 1;
                return SolidLineConnector(
                  color: isCompleted ? AppColors.primary : (isDark ? Colors.white.withOpacity(0.1) : Colors.black12),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1.8.seconds);
  }

  Widget _buildSmartInfoCard(OrderModel order, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.info.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.info, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Estimated pickup in ${order.estimatedTimeMinutes} mins. Collect from Counter ${order.pickupCounter}.",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, color: AppColors.info, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Canteen Hours: 08:30 AM - 08:00 PM",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 2.seconds);
  }

  Widget _buildSupportCard(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Need help with your order?",
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        TextButton(
          onPressed: () {},
          child: Text(
            "Contact Support",
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.secondary,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 2.1.seconds);
  }

  // ---------------------------------------------------------------------------
  // BUTTONS
  // ---------------------------------------------------------------------------

  Widget _buildBottomButtons(BuildContext context, bool isDark) {
    return Column(
      children: [
        _buildPrimaryButton(
          text: "Track Order",
          icon: Icons.map_rounded,
          onPressed: () {
            // Navigate to tracking
          },
        ),
        const SizedBox(height: 16),
        _buildSecondaryButton(
          text: "Back to Home",
          icon: Icons.home_rounded,
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildOutlinedButton(
                text: "Receipt",
                icon: Icons.receipt_rounded,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildOutlinedButton(
                text: "Share",
                icon: Icons.share_rounded,
                onPressed: () {},
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {},
          child: Text(
            "Order Again",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 2.2.seconds).slideY(begin: 0.2, end: 0);
  }

  Widget _buildPrimaryButton({required String text, required IconData icon, required VoidCallback onPressed}) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: AppColors.premiumGradient,
        boxShadow: AppShadows.glow,
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        icon: Icon(icon),
        label: Text(text, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    ).animate().scale(delay: 2.2.seconds, duration: 400.ms, curve: Curves.easeOutBack);
  }

  Widget _buildSecondaryButton({required String text, required IconData icon, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).cardColor,
          foregroundColor: AppColors.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppColors.primary.withOpacity(0.2)),
          ),
        ),
        icon: Icon(icon),
        label: Text(text, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildOutlinedButton({required String text, required IconData icon, required VoidCallback onPressed}) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: Colors.grey.withOpacity(0.3)),
      ),
      icon: Icon(icon, size: 20, color: Colors.grey),
      label: Text(text, style: GoogleFonts.poppins(color: Colors.grey[600], fontWeight: FontWeight.w600)),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  Widget _buildConfettiOverlay() {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: _confettiController,
        blastDirection: pi / 2,
        maxBlastForce: 5,
        minBlastForce: 2,
        emissionFrequency: 0.05,
        numberOfParticles: 20,
        gravity: 0.1,
        colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
      ),
    );
  }

  Widget _buildPremiumCard({required Widget child, required bool isDark}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.soft,
      ),
      child: child,
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark, {bool isHighlight = false, Color? highlightColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: isHighlight ? 18 : 14,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
              color: highlightColor ?? (isDark ? Colors.white : AppColors.bgDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(height: 24, thickness: 1, color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05));
  }
}
