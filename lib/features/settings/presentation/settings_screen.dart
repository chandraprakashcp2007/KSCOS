import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// KSCOS Premium Settings Screen
/// A high-end, production-ready settings interface for the Kiot Smart Campus Ordering System.
/// Features: Material 3, Glassmorphism, Staggered Animations, and Premium UI/UX.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _mainController;
  late final AnimationController _gradientController;
  late final ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  // Animations
  late final Animation<double> _fadeInAnimation;
  late final Animation<Offset> _slideAnimation;
  late final List<Animation<double>> _staggeredAnimations;

  // State Variables (Dummy)
  bool _isSearchFocused = false;
  bool _pushNotifications = true;
  bool _orderUpdates = true;
  bool _paymentAlerts = true;
  bool _promoOffers = false;
  bool _campusAnnouncements = true;
  bool _emailNotifications = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _biometricEnabled = true;
  bool _twoFactorEnabled = false;
  String _selectedTheme = 'System';
  String _selectedLanguage = 'English (US)';
  double _fontSize = 1.0;
  String _cacheSize = "124.5 MB";

  @override
  void initState() {
    super.initState();

    // Initialize Main Animation Controller
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Initialize Background Gradient Animation
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);

    _scrollController = ScrollController();

    // Basic Entrance Animations
    _fadeInAnimation = CurvedAnimation(
      parent: _mainController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.1, 1.0, curve: Curves.easeOutCubic),
    ));

    // Staggered Animations for List Items
    _staggeredAnimations = List.generate(
      12,
      (index) => CurvedAnimation(
        parent: _mainController,
        curve: Interval(
          0.2 + (index * 0.05),
          1.0,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _gradientController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          _buildBackground(isDark),
          SafeArea(
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverHeader(),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverToBoxAdapter(child: _buildSearchBar()),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 20),
                      _staggeredWrapper(0, _buildSectionTitle('Appearance')),
                      _staggeredWrapper(0, _buildAppearance()),
                      const SizedBox(height: 24),
                      _staggeredWrapper(1, _buildSectionTitle('Notifications')),
                      _staggeredWrapper(1, _buildNotifications()),
                      const SizedBox(height: 24),
                      _staggeredWrapper(2, _buildSectionTitle('Security & Privacy')),
                      _staggeredWrapper(2, _buildSecurity()),
                      const SizedBox(height: 24),
                      _staggeredWrapper(3, _buildSectionTitle('Account Preferences')),
                      _staggeredWrapper(3, _buildAccount()),
                      const SizedBox(height: 24),
                      _staggeredWrapper(4, _buildSectionTitle('Storage Management')),
                      _staggeredWrapper(4, _buildStorage()),
                      const SizedBox(height: 24),
                      _staggeredWrapper(5, _buildSectionTitle('Support & Feedback')),
                      _staggeredWrapper(5, _buildSupport()),
                      const SizedBox(height: 24),
                      _staggeredWrapper(6, _buildSectionTitle('Legal & About')),
                      _staggeredWrapper(6, _buildLegal()),
                      const SizedBox(height: 40),
                      _staggeredWrapper(7, _buildAppInfo()),
                      const SizedBox(height: 24),
                      _staggeredWrapper(8, _buildLogout()),
                      const SizedBox(height: 60),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _staggeredWrapper(int index, Widget child) {
    return FadeTransition(
      opacity: _staggeredAnimations[index],
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(_staggeredAnimations[index]),
        child: child,
      ),
    );
  }

  // --- 1. PREMIUM BACKGROUND ---

  Widget _buildBackground(bool isDark) {
    return AnimatedBuilder(
      animation: _gradientController,
      builder: (context, child) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          const Color(0xFF0F0F0F),
                          const Color(0xFF1A1A1A),
                          const Color(0xFF0D1B2A),
                        ]
                      : [
                          const Color(0xFFF8FAFF),
                          const Color(0xFFE3EDFF),
                          const Color(0xFFD6E4FF),
                        ],
                ),
              ),
            ),
            // Dynamic Floating Blobs
            Positioned(
              top: -50 + (30 * _gradientController.value),
              right: -50 - (20 * _gradientController.value),
              child: _buildBlob(300, Colors.green.withOpacity(0.08)),
            ),
            Positioned(
              bottom: 100 - (40 * _gradientController.value),
              left: -80 + (20 * _gradientController.value),
              child: _buildBlob(400, Colors.blue.withOpacity(0.05)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withOpacity(0)],
        ),
      ),
    );
  }

  // --- 2. PREMIUM HEADER ---

  Widget _buildSliverHeader() {
    return SliverAppBar(
      expandedHeight: 140,
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      stretch: true,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.blurBackground, StretchMode.zoomBackground],
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Text(
          'Settings',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: -0.5,
          ),
        ),
        background: Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Alex Rivera',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    'Computer Science \u2022 Year 3',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Hero(
                tag: 'user_profile_img',
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.green, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.2),
                        blurRadius: 10,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: const CircleAvatar(
                    radius: 28,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=alex'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 3. SEARCH SETTINGS ---

  Widget _buildSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 54,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _isSearchFocused ? Colors.green.withOpacity(0.5) : Colors.transparent,
        ),
        boxShadow: _isSearchFocused
            ? [BoxShadow(color: Colors.green.withOpacity(0.1), blurRadius: 15, spreadRadius: 2)]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: TextField(
            controller: _searchController,
            onTap: () => setState(() => _isSearchFocused = true),
            onChanged: (v) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade500),
              hintText: 'Search preferences...',
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 15),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.cancel_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        FocusScope.of(context).unfocus();
                        setState(() => _isSearchFocused = false);
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  // --- 4. APPEARANCE ---

  Widget _buildAppearance() {
    return _PremiumCard(
      children: [
        _buildSettingTile(
          icon: Icons.brightness_6_outlined,
          iconColor: Colors.blue,
          title: 'Theme Mode',
          subtitle: _selectedTheme,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: _showThemePicker,
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.color_lens_outlined,
          iconColor: Colors.purple,
          title: 'Dynamic Palette',
          subtitle: 'Follow system colors',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (v) {},
            activeColor: Colors.green,
          ),
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.text_fields_rounded,
          iconColor: Colors.orange,
          title: 'Typography',
          subtitle: 'Adjust font scaling',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
      ],
    );
  }

  // --- 5. NOTIFICATION SETTINGS ---

  Widget _buildNotifications() {
    return _PremiumCard(
      children: [
        _buildSwitchTile(
          icon: Icons.notifications_active_outlined,
          iconColor: Colors.redAccent,
          title: 'Master Notifications',
          value: _pushNotifications,
          onChanged: (v) => setState(() => _pushNotifications = v),
        ),
        const _PremiumDivider(),
        _buildSwitchTile(
          icon: Icons.local_shipping_outlined,
          iconColor: Colors.green,
          title: 'Order Tracking',
          value: _orderUpdates,
          onChanged: (v) => setState(() => _orderUpdates = v),
        ),
        const _PremiumDivider(),
        _buildSwitchTile(
          icon: Icons.receipt_long_outlined,
          iconColor: Colors.blue,
          title: 'Payment Receipts',
          value: _paymentAlerts,
          onChanged: (v) => setState(() => _paymentAlerts = v),
        ),
        const _PremiumDivider(),
        _buildSwitchTile(
          icon: Icons.campaign_rounded,
          iconColor: Colors.amber,
          title: 'Campus Alerts',
          value: _campusAnnouncements,
          onChanged: (v) => setState(() => _campusAnnouncements = v),
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.volume_up_outlined,
          iconColor: Colors.indigo,
          title: 'Sound & Haptics',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
      ],
    );
  }

  // --- 6. SECURITY ---

  Widget _buildSecurity() {
    return _PremiumCard(
      children: [
        _buildSettingTile(
          icon: Icons.lock_person_outlined,
          iconColor: Colors.teal,
          title: 'Security Key',
          subtitle: 'Biometric authentication',
          trailing: Switch.adaptive(
            value: _biometricEnabled,
            onChanged: (v) => setState(() => _biometricEnabled = v),
            activeColor: Colors.green,
          ),
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.security_rounded,
          iconColor: Colors.blueGrey,
          title: '2-Step Verification',
          subtitle: _twoFactorEnabled ? 'Enabled' : 'Highly Recommended',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.password_rounded,
          iconColor: Colors.deepOrange,
          title: 'Update Password',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.privacy_tip_outlined,
          iconColor: Colors.cyan,
          title: 'Privacy Center',
          subtitle: 'Manage data visibility',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
      ],
    );
  }

  // --- 7. ACCOUNT ---

  Widget _buildAccount() {
    return _PremiumCard(
      children: [
        _buildSettingTile(
          icon: Icons.person_outline_rounded,
          iconColor: Colors.blue,
          title: 'Profile Details',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.language_rounded,
          iconColor: Colors.indigo,
          title: 'App Language',
          subtitle: _selectedLanguage,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.wallet_rounded,
          iconColor: Colors.green,
          title: 'KiotPay Wallet',
          subtitle: 'Manage cards & balance',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.history_rounded,
          iconColor: Colors.grey,
          title: 'Order History',
          onTap: () {},
        ),
      ],
    );
  }

  // --- 8. STORAGE ---

  Widget _buildStorage() {
    return _PremiumCard(
      children: [
        _buildSettingTile(
          icon: Icons.cloud_done_outlined,
          iconColor: Colors.blue,
          title: 'Cloud Sync',
          trailing: const Icon(Icons.check_circle, color: Colors.green, size: 20),
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.cleaning_services_rounded,
          iconColor: Colors.orange,
          title: 'Clear Cache',
          subtitle: 'Currently using $_cacheSize',
          trailing: TextButton(
            onPressed: () {
              setState(() => _cacheSize = "0.0 MB");
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared successfully')),
              );
            },
            child: const Text('Clear'),
          ),
        ),
      ],
    );
  }

  // --- 9. SUPPORT ---

  Widget _buildSupport() {
    return _PremiumCard(
      children: [
        _buildSettingTile(
          icon: Icons.help_center_outlined,
          iconColor: Colors.purple,
          title: 'Help Center',
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.support_agent_rounded,
          iconColor: Colors.teal,
          title: 'Contact Support',
          subtitle: '24/7 Campus Assistance',
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.feedback_outlined,
          iconColor: Colors.amber,
          title: 'Send Feedback',
          onTap: () {},
        ),
      ],
    );
  }

  // --- 10. LEGAL ---

  Widget _buildLegal() {
    return _PremiumCard(
      children: [
        _buildSettingTile(
          icon: Icons.policy_outlined,
          iconColor: Colors.blueGrey,
          title: 'Privacy Policy',
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.description_outlined,
          iconColor: Colors.blueGrey,
          title: 'Terms of Service',
          onTap: () {},
        ),
        const _PremiumDivider(),
        _buildSettingTile(
          icon: Icons.code_rounded,
          iconColor: Colors.blueGrey,
          title: 'Open Source Licenses',
          onTap: () {},
        ),
      ],
    );
  }

  // --- 11. APP INFO ---

  Widget _buildAppInfo() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const FlutterLogo(size: 32),
        ),
        const SizedBox(height: 12),
        const Text(
          'KSCOS Premium',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(
          'v2.4.0-stable \u2022 Build 1024',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          '© 2023 KIOT Smart Campus',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
        ),
      ],
    );
  }

  // --- 12. LOGOUT ---

  Widget _buildLogout() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [Colors.red.shade400, Colors.red.shade600],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _showLogoutDialog,
          borderRadius: BorderRadius.circular(20),
          child: const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout_rounded, color: Colors.white),
                SizedBox(width: 10),
                Text(
                  'Sign Out',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            )
          : null,
      trailing: trailing,
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _buildSettingTile(
      icon: icon,
      iconColor: iconColor,
      title: title,
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.green,
        activeTrackColor: Colors.green.withOpacity(0.3),
      ),
    );
  }

  // --- DIALOGS ---

  void _showThemePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _PremiumBottomSheet(
        title: 'Display Mode',
        children: [
          _buildThemeOption('Light', Icons.light_mode_rounded, Colors.orange),
          _buildThemeOption('Dark', Icons.dark_mode_rounded, Colors.indigo),
          _buildThemeOption('System', Icons.settings_suggest_rounded, Colors.teal),
        ],
      ),
    );
  }

  Widget _buildThemeOption(String title, IconData icon, Color color) {
    bool isSelected = _selectedTheme == title;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: Colors.green)
          : const Icon(Icons.circle_outlined, color: Colors.grey),
      onTap: () {
        setState(() => _selectedTheme = title);
        Navigator.pop(context);
      },
    );
  }

  void _showLogoutDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, a1, a2) => Container(),
      transitionBuilder: (context, a1, a2, child) {
        return Transform.scale(
          scale: a1.value,
          child: Opacity(
            opacity: a1.value,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: AlertDialog(
                backgroundColor: Theme.of(context).cardColor.withOpacity(0.9),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                title: const Center(
                  child: Text('Confirm Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                content: const Text(
                  'Are you sure you want to end your session? You will need to login again to access your orders.',
                  textAlign: TextAlign.center,
                ),
                actionsAlignment: MainAxisAlignment.spaceEvenly,
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600)),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// --- REUSABLE PREMIUM WIDGETS ---

class _PremiumCard extends StatelessWidget {
  final List<Widget> children;
  const _PremiumCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.55),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _PremiumDivider extends StatelessWidget {
  const _PremiumDivider();
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: 70,
      endIndent: 20,
      color: Colors.grey.withOpacity(0.15),
    );
  }
}

class _PremiumBottomSheet extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _PremiumBottomSheet({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 40)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 45,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}
