import 'package:flutter/material.dart';
import 'package:expense_tracker/core/theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Background image (fills the whole screen) ──

          // ── Main content ──
          SafeArea(
            child: Column(
              children: [
                // ── Illustration area (takes most of the screen) ──
                Expanded(child: Stack(alignment: Alignment.center)),

                // ── Bottom card with text + buttons ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                  child: Column(
                    children: [
                      // Headline
                      const Text(
                        'Spend Smarter\nSave More',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Get Started button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () {
                            // TODO: navigate to the next screen
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A9E8E),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Log in row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already Have Account? ',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF888888),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              // TODO: navigate to login screen
                            },
                            child: const Text(
                              'Log In',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF4A9E8E),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
