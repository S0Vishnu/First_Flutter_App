import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D0D0D), Color(0xFF111111)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Frosted box
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.health_and_safety,
                      color: Colors.white,
                      size: 48,
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      "Routine Checkup",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Google Login
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                      ),
                      onPressed: () async {
                        print("GOOGLE LOGIN CLICKED");
                        final user = await AuthService().signInWithGoogle();
                        print("GOOGLE RESULT USER: $user");
                        // AuthGate will navigate
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.login, color: Colors.white),
                          SizedBox(width: 12),
                          Text("Continue with Google"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Skip Login (Guest)
                    TextButton(
                      onPressed: () async {
                        print("TRYING GUEST LOGIN");

                        try {
                          final user = await AuthService().signInAsGuest();
                          print("GUEST USER: $user");
                        } catch (e) {
                          print("GUEST LOGIN ERROR: $e");
                        }
                      },
                      child: const Text(
                        "Skip Login",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
