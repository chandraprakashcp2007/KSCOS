import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// MARK: - AboutKscosScreen

class AboutKscosScreen extends StatefulWidget {
  const AboutKscosScreen({super.key});

  @override
  State<AboutKscosScreen> createState() => _AboutKscosScreenState();
}

class _AboutKscosScreenState extends State<AboutKscosScreen> with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _backgroundController;
  late final AnimationController _entranceController;
  late final AnimationController _glowController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _entranceController.dispose();
    _glowController.dispose();
    _scrollController.dispose();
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
            // Floating ambient glows
            Positioned(
              top: 100 + 50 * math.sin(_backgroundController.value * 2 * math.pi),
              left: -50 + 30 * math.cos(_backgroundController.value * 2 * math.pi),
              child: _AmbientGlow(color: Theme.of(context).colorScheme.primary.withOpacity(0.05)),
            ),
            Positioned(
              bottom: 100 + 50 * math.cos(_backgroundController.value * 2 * math.pi),
              right: -50 + 30 * math.sin(_backgroundController.value * 2 * math.pi),
              child: _AmbientGlow(color: Theme.of(context).colorScheme.secondary.withOpacity(0.05)),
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
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        "About Developer",
        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildFounderHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Avatar with animated glow
            Hero(
              tag: 'founder_avatar',
              child: AnimatedBuilder(
                animation: _glowController,
                builder: (context, child) {
                  return Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3 * _glowController.value),
                          blurRadius: 30 * _glowController.value,
                          spreadRadius: 10 * _glowController.value,
                        ),
                      ],
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                        width: 4,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 75,
                      backgroundColor: Colors.transparent,
                      backgroundImage: NetworkImage("https://api.dicebear.com/7.x/avataaars/png?seed=Chandra"),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // Verified Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, color: Colors.blue, size: 18),
                  SizedBox(width: 8),
                  Text(
                    "Verified Founder",
                    style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Chandra Prakash",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -0.5),
            ),
            const SizedBox(height: 4),
            Text(
              "Founder & CEO of KSCOS",
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Electronics and Computer Engineering (ECX)\nKnowledge Institute of Technology (KIOT)",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      {"title": "Startup Vision", "icon": Icons.lightbulb_outline_rounded},
      {"title": "Flutter Developer", "icon": Icons.flutter_dash_rounded},
      {"title": "25+ Premium Screens", "icon": Icons.layers_outlined},
      {"title": "Material 3 Design", "icon": Icons.palette_outlined},
      {"title": "Firebase Architecture", "icon": Icons.cloud_done_outlined},
      {"title": "AI Ready Platform", "icon": Icons.auto_awesome_outlined},
    ];

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.8,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return FadeTransition(
              opacity: _entranceController,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
                  CurvedAnimation(parent: _entranceController, curve: Interval(0.2 + (index * 0.05), 1.0)),
                ),
                child: GlassCard(
                  borderRadius: 20,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(stats[index]["icon"] as IconData, size: 24, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 8),
                        Text(
                          stats[index]["title"] as String,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          childCount: stats.length,
        ),
      ),
    );
  }

  Widget _buildTechStack() {
    final techs = [
      "Flutter", "Dart", "Firebase", "Material 3", "UI/UX", 
      "Mobile Development", "AI", "Cloud", "Clean Architecture", "Responsive Design"
    ];

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Technology Stack", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: techs.map((tech) => _TechChip(label: tech)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFounderMessage() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: GlassCard(
          borderRadius: 30,
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.format_quote_rounded, size: 40, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  "Welcome to KSCOS.",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  "KSCOS was created with a vision to transform traditional campus life into a modern digital ecosystem where students can order food, access campus services, make secure cashless payments, earn rewards, and enjoy a seamless smart campus experience.\n\nEvery screen has been designed with performance, simplicity, innovation and user experience in mind. This application represents my passion for Flutter development, startup innovation and creating technology that makes student life easier.\n\nThank you for being a part of the KSCOS journey. The best is yet to come.",
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage("https://api.dicebear.com/7.x/avataaars/png?seed=Chandra"),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Chandra Prakash", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(
                          "Founder & CEO, KSCOS",
                          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialActions() {
    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 2.2,
        ),
        delegate: SliverChildListDelegate([
          _SocialCard(icon: Icons.code_rounded, label: "GitHub", color: const Color(0xFF333333)),
          _SocialCard(icon: Icons.link_rounded, label: "LinkedIn", color: const Color(0xFF0077B5)),
          _SocialCard(icon: Icons.language_rounded, label: "Portfolio", color: const Color(0xFFE4405F)),
          _SocialCard(icon: Icons.alternate_email_rounded, label: "Email", color: const Color(0xFFDB4437)),
        ]),
      ),
    );
  }

  Widget _buildFooter() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          children: [
            Text(
              "Designed & Developed with ❤️ by",
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontSize: 12),
            ),
            const SizedBox(height: 4),
            const Text(
              "CHANDRA PRAKASH",
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Image.network(
              "https://placeholder.com/kiot_logo.png",
              height: 40,
              errorBuilder: (_, __, ___) => const Icon(Icons.school_rounded, size: 40, color: Colors.grey),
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
              _buildFounderHeader(),
              _buildStatsGrid(),
              _buildTechStack(),
              _buildFounderMessage(),
              _buildSocialActions(),
              _buildFooter(),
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
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.3),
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

class _TechChip extends StatelessWidget {
  final String label;

  const _TechChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _SocialCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SocialCard({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 20,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  final Color color;

  const _AmbientGlow({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 100,
            spreadRadius: 50,
          ),
        ],
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  final double animationValue;
  final List<_Particle> particles = List.generate(20, (index) => _Particle());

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

class _Particle {
  final double baseX = math.Random().nextDouble() * 500;
  final double baseY = math.Random().nextDouble() * 800;
  final double size = math.Random().nextDouble() * 8 + 4;
  final double speed = math.Random().nextDouble() * 0.1 + 0.05;
  final double offset = math.Random().nextDouble() * 2 * math.pi;
}
