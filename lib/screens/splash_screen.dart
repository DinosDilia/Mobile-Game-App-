import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_car.dart';
import '../widgets/cartoon_ui.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.duration = const Duration(milliseconds: 2400)});

  /// How long the loading bar takes. Shortened in tests.
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _loading =
      AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    _loading.forward().whenComplete(_continue);
  }

  void _continue() {
    if (!mounted) return;
    final profileCreated = AppScope.of(context).progress.profileCreated;
    Navigator.of(context).pushReplacement(
      gameRoute(profileCreated ? const HomeScreen() : const ProfileScreen(firstRun: true)),
    );
  }

  @override
  void dispose() {
    _loading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SkyBackground(
        top: AppColors.sky,
        bottom: AppColors.peach,
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              CartoonCard(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                child: Column(
                  children: [
                    const Text('🧮', style: TextStyle(fontSize: 64)),
                    Text('MathQuest', style: AppText.title(AppColors.orange).copyWith(fontSize: 44)),
                    Text('Travel. Solve. Discover!', style: AppText.body()),
                  ],
                ),
              )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut)
                  .fadeIn(duration: 300.ms),
              const Spacer(),
              AnimatedBuilder(
                animation: _loading,
                builder: (context, _) {
                  final width = MediaQuery.of(context).size.width;
                  final x = (width - 170) * _loading.value;
                  return SizedBox(
                    height: 100,
                    child: Stack(
                      children: [
                        Positioned(
                          left: x,
                          bottom: 4,
                          child: CartoonCar(
                            color: AppColors.red,
                            width: 150,
                            wheelTurn: _loading.value * 40,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              Container(height: 8, margin: const EdgeInsets.symmetric(horizontal: 20), decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(4),
              )),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: AnimatedBuilder(
                  animation: _loading,
                  builder: (context, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: _loading.value,
                      minHeight: 16,
                      backgroundColor: Colors.white,
                      color: AppColors.green,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Loading...', style: AppText.small()),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
