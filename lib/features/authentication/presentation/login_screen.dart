import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kscos/app/route_names.dart';

/// KSCOS (KIOT Smart Campus Ordering System)
/// Premium Login Screen
/// Features: Glassmorphism, Animated Background, Role-based Navigation Structure
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Main Authentication Logic Structure
  Future<void> _loginUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Integrate Firebase Authentication
      // await FirebaseAuth.instance.signInWithEmailAndPassword(...)
      
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _isLoading = false;
        _isSuccess = true;
      });

      // Wait for success animation
      await Future.delayed(const Duration(milliseconds: 800));

      // TODO: Fetch user role from Firestore
      // For demonstration, we use a mock role
      _handleRoleBasedNavigation("student");

    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Authentication Failed: ${e.toString()}"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _handleRoleBasedNavigation(String role) {
    if (!mounted) return;
    switch (role) {
      case "student":
        Navigator.pushReplacementNamed(context, RouteNames.home);
        break;
      case "shop_owner":
        Navigator.pushReplacementNamed(context, RouteNames.shopOwnerDashboard);
        break;
      case "admin":
        Navigator.pushReplacementNamed(context, RouteNames.adminDashboard);
        break;
      default:
        Navigator.pushReplacementNamed(context, RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    _buildLogo(),
                    const SizedBox(height: 40),
                    _buildLoginCard(),
                    const SizedBox(height: 24),
                    _buildFooterActions(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Animated Gradient Background with Floating Shapes
  Widget _buildBackground() {
    return Stack(
      children: [
        // Base Gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0F2027),
                Color(0xFF203A43),
                Color(0xFF2C5364),
              ],
            ),
          ),
        ),
        // Floating Animated Shape 1
        Positioned(
          top: -100,
          right: -50,
          child: _buildBlurShape(200, Colors.greenAccent.withValues(alpha: 0.2)),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: 50, duration: 4.seconds, curve: Curves.easeInOut),
        
        // Floating Animated Shape 2
        Positioned(
          bottom: 100,
          left: -80,
          child: _buildBlurShape(250, Colors.blueAccent.withValues(alpha: 0.15)),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
          .moveX(begin: 0, end: 60, duration: 5.seconds, curve: Curves.easeInOut),
      ],
    );
  }

  Widget _buildBlurShape(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  /// KSCOS Logo and Header Section
  Widget _buildLogo() {
    return Column(
      children: [
        Hero(
          tag: 'app_logo',
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Icon(Icons.bolt_rounded, size: 60, color: Colors.greenAccent),
          ),
        )
            .animate()
            .scale(duration: 800.ms, curve: Curves.elasticOut)
            .fadeIn(duration: 600.ms),
        const SizedBox(height: 20),
        Text(
          "KSCOS",
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ).animate().slideY(begin: 0.3, duration: 500.ms).fadeIn(),
        Text(
          "KIOT Smart Campus Ordering System",
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.white70,
            letterSpacing: 1,
          ),
        ).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 12),
        Text(
          "Welcome back, campus explorer",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.greenAccent,
          ),
        ).animate().fadeIn(delay: 600.ms).shimmer(duration: 2.seconds),
      ],
    );
  }

  /// Premium Glassmorphism Login Card
  Widget _buildLoginCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Column(
            children: [
              _buildEmailField(),
              const SizedBox(height: 20),
              _buildPasswordField(),
              const SizedBox(height: 12),
              _buildRememberMeAndForgot(),
              const SizedBox(height: 24),
              _buildLoginButton(),
            ],
          ),
        ),
      ),
    ).animate().slideY(begin: 0.1, curve: Curves.easeOut).fadeIn();
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.alternate_email_rounded, color: Colors.greenAccent),
        labelText: "College Email / Student ID",
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.greenAccent, width: 2),
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return "Please enter your ID";
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock_outline_rounded, color: Colors.greenAccent),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.white60,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        labelText: "Password",
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.greenAccent, width: 2),
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
      ),
      validator: (value) {
        if (value == null || value.length < 6) return "Password too short";
        return null;
      },
    );
  }

  Widget _buildRememberMeAndForgot() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Theme(
              data: ThemeData(unselectedWidgetColor: Colors.white54),
              child: Checkbox(
                value: _rememberMe,
                activeColor: Colors.greenAccent,
                checkColor: Colors.black,
                onChanged: (val) => setState(() => _rememberMe = val!),
              ),
            ),
            const Text("Remember me", style: TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, RouteNames.forgotPassword),
          child: const Text(
            "Forgot Password?",
            style: TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  /// Premium Animated Login Button
  Widget _buildLoginButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _loginUser,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 55,
        width: _isLoading ? 55 : double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_isLoading ? 30 : 16),
          gradient: const LinearGradient(
            colors: [Color(0xFF00B09B), Color(0xFF96C93D)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.greenAccent.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : _isSuccess
                    ? const Icon(Icons.check_circle_outline, color: Colors.white, size: 28)
                    : Text(
                        "LOGIN",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
          ),
        ),
      ),
    ).animate(target: _isLoading ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(0.95, 0.95));
  }

  /// Registration and Secondary Actions
  Widget _buildFooterActions() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("New to KSCOS?", style: TextStyle(color: Colors.white70)),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, RouteNames.register),
              child: const Text(
                "Create new account",
                style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialIcon(Icons.g_mobiledata_rounded),
            const SizedBox(width: 20),
            _buildSocialIcon(Icons.apple_rounded),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Icon(icon, color: Colors.white70, size: 30),
    );
  }
}
