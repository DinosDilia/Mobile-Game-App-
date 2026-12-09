import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/achievements_data.dart';
import '../data/locations_data.dart';
import '../game_logic/level_session.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_ui.dart';
import 'journey_screen.dart';
import 'level_intro.dart';

class LevelCompleteScreen extends StatefulWidget {
  const LevelCompleteScreen({super.key, required this.result, required this.newAchievements});

  final LevelResult result;
  final List<Achievement> newAchievements;

  @override
  State<LevelCompleteScreen> createState() => _LevelCompleteScreenState();
}

class _LevelCompleteScreenState extends State<LevelCompleteScreen> {
  @override
  void initState() {
    super.initState();
    AudioService.instance.play(Sfx.win);
    for (var i = 0; i < widget.result.stars; i++) {
      Future.delayed(Duration(milliseconds: 700 + i * 450), () {
        AudioService.instance.play(Sfx.star);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final location = locationById(result.locationId);
    final hasNext = result.locationId < gameLocations.length;
    final message = switch (result.stars) {
      3 => 'Amazing! You are a maths star!',
      2 => 'Well done! Almost perfect!',
      _ => 'Good try! Practise again for more stars.',
    };

    return Scaffold(
      body: SkyBackground(
        top: location.skyTop,
        bottom: AppColors.cream,
        child: Stack(
          children: [
            const _Confetti(),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  children: [
                    Text('Level complete!', style: AppText.title().copyWith(fontSize: 36))
                        .animate()
                        .scale(duration: 500.ms, curve: Curves.elasticOut),
                    Text('${location.emoji} ${location.name}', style: AppText.heading()),
                    const SizedBox(height: 18),
                    CartoonCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              final earned = i < result.stars;
                              final icon = Icon(
                                earned ? Icons.star_rounded : Icons.star_outline_rounded,
                                size: i == 1 ? 84 : 66,
                                color: earned ? AppColors.yellow : Colors.black26,
                                shadows: earned
                                    ? const [Shadow(color: AppColors.ink, offset: Offset(0, 3))]
                                    : null,
                              );
                              if (!earned) return icon;
                              return icon
                                  .animate(delay: (600 + i * 450).ms)
                                  .scale(begin: const Offset(0, 0), duration: 500.ms, curve: Curves.elasticOut)
                                  .rotate(begin: -0.2, end: 0);
                            }),
                          ),
                          const SizedBox(height: 8),
                          Text(message, style: AppText.question(), textAlign: TextAlign.center),
                          const Divider(height: 28, thickness: 2, color: AppColors.ink),
                          _Row('Correct answers', '${result.correct} / ${result.total}'),
                          _Row('Right first time', '${result.firstTry}'),
                          _Row('Points', '${result.points} / ${result.maxPoints}'),
                          _Row('Coins earned', '🪙 ${result.coins}'),
                        ],
                      ),
                    ),
                    if (widget.newAchievements.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      CartoonCard(
                        color: const Color(0xFFFFF1C2),
                        child: Column(
                          children: [
                            Text('New badges!', style: AppText.heading()),
                            const SizedBox(height: 8),
                            for (final a in widget.newAchievements)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Text(a.emoji, style: const TextStyle(fontSize: 32)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(a.title, style: AppText.body().copyWith(fontWeight: FontWeight.w700)),
                                          Text(a.description, style: AppText.small(Colors.black54)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 1600.ms).slideY(begin: 0.2),
                    ],
                    const SizedBox(height: 22),
                    if (hasNext)
                      CartoonButton(
                        label: 'Continue the journey',
                        icon: Icons.directions_car_rounded,
                        color: AppColors.green,
                        onPressed: () => Navigator.of(context).pushReplacement(
                          gameRoute(JourneyScreen(
                            from: location,
                            to: locationById(result.locationId + 1),
                          )),
                        ),
                      )
                    else
                      CartoonButton(
                        label: 'Back to home',
                        icon: Icons.home_rounded,
                        color: AppColors.green,
                        onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CartoonButton(
                            label: 'Play again',
                            icon: Icons.refresh_rounded,
                            color: AppColors.orange,
                            compact: true,
                            onPressed: () => openLevel(context, location, replace: true),
                          ),
                        ),
                        if (hasNext) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: CartoonButton(
                              label: 'Home',
                              icon: Icons.home_rounded,
                              color: AppColors.blue,
                              compact: true,
                              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.body()),
          Text(value, style: AppText.body().copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Falling emoji confetti for the celebration.
class _Confetti extends StatelessWidget {
  const _Confetti();

  static const _pieces = ['🎉', '⭐', '✨', '🎊', '🌟'];

  @override
  Widget build(BuildContext context) {
    final rng = Random(7);
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    return IgnorePointer(
      child: Stack(
        children: List.generate(16, (i) {
          final x = rng.nextDouble() * (width - 30);
          final delay = rng.nextInt(1800);
          final duration = 2600 + rng.nextInt(1800);
          return Positioned(
            left: x,
            top: -40,
            child: Text(_pieces[i % _pieces.length], style: TextStyle(fontSize: 20.0 + rng.nextInt(14)))
                .animate(delay: delay.ms)
                .moveY(begin: 0, end: height + 60, duration: duration.ms, curve: Curves.easeIn)
                .rotate(begin: 0, end: 0.6, duration: duration.ms),
          );
        }),
      ),
    );
  }
}
