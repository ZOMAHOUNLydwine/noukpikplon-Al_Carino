import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'dart:ui';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Decorative Background Elements
          Positioned(
            top: -100,
            left: -50,
            child: _buildOrb(AppColors.primary.withValues(alpha: 0.15), 350),
          ),
          Positioned(
            bottom: -150,
            right: -50,
            child: _buildOrb(AppColors.secondaryContainer.withValues(alpha: 0.2), 400),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  
                  // Animated-like Illustration Container
                  Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          blurRadius: 50,
                          spreadRadius: 10,
                        )
                      ],
                    ),
                    child: Center(
                      child: ClipOval(
                        child: Image.network(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuDCSSUzb8fLZeL6SZ1LMKUkxx5Zz_xu20zb3jF29Ku7rNgLgjxCRixW7fv0OCBoXzWoJV__o2Q_vYpONcKhitAv9ADyoz2ui3f4qQud_tB22SC3t3f4arpikIbOB9KWZWVWdaSjhmuvUYR7FvutcrjRFe0qlc9sWYBoXrzAB4SCJ6Cxa3SJNzlf-GuRUVyJBTll7TG7Giom6hZr-57Nc4Td64cFz6-A5RKTd9J-5b4fq4l2aTwA8XSaFiUBYMvyXUrytuyyPcfHCcCz',
                          width: 180,
                          height: 180,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 64),
                  
                  // Text Section
                  const Text(
                    'Bienvenue sur',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceVariant,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Text(
                    'LingoVibe',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                      height: 1.1,
                      letterSpacing: -2,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  const Text(
                    'Apprenez une nouvelle langue avec une méthode cinétique et amusante.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Be Vietnam Pro',
                      fontSize: 16,
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Premium Button
                  _buildGetStartedButton(context),
                  
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _buildGetStartedButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushReplacementNamed(context, '/onboarding_flags'),
      child: Container(
        height: 64,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryContainer],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 25,
              offset: const Offset(0, 12),
            )
          ],
        ),
        child: const Center(
          child: Text(
            'COMMENCER',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
        ),
      ),
    );
  }
}
