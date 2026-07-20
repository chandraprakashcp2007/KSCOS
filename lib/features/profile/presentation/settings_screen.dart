import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// MARK: - Main Screen

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _backgroundController;
  late final AnimationController _entranceController;
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;

  // State
  bool _isDarkMode = true;
  bool _pushNotifications = true;
  bool _orderUpdates = true;
  bool _appLock = false;
  double _fontSize = 1.0;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _scrollController = ScrollController();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _entranceController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // MARK: - Private Builders

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).colorScheme.surface,
                    Theme.of(context).colorScheme.primaryContainer.withOpacity(0.1),
                    Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.1),
                  ],
                  stops: [
                    0.0,
                    0.5 + 0.2 * math.sin(_backgroundController.value * 2 * math.pi),
                    1.0,
                  ],
                ),
              ),
            ),
            CustomPaint(
              painter: ParticlePainter(_backgroundController.value),
              size: Size.infinite,
            ),
            // Floating Glows
            Positioned(
              top: -100 + 50 * math.sin(_backgroundController.value * 2 * math.pi),
              right: -100 + 50 * math.cos(_backgroundController.value * 2 * math.pi),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                ),
              ),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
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
            color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
          ),
        ),
      ),
      leading: FadeTransition(
        opacity: _entranceController,
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: FadeTransition(
        opacity: _entranceController,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, -0.2), end: Offset.zero).animate(_entranceController),
          child: Text(
            "Settings",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
          ),
        ),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () {}),
        IconButton(icon: const Icon(Icons.help_outline_rounded), onPressed: () {}),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildProfileHeader() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _entranceController,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: GlassCard(
            borderRadius: 30,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Hero(
                        tag: 'profile_avatar',
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
                            image: const DecorationImage(
                              image: NetworkImage("https://api.dicebear.com/7.x/avataaars/png?seed=Felix"),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Aditya Vardhan",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "21ITR001 • IT Department",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildProfileStat("Year", "3rd"),
                      _buildDivider(),
                      _buildProfileStat("CGPA", "9.2"),
                      _buildDivider(),
                      _buildProfileStat("Credits", "124"),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text("Edit Profile"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 20,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
        child: GlassCard(
          borderRadius: 20,
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: "Search settings...",
              prefixIcon: const Icon(Icons.search_rounded),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    return _buildSection(
      "Account",
      [
        SettingsTile(
          icon: Icons.person_outline_rounded,
          title: "Personal Information",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.school_outlined,
          title: "Academic Details",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.alternate_email_rounded,
          title: "Email",
          trailing: const Text("aditya@kiot.ac.in"),
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.phone_android_rounded,
          title: "Phone",
          trailing: const Text("+91 98765 43210"),
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.link_rounded,
          title: "Linked Accounts",
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildAppearanceSection() {
    return _buildSection(
      "Appearance",
      [
        SettingsTile(
          icon: Icons.dark_mode_outlined,
          title: "Dark Mode",
          trailing: Switch(
            value: _isDarkMode,
            onChanged: (val) => setState(() => _isDarkMode = val),
          ),
        ),
        SettingsTile(
          icon: Icons.palette_outlined,
          title: "Dynamic Colors",
          trailing: Switch(value: true, onChanged: (v) {}),
        ),
        SettingsTile(
          icon: Icons.format_size_rounded,
          title: "Font Size",
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildNotificationSection() {
    return _buildSection(
      "Notifications",
      [
        SettingsTile(
          icon: Icons.notifications_active_outlined,
          title: "Push Notifications",
          trailing: Switch(
            value: _pushNotifications,
            onChanged: (val) => setState(() => _pushNotifications = val),
          ),
        ),
        SettingsTile(
          icon: Icons.shopping_bag_outlined,
          title: "Order Updates",
          trailing: Switch(
            value: _orderUpdates,
            onChanged: (val) => setState(() => _orderUpdates = val),
          ),
        ),
        SettingsTile(
          icon: Icons.local_offer_outlined,
          title: "Promotions & Offers",
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return _buildSection(
      "Security",
      [
        SettingsTile(
          icon: Icons.lock_outline_rounded,
          title: "App Lock",
          trailing: Switch(
            value: _appLock,
            onChanged: (val) => setState(() => _appLock = val),
          ),
        ),
        SettingsTile(
          icon: Icons.fingerprint_rounded,
          title: "Biometric Unlock",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.password_rounded,
          title: "Change Password",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.privacy_tip_outlined,
          title: "Privacy Settings",
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildCampusSection() {
    return _buildSection(
      "Campus",
      [
        SettingsTile(
          icon: Icons.location_on_outlined,
          title: "Default Pickup Point",
          trailing: const Text("Main Canteen"),
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.language_rounded,
          title: "App Language",
          trailing: const Text("English (US)"),
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.calendar_today_rounded,
          title: "Academic Year",
          trailing: const Text("2023-2024"),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildPaymentSection() {
    return _buildSection(
      "Payment",
      [
        SettingsTile(
          icon: Icons.account_balance_wallet_outlined,
          title: "Campus Wallet",
          trailing: const Text("₹450.00", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.payment_rounded,
          title: "Payment Methods",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.credit_card_rounded,
          title: "Saved Cards",
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildAccessibilitySection() {
    return _buildSection(
      "Accessibility",
      [
        SettingsTile(
          icon: Icons.text_fields_rounded,
          title: "Larger Text",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.contrast_rounded,
          title: "High Contrast",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.motion_photos_off_rounded,
          title: "Reduce Motion",
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildStorageSection() {
    return _buildSection(
      "Storage",
      [
        SettingsTile(
          icon: Icons.storage_rounded,
          title: "Cache Size",
          trailing: const Text("45 MB"),
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.delete_outline_rounded,
          title: "Clear Cache",
          onTap: () {},
          destructive: true,
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return _buildSection(
      "About",
      [
        SettingsTile(
          icon: Icons.info_outline_rounded,
          title: "Version",
          trailing: const Text("2.4.0 (Build 45)"),
        ),
        SettingsTile(
          icon: Icons.policy_outlined,
          title: "Privacy Policy",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.description_outlined,
          title: "Terms & Conditions",
          onTap: () {},
        ),
        SettingsTile(
          icon: Icons.workspace_premium_outlined,
          title: "Licenses",
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      sliver: SliverToBoxAdapter(
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Colors.redAccent, Color(0xFFFF5252)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: InkWell(
            onTap: _showLogoutDialog,
            borderRadius: BorderRadius.circular(20),
            child: const Center(
              child: Text(
                "LOGOUT",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Logout",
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
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 40),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        "Sign Out?",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Are you sure you want to logout from KSCOS?",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("CANCEL"),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text("LOGOUT"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 12),
              child: Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            GlassCard(
              borderRadius: 24,
              child: Column(
                children: children,
              ),
            ),
          ],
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
              _buildProfileHeader(),
              _buildSearchBar(),
              _buildAccountSection(),
              _buildAppearanceSection(),
              _buildNotificationSection(),
              _buildSecuritySection(),
              _buildCampusSection(),
              _buildPaymentSection(),
              _buildAccessibilitySection(),
              _buildStorageSection(),
              _buildAboutSection(),
              _buildLogoutButton(),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ],
      ),
    );
  }
}

// MARK: - Helper Widgets

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;

  const GlassCard({super.key, required this.child, this.borderRadius = 24});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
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

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (destructive ? Colors.red : Theme.of(context).colorScheme.primary).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: destructive ? Colors.red : Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: destructive ? Colors.red : null,
                ),
              ),
            ),
            if (trailing != null) trailing! else const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
          ],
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
    final paint = Paint()..color = Colors.white.withOpacity(0.05);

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
  final double size = math.Random().nextDouble() * 10 + 5;
  final double speed = math.Random().nextDouble() * 0.1 + 0.05;
  final double offset = math.Random().nextDouble() * 2 * math.pi;
}
