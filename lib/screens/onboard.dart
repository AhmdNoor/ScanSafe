// ignore_for_file: use_key_in_widget_constructors

import 'package:flutter/material.dart';
import 'package:scan_app/screens/login.dart';
import '../color/text_style.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  final List<Map<String, String>> onboardingItems = [
    {'title': 'Scan product ingredients', 'image': 'assets/Depth 2.png'},
    {'title': 'Get risk score instantly', 'image': 'assets/Depth 5.png'},
    {'title': 'Tailor your preferences', 'image': 'assets/Depth 4.png'},
    {'title': 'Make choices', 'image': 'assets/Depth 3.png'},
  ];

  @override
  void initState() {
    super.initState();

    // Opacity Animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      lowerBound: 0.2,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToLogin(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => LoginScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Widget buildCard(String title, String imagePath) {
    double imageHeight;
    if (imagePath.contains('Depth 3') || imagePath.contains('Depth 4')) {
      imageHeight = 143;
    } else {
      imageHeight = 170;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(2, 2)),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.asset(
              imagePath,
              height: imageHeight,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle.copyWith(fontSize: 13.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FCF9),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: (details) {
            if (details.delta.distance > 10) {
              _navigateToLogin(context);
            }
          },
          child: Column(
            children: [
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Welcome to ScanSafe.AI',
                  style: AppTextStyles.title.copyWith(fontSize: 24),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            buildCard(
                              onboardingItems[0]['title']!,
                              onboardingItems[0]['image']!,
                            ),
                            buildCard(
                              onboardingItems[2]['title']!,
                              onboardingItems[2]['image']!,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: [
                            const SizedBox(height: 50),
                            buildCard(
                              onboardingItems[1]['title']!,
                              onboardingItems[1]['image']!,
                            ),
                            buildCard(
                              onboardingItems[3]['title']!,
                              onboardingItems[3]['image']!,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              /// Fade In/Out Arrows (Invisibility Effect)
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  children: [
                    Text(
                      'Swipe to continue',
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) => Opacity(
                        opacity: _controller.value,
                        child: Text(
                          '>>>>>>>>',
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 16,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
