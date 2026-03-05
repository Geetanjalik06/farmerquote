import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../domain/providers/language_provider.dart';
import '../../../app/theme.dart';
import '../auth/login_screen.dart';
import '../dashboard/dashboard_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  static const routeName = 'splash';
  static const routePath = '/';

  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      final isLoggedIn = FirebaseAuth.instance.currentUser != null;
      if (!mounted) return;
      context
          .go(isLoggedIn ? DashboardScreen.routePath : LoginScreen.routePath);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 40,
                left: -60,
                child: Container(
                  height: 180,
                  width: 180,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: 60,
                right: -80,
                child: Container(
                  height: 220,
                  width: 220,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Language toggle top right
              Positioned(
                top: 12,
                right: 16,
                child: GestureDetector(
                  onTap: () => ref.read(languageProvider.notifier).toggle(),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: Text(
                      lang == AppLanguage.english ? 'తె' : 'EN',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                        ),
                        child: const Text('🌾', style: TextStyle(fontSize: 44)),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        lang == AppLanguage.english
                            ? 'Fresh from\nthe Field'
                            : 'పొలం నుండి\nతాజాగా',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.heroTitle,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lang == AppLanguage.english
                            ? 'Sell directly to buyers at fair market prices.'
                            : 'న్యాయమైన మార్కెట్ ధరలకు నేరుగా కొనుగోలుదారులకు అమ్మండి.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const _Dots(),
                    ],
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

class _Dots extends StatefulWidget {
  const _Dots();

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (t + (i * 0.18)) % 1.0;
            final s = 0.7 + (0.6 * (1 - (phase - 0.5).abs() * 2)).clamp(0, 1);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              height: 10,
              width: 10,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.65 + (0.2 * s)),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
