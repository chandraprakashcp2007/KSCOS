import 'package:flutter/material.dart';

class AnimatedLoginButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const AnimatedLoginButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.greenAccent,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 10,
          shadowColor: Colors.greenAccent.withValues(alpha: 0.3),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: isLoading
              ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    ),
                    SizedBox(width: 15),
                    Text("Checking ID...", style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                )
              : const Text(
                  "LOGIN",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2),
                ),
        ),
      ),
    );
  }
}
