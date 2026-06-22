import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 3200), () {
      if (mounted) {
        context.go('/role-select');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.kGreen,
              Color(0xFF1A5C38),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ambient design elements (leaves)
            Positioned(
              top: -50,
              right: -50,
              child: Opacity(
                opacity: 0.15,
                child: Icon(Icons.spa, size: 250, color: AppColors.kGreenLight),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Opacity(
                opacity: 0.15,
                child: Icon(Icons.eco, size: 250, color: AppColors.kGreenLight),
              ),
            ),
            
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo drop animation
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.agriculture, size: 48, color: AppColors.kGreen),
                      Icon(Icons.link, size: 36, color: AppColors.kBlue),
                    ],
                  ),
                )
                    .animate()
                    .slideY(
                      begin: -1.5,
                      end: 0.0,
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.bounceOut,
                    )
                    .scale(
                      begin: const Offset(0.7, 0.7),
                      end: const Offset(1.0, 1.0),
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOutBack,
                    ),
                const SizedBox(height: 24),

                // Title
                Text(
                  'AgriChain',
                  style: AppTextStyles.h1.copyWith(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                )
                    .animate()
                    .fadeIn(
                      delay: const Duration(milliseconds: 400),
                      duration: const Duration(milliseconds: 600),
                    ),
                const SizedBox(height: 12),

                // Subtitle / Tagline
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: Text(
                    "Connecting Bangladesh's Fields to the World",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle.copyWith(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(
                      delay: const Duration(milliseconds: 800),
                      duration: const Duration(milliseconds: 600),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
