import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:scan_app/screens/home.dart';
import 'package:scan_app/color/text_style.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'onboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // ✅ User is signed in
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen(user: user)),
        );
      } else {
        // ❌ No user found → Go to LoginScreen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => OnboardingScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCF9),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular progress with icon
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    color: const Color(0xFF14D87A),
                    strokeWidth: 4,
                  ),
                ),
                Icon(Icons.shield, size: 36, color: const Color(0xFF14D87A)),
              ],
            ),
            const SizedBox(height: 24),

            // Animated brand name text
            DefaultTextStyle(
              style: AppTextStyles.title.copyWith(
                color: const Color(0xFF0D1C14),
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
              child: AnimatedTextKit(
                isRepeatingAnimation: false,
                animatedTexts: [
                  TypewriterAnimatedText(
                    'ScanSafe.AI',
                    speed: const Duration(milliseconds: 120),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
