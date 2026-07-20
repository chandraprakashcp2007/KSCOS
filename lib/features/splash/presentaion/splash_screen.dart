import 'package:kscos/app/route_names.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glassmorphism/glassmorphism.dart';


/// A premium, production-level Splash Screen for KSCOS.
/// 
/// This screen handles brand introduction, application initialization,
/// and authentication checking with high-end animations and glassmorphism.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  // Animation Controllers
  late AnimationController _mainController;
  late AnimationController _backgroundController;
  late AnimationController _loadingController;
  
  // Animations
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _textSlideAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _letterSpacingAnimation;
  late Animation<Alignment> _gradientAlignmentAnimation;

  // State variables
  String _initializationMessage = "Initializing systems...";
  final List<Particle> _particles = List.generate(15, (index) => Particle());

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startInitialization();
  }

  void _setupAnimations() {
    // Main entrance animations (0-3 seconds)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // Logo: 0-2 seconds
    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // Text: 1-3 seconds
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeIn),
      ),
    );

    _textSlideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack),
      ),
    );

    _letterSpacingAnimation = Tween<double>(begin: 10.0, end: 4.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.9, curve: Curves.easeOutCubic),
      ),
    );

    // Background dynamic movement (Continuous)
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _gradientAlignmentAnimation = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: AlignmentTween(begin: Alignment.topLeft, end: Alignment.bottomRight),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(begin: Alignment.bottomRight, end: Alignment.topRight),
        weight: 1,
      ),
    ]).animate(_backgroundController);

    // Loading dots / indicator (Continuous)
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _backgroundController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  Future<void> _startInitialization() async {
    // Simulate high-end app initialization
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _initializationMessage = "Connecting to campus servers...");
    
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) setState(() => _initializationMessage = "Optimizing your experience...");

    await Future.delayed(const Duration(milliseconds: 1200));
    _checkAuthentication();
  }

  /// Checks Firebase authentication and handles role-based navigation.
  Future<void> _checkAuthentication() async {
    // Preparation for Future integration:
    // Firebase initialization, Remote config, etc. should be called before this.
    
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (user != null) {
      // In a real application, you would fetch the user's role from Firestore here.
      // Example: 
      // final userData = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      // final role = userData.data()?['role'];
      
      // Placeholder logic for role-based navigation:
      _navigateToRoute(RouteNames.home); // General home or role-specific home
    } else {
      _navigateToRoute(RouteNames.login);
    }
  }

  void _navigateToRoute(String routeName) {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          _buildParticles(),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                  _buildLogo(),
                  const SizedBox(height: 40),
                  _buildTitle(),
                  const Spacer(flex: 2),
                  _buildLoading(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: _gradientAlignmentAnimation.value,
              end: Alignment.center,
              colors: [
                const Color(0xFF0F172A), // Dark Slate
                const Color(0xFF1E293B), // Deep Blue
                const Color(0xFF334155), // Lighter Slate
                const Color(0xFF0F172A),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(particles: _particles, time: _backgroundController.value),
          size: Size.infinite,
        );
      },
    );
  }

  Widget _buildLogo() {
    return FadeTransition(
      opacity: _logoFadeAnimation,
      child: ScaleTransition(
        scale: _logoScaleAnimation,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.blueAccent.withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Hero(
            tag: 'app_logo',
            child: GlassmorphicContainer(
              width: 140,
              height: 140,
              borderRadius: 70,
              blur: 15,
              alignment: Alignment.center,
              border: 2,
              linearGradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.1),
                  Colors.white.withValues(alpha: 0.05),
                ],
              ),
              borderGradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.5),
                  Colors.blueAccent.withValues(alpha: 0.5),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(70),
                child: Image.asset(
                  'assets/images/kscos_logo.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Beautiful Placeholder if asset doesn't exist
                    return Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade400, Colors.purple.shade400],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                        size: 50,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, child) {
        return Opacity(
          opacity: _textFadeAnimation.value,
          child: Transform.translate(
            offset: Offset(0, _textSlideAnimation.value),
            child: Column(
              children: [
                Text(
                  "KSCOS",
                  style: GoogleFonts.poppins(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: _letterSpacingAnimation.value,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "KIOT Smart Campus Ordering System",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white70,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoading() {
    return FadeTransition(
      opacity: _textFadeAnimation,
      child: Column(
        children: [
          SizedBox(
            width: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _loadingController,
                  builder: (context, child) {
                    final delay = index * 0.2;
                    final value = math.sin((_loadingController.value * 2 * math.pi) + (delay * 2 * math.pi));
                    return Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withValues(alpha: 0.5 + (value * 0.5)),
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _initializationMessage,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white54,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper class for floating particles
class Particle {
  late double x;
  late double y;
  late double size;
  late double speed;
  late double theta;

  Particle() {
    _reset();
  }

  void _reset() {
    x = math.Random().nextDouble();
    y = math.Random().nextDouble();
    size = math.Random().nextDouble() * 3 + 1;
    speed = math.Random().nextDouble() * 0.002 + 0.001;
    theta = math.Random().nextDouble() * 2 * math.pi;
  }

  void update() {
    x += math.cos(theta) * speed;
    y += math.sin(theta) * speed;
    if (x < 0 || x > 1 || y < 0 || y > 1) {
      _reset();
    }
  }
}

/// Custom Painter for the floating particles effect
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double time;

  ParticlePainter({required this.particles, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.15);
    for (var particle in particles) {
      particle.update();
      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}
