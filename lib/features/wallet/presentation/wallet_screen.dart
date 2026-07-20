import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;

/// WalletScreen - A premium startup-quality Campus Wallet experience for KSCOS.
/// This screen provides a centralized hub for campus payments, rewards, and analytics.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _bgAnimationController;
  late final AnimationController _entranceAnimationController;
  late final AnimationController _balanceAnimationController;
  late final ScrollController _scrollController;

  // State
  bool _isLoading = false;
  double _balance = 1250.75;
  final String _studentName = "Aditya Vardhan";
  final String _walletId = "KS-8892-4521";

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    _bgAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _entranceAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _balanceAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    _simulateLoading();
  }

  void _simulateLoading() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    _entranceAnimationController.dispose();
    _balanceAnimationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildBackground(),
          _isLoading ? _buildLoadingState() : _buildMainContent(),
          _buildFloatingButton(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _bgAnimationController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(color: const Color(0xFF0A0A0A)),
            Positioned(
              top: -100 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 50),
              right: -50 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 50),
              child: _buildGlowBlob(400, Colors.deepPurple.withValues(alpha: 0.15)),
            ),
            Positioned(
              bottom: 100 + (math.cos(_bgAnimationController.value * 2 * math.pi) * 70),
              left: -100 + (math.sin(_bgAnimationController.value * 2 * math.pi) * 70),
              child: _buildGlowBlob(500, Colors.blueAccent.withValues(alpha: 0.1)),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGlowBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }

  Widget _buildMainContent() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async => _simulateLoading(),
        backgroundColor: Colors.amber,
        color: Colors.black,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildWalletCard()),
            SliverToBoxAdapter(child: _buildQuickActions()),
            SliverToBoxAdapter(child: _buildAnalytics()),
            SliverToBoxAdapter(child: _buildRewards()),
            SliverToBoxAdapter(child: _buildPaymentMethods()),
            SliverToBoxAdapter(child: const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'Recent Transactions',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
              ),
            )),
            _buildTransactions(),
            const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          FadeTransition(
            opacity: _entranceAnimationController,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(-0.2, 0), end: Offset.zero)
                  .animate(CurvedAnimation(parent: _entranceAnimationController, curve: Curves.easeOut)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                  ),
                  Text(
                    _studentName,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Text(
                      'ID: $_walletId',
                      style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ScaleTransition(
            scale: _entranceAnimationController,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard() {
    return FadeTransition(
      opacity: _entranceAnimationController,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          height: 220,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.blueAccent.withValues(alpha: 0.3),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: -50,
                right: -50,
                child: CircleAvatar(
                  radius: 100,
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Available Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: _balanceAnimationController,
                          builder: (context, child) {
                            return Text(
                              '₹${(_balance * _balanceAnimationController.value).toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900),
                            );
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _buildWalletMiniStat('Rewards', '2,450', Icons.auto_awesome_rounded),
                        const SizedBox(width: 24),
                        _buildWalletMiniStat('Cashback', '₹450', Icons.account_balance_wallet_rounded),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletMiniStat(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white60, size: 16),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    final List<Map<String, dynamic>> actions = [
      {'name': 'Add Money', 'icon': Icons.add_rounded, 'color': Colors.orange},
      {'name': 'Send', 'icon': Icons.send_rounded, 'color': Colors.blue},
      {'name': 'Scan QR', 'icon': Icons.qr_code_2_rounded, 'color': Colors.purple},
      {'name': 'Campus Pay', 'icon': Icons.business_center_rounded, 'color': Colors.green},
      {'name': 'Request', 'icon': Icons.call_received_rounded, 'color': Colors.pink},
      {'name': 'History', 'icon': Icons.history_rounded, 'color': Colors.amber},
    ];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          childAspectRatio: 1,
        ),
        itemCount: actions.length,
        itemBuilder: (context, index) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 600 + (index * 100)),
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Opacity(opacity: value, child: child),
              );
            },
            child: GestureDetector(
              onTap: () {},
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: actions[index]['color'].withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(actions[index]['icon'], color: actions[index]['color'], size: 24),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      actions[index]['name'],
                      style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactions() {
    final List<Map<String, dynamic>> transactions = [
      {'shop': 'Food Court', 'date': 'Today, 2:30 PM', 'amount': '- ₹120.00', 'status': 'Success', 'icon': Icons.fastfood_rounded, 'color': Colors.orange},
      {'shop': 'Stationery Hub', 'date': 'Today, 10:15 AM', 'amount': '- ₹85.00', 'status': 'Success', 'icon': Icons.edit_note_rounded, 'color': Colors.blue},
      {'shop': 'Wallet Top-up', 'date': 'Yesterday', 'amount': '+ ₹500.00', 'status': 'Success', 'icon': Icons.account_balance_wallet_rounded, 'color': Colors.green},
      {'shop': 'Juice Bar', 'date': 'Yesterday', 'amount': '- ₹45.00', 'status': 'Pending', 'icon': Icons.local_drink_rounded, 'color': Colors.pink},
    ];

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final tx = transactions[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tx['color'].withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(tx['icon'], color: tx['color'], size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tx['shop'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                            Text(tx['date'], style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tx['amount'],
                            style: TextStyle(
                              color: tx['amount'].startsWith('+') ? Colors.greenAccent : Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            tx['status'],
                            style: TextStyle(
                              color: tx['status'] == 'Success' ? Colors.green : Colors.amber,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        childCount: transactions.length,
      ),
    );
  }

  Widget _buildRewards() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rewards & Perks',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.withValues(alpha: 0.2), Colors.orange.withValues(alpha: 0.1)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars_rounded, color: Colors.amber, size: 40),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Loyalty Level: Silver', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: 0.6,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: const AlwaysStoppedAnimation(Colors.amber),
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('400 coins more for Gold level', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Text('Redeem', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    final List<Map<String, dynamic>> methods = [
      {'name': 'Campus Wallet', 'icon': Icons.account_balance_wallet_rounded, 'color': Colors.blue},
      {'name': 'UPI Payments', 'icon': Icons.bolt_rounded, 'color': Colors.green},
      {'name': 'Credit Card', 'icon': Icons.credit_card_rounded, 'color': Colors.purple},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saved Payment Methods',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          ...methods.map((method) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Icon(method['icon'], color: method['color']),
                const SizedBox(width: 16),
                Text(method['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded, color: Colors.white24),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildAnalytics() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Spending Analytics',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
              ),
              TextButton(
                onPressed: () => _showTransactionFilter(),
                child: const Text('View All', style: TextStyle(color: Colors.amber)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildSpendingCard('This Week', '₹850', Colors.blueAccent)),
              const SizedBox(width: 16),
              Expanded(child: _buildSpendingCard('This Month', '₹3,450', Colors.purpleAccent)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingCard(String label, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(amount, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildFloatingButton() {
    return Positioned(
      bottom: 30,
      left: 24,
      right: 24,
      child: Container(
        height: 65,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.blueAccent.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(25),
            child: const Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.payment_rounded, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'PAY NOW',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_rounded, size: 100, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 24),
          const Text('No transactions yet', style: TextStyle(color: Colors.white70, fontSize: 18)),
        ],
      ),
    );
  }

  void _showTransactionFilter() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.9),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 24),
                  const Text('Filter Transactions', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  _buildFilterItem('Today', true),
                  _buildFilterItem('This Week', false),
                  _buildFilterItem('This Month', false),
                  _buildFilterItem('Successful', false),
                  _buildFilterItem('Failed', false),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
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

  Widget _buildFilterItem(String title, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontSize: 16)),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.amber, size: 20),
        ],
      ),
    );
  }
}
