import 'dart:ui';

import 'package:flutter/material.dart';

import 'custom_text_field.dart';
import 'animated_login_button.dart';

class GlassLoginCard extends StatelessWidget {
  final TextEditingController regController;
  final TextEditingController passController;
  final VoidCallback onLogin;
  final bool isLoading;

  const GlassLoginCard({
    super.key,
    required this.regController,
    required this.passController,
    required this.onLogin,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 20,
          sigmaY: 20,
        ),
        child: Container(
          width: double.infinity,
          height: 480,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF2E8B57).withValues(alpha: 0.85),
                const Color(0xFF43A047).withValues(alpha: 0.75),
                const Color(0xFF66BB6A).withValues(alpha: 0.65),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withValues(alpha: 0.25),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 5),

              const Icon(
                Icons.account_circle,
                color: Colors.white,
                size: 60,
              ),

              const SizedBox(height: 12),

              const Text(
                "Student Login",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                "KSCOS Smart Campus",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 25),

              CustomTextField(
                controller: regController,
                hint: "Register Number",
                icon: Icons.badge_outlined,
              ),

              const SizedBox(height: 18),

              CustomTextField(
                controller: passController,
                hint: "Password",
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    "Forgot Password?",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              AnimatedLoginButton(
                onPressed: onLogin,
                isLoading: isLoading,
              ),

              const SizedBox(height: 25),

              const Divider(
                color: Colors.white24,
              ),

              const SizedBox(height: 15),

              const Text(
                "Quick Login",
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _biometricIcon(
                    Icons.fingerprint,
                    "Fingerprint",
                  ),
                  _biometricIcon(
                    Icons.face,
                    "Face ID",
                  ),
                  _biometricIcon(
                    Icons.qr_code_scanner,
                    "QR Login",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _biometricIcon(
      IconData icon,
      String label,
      ) {
    return Tooltip(
      message: "$label Coming Soon",
      child: Opacity(
        opacity: 0.8,
        child: Column(
          children: [
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}