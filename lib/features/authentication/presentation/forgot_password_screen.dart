import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

/// KSCOS (KIOT Smart Campus Ordering System)
/// Premium Forgot Password Screen
/// Features: Glassmorphism, Animated Transitions, Secure Recovery Flow
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _showError = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// Password Reset Logic Structure
  Future<void> _sendResetEmail() async {
    if (!_validateEmail()) {
      setState(() => _showError = true);
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() => _showError = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // TODO: Firebase Integration
      // await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailController.text.trim());

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _isLoading = false;
        _isSuccess = true;
      });

      // Show success dialog
      _showSuccessDialog();

    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar(e.toString());
    }
  }

  bool _validateEmail() {
    return _formKey.currentState!.validate();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildSuccessDialog(),
    );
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
                  children: [
                    const SizedBox(height: 60),
                    _buildLogoSection(),
                    const SizedBox(height: 50),
                    _buildRecoveryCard(),
                    const SizedBox(height: 30),
                    _buildLoginNavigation(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Animated Background with Modern Moving Light Effects
  Widget _buildBackground() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomRight,
              end: Alignment.topLeft,
              colors: [
                Color(0xFF0F2027),
                Color(0xFF203A43),
                Color(0xFF2C5364),
              ],
            ),
          ),
        ),
        // Smooth Moving Light Elements
        Positioned(
          top: 100,
          right: -40,
          child: _buildBlurCircle(150, Colors.orangeAccent.withValues(alpha: 0.1)),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(begin: 0, end: 40, duration: 4.seconds),
        
        Positioned(
          bottom: 100,
          left: -30,
          child: _buildBlurCircle(200, Colors.greenAccent.withValues(alpha: 0.1)),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
            .moveX(begin: 0, end: 50, duration: 5.seconds),
      ],
    );
  }

  Widget _buildBlurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 80,
            spreadRadius: 20,
          )
        ],
      ),
    );
  }

  /// KSCOS Branding and Header Section
  Widget _buildLogoSection() {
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
            child: const Icon(Icons.lock_reset_rounded, size: 60, color: Colors.greenAccent),
          ),
        )
            .animate()
            .scale(duration: 800.ms, curve: Curves.easeOutBack)
            .fadeIn(),
        const SizedBox(height: 24),
        Text(
          "Forgot Password?",
          style: GoogleFonts.poppins(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "Don't worry, we will help you recover your account",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white60,
              height: 1.5,
            ),
          ),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  /// Premium Recovery Glass Card
  Widget _buildRecoveryCard() {
    return _buildErrorAnimation(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              children: [
                _buildEmailField(),
                const SizedBox(height: 32),
                _buildResetButton(),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(begin: 0.1, curve: Curves.easeOut).fadeIn(delay: 500.ms);
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      style: const TextStyle(color: Colors.white),
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: "KIOT Email Address",
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: const Icon(Icons.email_outlined, color: Colors.greenAccent, size: 22),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.greenAccent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return "Email is required";
        if (!v.contains('@') || !v.contains('.')) return "Enter a valid email";
        if (!v.contains('kiot.ac.in') && !v.contains('gmail.com')) {
          return "Please use college email";
        }
        return null;
      },
    );
  }

  /// Premium Animated Reset Button
  Widget _buildResetButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _sendResetEmail,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 60,
        width: _isLoading ? 60 : double.infinity,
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
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    "SEND RESET LINK",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
          ),
        ),
      ),
    ).animate(target: _isLoading ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(0.96, 0.96));
  }

  /// Success Dialog with Celebration Animation
  Widget _buildSuccessDialog() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: AlertDialog(
        backgroundColor: const Color(0xFF1B2D36).withValues(alpha: 0.9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.greenAccent, width: 1.5),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.greenAccent.withValues(alpha: 0.1),
              ),
              child: const Icon(Icons.mark_email_read_rounded, size: 60, color: Colors.greenAccent),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 24),
            Text(
              "Email Sent!",
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "A password reset link has been sent to your email address. Please check your inbox and spam folder.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to Login
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                child: const Text("BACK TO LOGIN", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }

  /// Shake Animation for Validation Errors
  Widget _buildErrorAnimation({required Widget child}) {
    if (!_showError) return child;
    return child.animate().shake(duration: 500.ms, hz: 4);
  }

  /// Navigation back to Login
  Widget _buildLoginNavigation() {
    return TextButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back_rounded, color: Colors.greenAccent, size: 18),
      label: const Text(
        "Back to Login",
        style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ).animate().fadeIn(delay: 800.ms);
  }
}
