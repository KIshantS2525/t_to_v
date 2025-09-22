import 'package:flutter/material.dart';
import 'home_page.dart';
import 'main.dart'; // Ensure AppColors is defined/imported

class WelcomeScreen extends StatelessWidget {
  final String username;
  const WelcomeScreen({super.key, required this.username});

  // Helper: extract just the name if email is passed
  String get displayName {
    if (username.contains('@')) {
      return username.split('@')[0];
    }
    return username;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.periwinkle, // Top: matches image top
                AppColors.softPurple, // Middle
                AppColors.offWhite,   // Bottom
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 24.0, left: 24.0, right: 24.0, bottom: 8.0),
                child: Text(
                  "Experience smart tools with complete privacy — no data stored, just seamless results.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.charcoal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/1.png',
                        fit: BoxFit.cover,
                        color: AppColors.periwinkle.withOpacity(0.15),
                        colorBlendMode: BlendMode.softLight,
                      ),
                    ),
                    Positioned(
                      bottom: 100,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Welcome',
                              style: TextStyle(
                                fontSize: 28, // Large
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepNavy,
                                shadows: [
                                  Shadow(
                                    blurRadius: 8,
                                    color: Colors.white.withOpacity(0.7),
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              displayName,
                              style: TextStyle(
                                fontSize: 26, // 2pt smaller
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepNavy,
                                letterSpacing: 1,
                                shadows: [
                                  Shadow(
                                    blurRadius: 4,
                                    color: Colors.white.withOpacity(0.5),
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.softPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomePage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Get Started',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
