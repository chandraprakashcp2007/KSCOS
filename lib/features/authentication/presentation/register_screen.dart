import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

/// KSCOS (KIOT Smart Campus Ordering System)
/// Premium Register Screen
/// Features: Staggered Animations, Glassmorphism, Form Validation, Success Transitions
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _regNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // State Variables
  String? _selectedDepartment;
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final List<String> _departments = [
    'Electronics and Communication Engineering',
    'Computer Science Engineering',
    'Information Technology',
    'Electrical Engineering',
    'Mechanical Engineering',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _regNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Registration Logic Structure
  Future<void> _registerUser() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    try {
      // Mock data for future Firebase Authentication and Firestore logic
      final userData = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'registerNumber': _regNumberController.text.trim(),
        'department': _selectedDepartment,
        'role': 'Student',
        'createdAt': DateTime.now().toIso8601String(),
      };

      // TODO: Firebase Integration
      // UserCredential user = await _auth.createUserWithEmailAndPassword(...)
      // await _firestore.collection('users').doc(user.user.uid).set(userData)

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _isLoading = false;
        _isSuccess = true;
      });

      // Wait for success animation before navigation
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        // Navigator.pushReplacementNamed(context, '/verification');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar(e.toString());
    }
  }

  bool _validateForm() {
    if (!_formKey.currentState!.validate()) return false;
    if (_selectedDepartment == null) {
      _showErrorSnackBar("Please select your department");
      return false;
    }
    return true;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    _buildLogoSection(),
                    const SizedBox(height: 30),
                    _buildRegisterCard(),
                    const SizedBox(height: 24),
                    _buildLoginRedirect(),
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

  /// Animated Background with Modern Glass Layers
  Widget _buildBackground() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF0F2027),
                Color(0xFF203A43),
                Color(0xFF2C5364),
              ],
            ),
          ),
        ),
        // Abstract Floating Shapes
        Positioned(
          top: 50,
          left: -30,
          child: _buildFloatingShape(180, Colors.greenAccent.withValues(alpha: 0.1)),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(begin: 0, end: 30, duration: 3.seconds),
        
        Positioned(
          bottom: 150,
          right: -50,
          child: _buildFloatingShape(220, Colors.blueAccent.withValues(alpha: 0.15)),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
            .moveX(begin: 0, end: 40, duration: 4.seconds),
      ],
    );
  }

  Widget _buildFloatingShape(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 60,
            spreadRadius: 20,
          )
        ],
      ),
    );
  }

  /// KSCOS Logo and Header Section
  Widget _buildLogoSection() {
    return Column(
      children: [
        Hero(
          tag: 'app_logo',
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Icon(Icons.security_rounded, size: 50, color: Colors.greenAccent),
          ),
        )
            .animate()
            .scale(duration: 600.ms, curve: Curves.easeOutBack)
            .fadeIn(),
        const SizedBox(height: 16),
        Text(
          "KSCOS",
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 3,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
        const SizedBox(height: 4),
        Text(
          "Create your smart campus account",
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.white60,
            letterSpacing: 0.5,
          ),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  /// Premium Glassmorphism Register Card
  Widget _buildRegisterCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            children: [
              _buildNameField().animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildEmailField().animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildRegisterNumberField().animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildDepartmentDropdown().animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildPasswordField().animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),
              const SizedBox(height: 16),
              _buildConfirmPasswordField().animate().fadeIn(delay: 600.ms).slideX(begin: -0.1),
              const SizedBox(height: 30),
              _buildRegisterButton().animate().fadeIn(delay: 700.ms).scale(begin: const Offset(0.9, 0.9)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return _buildTextField(
      controller: _nameController,
      label: "Full Name",
      icon: Icons.person_outline_rounded,
      validator: (v) => v!.isEmpty ? "Enter your name" : null,
    );
  }

  Widget _buildEmailField() {
    return _buildTextField(
      controller: _emailController,
      label: "KIOT Email",
      icon: Icons.email_outlined,
      keyboardType: TextInputType.emailAddress,
      validator: (v) {
        if (v == null || v.isEmpty) return "Enter email";
        if (!v.contains('@kiot.ac.in') && !v.contains('@gmail.com')) {
          return "Use valid college email";
        }
        return null;
      },
    );
  }

  Widget _buildRegisterNumberField() {
    return _buildTextField(
      controller: _regNumberController,
      label: "Register Number",
      icon: Icons.badge_outlined,
      keyboardType: TextInputType.number,
      validator: (v) => v!.length < 6 ? "Enter valid ID" : null,
    );
  }

  Widget _buildDepartmentDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedDepartment,
          hint: const Text("Select Department", style: TextStyle(color: Colors.white60, fontSize: 14)),
          dropdownColor: const Color(0xFF203A43),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.greenAccent),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          items: _departments.map((String dept) {
            return DropdownMenuItem<String>(
              value: dept,
              child: Text(dept, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedDepartment = value),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration("Password", Icons.lock_outline_rounded).copyWith(
        suffixIcon: IconButton(
          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.white60, size: 20),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
      validator: (v) => v!.length < 6 ? "Minimum 6 characters" : null,
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration("Confirm Password", Icons.verified_user_outlined).copyWith(
        suffixIcon: IconButton(
          icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility, color: Colors.white60, size: 20),
          onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
        ),
      ),
      validator: (v) => v != _passwordController.text ? "Passwords do not match" : null,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration(label, icon),
      validator: validator,
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.greenAccent, size: 20),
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
    );
  }

  /// Premium Animated Register Button
  Widget _buildRegisterButton() {
    return InkWell(
      onTap: _isLoading || _isSuccess ? null : _registerUser,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        height: 60,
        width: _isLoading ? 60 : double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_isLoading ? 30 : 16),
          gradient: const LinearGradient(
            colors: [Color(0xFF00B09B), Color(0xFF96C93D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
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
            duration: const Duration(milliseconds: 300),
            child: _isLoading
                ? const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : _isSuccess
                    ? const Icon(Icons.check_circle_rounded, color: Colors.white, size: 32)
                    : Text(
                        "CREATE ACCOUNT",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
          ),
        ),
      ),
    );
  }

  /// Login Redirect Footer
  Widget _buildLoginRedirect() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Already have an account?",
          style: TextStyle(color: Colors.white70),
        ),
        TextButton(
          onPressed: () {
            // Navigator.pop(context);
          },
          child: const Text(
            "Login Now",
            style: TextStyle(
              color: Colors.greenAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 900.ms);
  }
}
