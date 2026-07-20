import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:timelines_plus/timelines_plus.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import '../models/order_status.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';
import '../providers/order_provider.dart';
import '../constants/app_constants.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  bool _showQR = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<OrderProvider>().fetchOrder(widget.orderId);
      if (!mounted) return;
      final order = context.read<OrderProvider>().currentOrder;
      if (order != null) {
        setState(() {
          _remainingSeconds = order.estimatedTimeMinutes * 60;
        });
        _startTimer();
      }
    });
  }

  void _startTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _countdownTimer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context, isDark),
      body: Consumer<OrderProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return _buildLoadingState(isDark);
          }

          final order = provider.currentOrder;
          if (order == null) {
            return _buildEmptyState(context, isDark);
          }

          return Stack(
            children: [
              _buildPremiumBackground(isDark),
              SafeArea(
                child: RefreshIndicator(
                  onRefresh: () => provider.fetchOrder(widget.orderId),
                  color: AppColors.primary,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        _buildLottieHeader(order.status),
                        const SizedBox(height: 24),
                        _buildStatusHeading(order.status, isDark),
                        const SizedBox(height: 30),
                        _buildLiveStatusCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildCountdownCard(isDark),
                        const SizedBox(height: 24),
                        _buildPremiumTimeline(order.status, isDark),
                        const SizedBox(height: 24),
                        _buildRotatingStatusMessages(isDark),
                        const SizedBox(height: 24),
                        _buildQRTokenSection(order, isDark),
                        const SizedBox(height: 24),
                        _buildPickupInfoCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildOrderSummaryCard(order, isDark),
                        const SizedBox(height: 24),
                        _buildPaymentDetailsCard(order, isDark),
                        const SizedBox(height: 30),
                        _buildActionButtons(context, order, isDark),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(Icons.arrow_back_ios_new_rounded, color: isDark ? Colors.white : Colors.black87),
      ),
      title: Text(
        "LIVE TRACKING",
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w900,
          letterSpacing: 3,
          color: isDark ? Colors.white70 : Colors.black54,
        ),
      ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.5, end: 0),
      centerTitle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: [
        IconButton(
          onPressed: () {},
          icon: Icon(Icons.headset_mic_rounded, color: isDark ? Colors.white : Colors.black87),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_active_rounded, color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildPremiumBackground(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgDark : AppColors.bgLight,
      ),
      child: Stack(
        children: [
          // Animated Blurs
          Positioned(
            top: -150,
            right: -100,
            child: _buildBlurCircle(350, AppColors.primary.withValues(alpha: 0.08)),
          ),
          Positioned(
            bottom: -100,
            left: -150,
            child: _buildBlurCircle(450, AppColors.secondary.withValues(alpha: 0.05)),
          ),
          // Floating Particles
          ...List.generate(12, (index) => _buildFloatingParticle(index, isDark)),
        ],
      ),
    );
  }

  Widget _buildBlurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).move(
          begin: const Offset(0, 0),
          end: const Offset(50, 50),
          duration: 10.seconds,
          curve: Curves.easeInOut,
        );
  }

  Widget _buildFloatingParticle(int index, bool isDark) {
    final random = (index * 7) % 10;
    return Positioned(
      left: (index * 50.0) % 400,
      top: (index * 120.0) % 800,
      child: Container(
        width: 4 + random.toDouble(),
        height: 4 + random.toDouble(),
        decoration: BoxDecoration(
          color: (index % 2 == 0 ? AppColors.primary : AppColors.secondary).withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(
          begin: 0,
          end: 40 + random.toDouble() * 10,
          duration: (5 + index).seconds,
          curve: Curves.easeInOut,
        );
  }

  Widget _buildLottieHeader(OrderStatus status) {
    String lottieUrl = 'https://assets5.lottiefiles.com/packages/lf20_tll0j4bb.json'; // Cooking
    if (status == OrderStatus.delivered) {
      lottieUrl = 'https://assets9.lottiefiles.com/packages/lf20_p86kvpmv.json'; // Success
    } else if (status == OrderStatus.campusDispatch) {
      lottieUrl = 'https://assets8.lottiefiles.com/packages/lf20_6p8ov8nd.json'; // Delivery
    }

    return Center(
      child: Lottie.network(
        lottieUrl,
        height: 220,
        fit: BoxFit.contain,
      ),
    ).animate().scale(duration: 800.ms, curve: Curves.elasticOut).fadeIn();
  }

  Widget _buildStatusHeading(OrderStatus status, bool isDark) {
    return Column(
      children: [
        Text(
          status.label.toUpperCase(),
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.bgDark,
            letterSpacing: -0.5,
          ),
        ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            status.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDark ? Colors.white70 : Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
        ),
      ],
    );
  }

  Widget _buildLiveStatusCard(OrderModel order, bool isDark) {
    return GlassmorphicContainer(
      width: double.infinity,
      height: 240,
      borderRadius: 28,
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
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCompactInfo("ORDER ID", "#${order.id.substring(0, min(8, order.id.length)).toUpperCase()}", isDark),
                _buildCompactInfo("TOKEN", order.queueNumber.toString().padLeft(3, '0'), isDark, highlight: true),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCompactInfo("STUDENT", order.studentName.split(' ')[0], isDark),
                _buildCompactInfo("CANTEEN", order.campusName.split(' ')[0], isDark),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCompactInfo("QUEUE POS", "#${order.queueNumber + 2}", isDark),
                _buildCompactInfo("EST. TIME", "${order.estimatedTimeMinutes} MIN", isDark),
              ],
            ),
            const Spacer(),
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? Colors.white10 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Stack(
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width * 0.4, // Simplified progress
                    decoration: BoxDecoration(
                      gradient: AppColors.premiumGradient,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildCompactInfo(String label, String value, bool isDark, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: isDark ? Colors.white38 : Colors.black38,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: highlight ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: highlight ? AppColors.primary : (isDark ? Colors.white : Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildCountdownCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.timer_outlined, color: AppColors.primary, size: 30),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Estimated Ready In",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
              Text(
                _formatDuration(_remainingSeconds),
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.bgDark,
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              value: _remainingSeconds / (20 * 60), // Example base 20 mins
              strokeWidth: 6,
              backgroundColor: isDark ? Colors.white10 : Colors.black12,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              strokeCap: StrokeCap.round,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildPremiumTimeline(OrderStatus currentStatus, bool isDark) {
    final steps = [
      "Order Confirmed",
      "Payment Successful",
      "Preparing Food",
      "Quality Check",
      "Packed",
      "Ready For Pickup",
    ];

    // Simple mapping logic for demonstration
    int currentStep = 2;
    if (currentStatus.index >= OrderStatus.cooking.index) currentStep = 2;
    if (currentStatus.index >= OrderStatus.qualityCheck.index) currentStep = 3;
    if (currentStatus.index >= OrderStatus.packing.index) currentStep = 4;
    if (currentStatus.index >= OrderStatus.delivered.index) currentStep = 5;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "PROGRESS TRACKER",
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: isDark ? Colors.white38 : Colors.black38,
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
              itemCount: steps.length,
              contentsBuilder: (context, index) {
                final isCompleted = index < currentStep;
                final isCurrent = index == currentStep;
                return Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[index],
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: isCurrent || isCompleted ? FontWeight.bold : FontWeight.w500,
                          color: isCurrent || isCompleted
                              ? (isCurrent ? AppColors.primary : AppColors.success)
                              : (isDark ? Colors.white24 : Colors.black26),
                        ),
                      ),
                      if (isCurrent)
                        Text(
                          "In progress...",
                          style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary.withValues(alpha: 0.7)),
                        ).animate(onPlay: (c) => c.repeat()).shimmer(),
                    ],
                  ),
                );
              },
              indicatorBuilder: (context, index) {
                final isCompleted = index < currentStep;
                final isCurrent = index == currentStep;
                if (isCurrent) {
                  return DotIndicator(
                    size: 24,
                    color: AppColors.primary,
                    child: const Icon(Icons.sync_rounded, size: 14, color: Colors.white)
                        .animate(onPlay: (c) => c.repeat())
                        .rotate(duration: 2.seconds),
                  );
                }
                return DotIndicator(
                  size: 20,
                  color: isCompleted ? AppColors.success : (isDark ? Colors.white10 : Colors.black12),
                  child: isCompleted ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                );
              },
              connectorBuilder: (context, index, type) {
                final isCompleted = index <= currentStep;
                return SolidLineConnector(
                  color: isCompleted ? AppColors.success : (isDark ? Colors.white10 : Colors.black12),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildRotatingStatusMessages(bool isDark) {
    return Center(
      child: DefaultTextStyle(
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
        child: AnimatedTextKit(
          animatedTexts: [
            FadeAnimatedText('Chef Rahul has started cooking...'),
            FadeAnimatedText('Preparing your meal with love...'),
            FadeAnimatedText('Fresh ingredients are being used...'),
            FadeAnimatedText('Ensuring top hygiene standards...'),
            FadeAnimatedText('Almost ready for pickup...'),
          ],
          repeatForever: true,
          pause: const Duration(seconds: 3),
        ),
      ),
    );
  }

  Widget _buildQRTokenSection(OrderModel order, bool isDark) {
    return Column(
      children: [
        _buildPrimaryButton(
          text: _showQR ? "HIDE QR TOKEN" : "VIEW QR TOKEN",
          icon: _showQR ? Icons.keyboard_arrow_up_rounded : Icons.qr_code_scanner_rounded,
          onPressed: () => setState(() => _showQR = !_showQR),
          isDark: isDark,
        ),
        if (_showQR)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: GlassmorphicContainer(
              width: double.infinity,
              height: 340,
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
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppShadows.glow,
                    ),
                    child: const Icon(Icons.qr_code_2_rounded, size: 160, color: Colors.black),
                  ).animate().scale(curve: Curves.elasticOut, duration: 800.ms),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      "Show this QR Code when your order is ready at the counter.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
      ],
    );
  }

  Widget _buildPickupInfoCard(OrderModel order, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.secondary),
              const SizedBox(width: 12),
              Text(
                "PICKUP INFORMATION",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoTile(Icons.storefront_rounded, "Canteen", order.campusName, isDark),
          _buildInfoTile(Icons.countertops_rounded, "Counter", order.pickupCounter, isDark),
          _buildInfoTile(Icons.layers_rounded, "Floor", "Level ${order.floor}", isDark),
          _buildInfoTile(Icons.business_rounded, "Building", order.deliveryBlock, isDark),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              side: BorderSide(color: AppColors.secondary.withOpacity(0.3)),
            ),
            icon: const Icon(Icons.directions_rounded, color: AppColors.secondary),
            label: Text("GET DIRECTIONS", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: AppColors.secondary)),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1.seconds);
  }

  Widget _buildInfoTile(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: isDark ? Colors.white24 : Colors.black26),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.white38 : Colors.black38)),
              Text(value, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard(OrderModel order, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "ORDER SUMMARY",
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),
          const SizedBox(height: 20),
          ...order.items.map((item) => _buildSummaryItem(item, isDark)),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total Amount Paid", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.black54)),
              Text("₹${order.totalAmount.toStringAsFixed(2)}",
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1.2.seconds);
  }

  Widget _buildSummaryItem(OrderItemModel item, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorWidget: (c, e, s) => Container(color: Colors.grey[200], child: const Icon(Icons.fastfood_rounded)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                Text("Quantity: ${item.quantity}", style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white54 : Colors.black54)),
              ],
            ),
          ),
          Text("₹${(item.price * item.quantity).toStringAsFixed(2)}",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildPaymentDetailsCard(OrderModel order, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          _buildInfoRow("Payment Status", "SUCCESSFUL", isDark, valueColor: AppColors.success),
          _buildInfoRow("Transaction ID", order.id.toUpperCase(), isDark),
          _buildInfoRow("Payment Method", order.paymentMethod, isDark),
          _buildInfoRow("Time", DateFormat('hh:mm a').format(order.orderDate), isDark),
        ],
      ),
    ).animate().fadeIn(delay: 1.4.seconds);
  }

  Widget _buildInfoRow(String label, String value, bool isDark, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 13, color: isDark ? Colors.white38 : Colors.black38)),
          Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: valueColor ?? (isDark ? Colors.white : Colors.black87))),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, OrderModel order, bool isDark) {
    return Column(
      children: [
        _buildPrimaryButton(
          text: "CALL CANTEEN",
          icon: Icons.phone_in_talk_rounded,
          onPressed: () {},
          isDark: isDark,
          color: AppColors.secondary,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSecondaryButton(
                text: "HOME",
                icon: Icons.home_rounded,
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSecondaryButton(
                text: "RECEIPT",
                icon: Icons.description_rounded,
                onPressed: () {},
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildPrimaryButton(
          text: "ORDER AGAIN",
          icon: Icons.reorder_rounded,
          onPressed: () {},
          isDark: isDark,
          color: Colors.transparent,
          outline: true,
        ),
        const SizedBox(height: 12),
        if (order.status.index < OrderStatus.cooking.index)
          TextButton(
            onPressed: () {},
            child: Text(
              "CANCEL ORDER",
              style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ),
      ],
    ).animate().fadeIn(delay: 1.6.seconds).slideY(begin: 0.2, end: 0);
  }

  Widget _buildPrimaryButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
    Color? color,
    bool outline = false,
  }) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: outline ? null : (color == null ? AppColors.premiumGradient : null),
        color: color,
        border: outline ? Border.all(color: isDark ? Colors.white24 : Colors.black12, width: 2) : null,
        boxShadow: outline ? null : [BoxShadow(color: (color ?? AppColors.primary).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: outline ? (isDark ? Colors.white : Colors.black87) : Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        icon: Icon(icon),
        label: Text(text, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
      ),
    );
  }

  Widget _buildSecondaryButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: isDark ? Colors.white70 : Colors.black54),
        label: Text(text, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Container(
      color: isDark ? AppColors.bgDark : AppColors.bgLight,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.network('https://assets9.lottiefiles.com/packages/lf20_p86kvpmv.json', height: 200),
            const SizedBox(height: 20),
            Text(
              "Syncing with Kitchen...",
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black54),
            ).animate(onPlay: (c) => c.repeat()).shimmer(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Container(
      color: isDark ? AppColors.bgDark : AppColors.bgLight,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.network('https://assets10.lottiefiles.com/packages/lf20_ghp9m690.json', height: 250),
          const SizedBox(height: 24),
          Text(
            "No Active Orders Found",
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
          ),
          const SizedBox(height: 12),
          Text(
            "Browse our menu to satisfy your cravings!",
            style: GoogleFonts.poppins(color: isDark ? Colors.white54 : Colors.black54),
          ),
          const SizedBox(height: 40),
          _buildPrimaryButton(
            text: "EXPLORE CANTEENS",
            icon: Icons.restaurant_menu_rounded,
            onPressed: () => Navigator.pop(context),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}
