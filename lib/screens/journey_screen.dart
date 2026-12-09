import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/achievements_data.dart';
import '../game_logic/quick_challenge.dart';
import '../models/game_location.dart';
import '../services/app_scope.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_car.dart';
import '../widgets/cartoon_character.dart';
import '../widgets/cartoon_ui.dart';
import 'level_intro.dart';

/// The between-level activity: a cartoon car drives to the next destination.
/// Tap coins on the way for bonus coins. At the end the destination unlocks
/// and an optional quick challenge is offered.
class JourneyScreen extends StatefulWidget {
  const JourneyScreen({
    super.key,
    required this.from,
    required this.to,
    this.duration = const Duration(seconds: 6),
  });

  final GameLocation from;
  final GameLocation to;
  final Duration duration;

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _drive = AnimationController(vsync: this, duration: widget.duration);

  /// Where each coin sits along the road (0..1) and how high above it.
  static const _coinPositions = [0.2, 0.34, 0.48, 0.62, 0.76];
  static const _coinHeights = [150.0, 195.0, 150.0, 195.0, 150.0];

  final Set<int> _tapped = {};
  bool _arrived = false;
  bool _challengeWon = false;
  int _coinsEarned = 0;

  @override
  void initState() {
    super.initState();
    _drive.addStatusListener((status) {
      if (status == AnimationStatus.completed) _arrive();
    });
    _drive.forward();
  }

  @override
  void dispose() {
    _drive.dispose();
    super.dispose();
  }

  void _arrive() {
    if (_arrived || !mounted) return;
    // Tapped coins are worth 2; coins the car drove past are worth 1.
    final tappedCoins = _tapped.length;
    final passedCoins = _coinPositions.length - tappedCoins;
    _coinsEarned = tappedCoins * 2 + passedCoins;
    AppScope.of(context).service.addCoins(_coinsEarned);
    AudioService.instance.play(Sfx.star);
    setState(() => _arrived = true);
  }

  void _skip() {
    _drive.stop();
    _drive.value = 1;
    _arrive();
  }

  Future<void> _quickChallenge() async {
    final won = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _QuickChallengeSheet(challenge: QuickChallenge.generate()),
    );
    if (won == true && mounted) {
      final service = AppScope.of(context).service;
      final earned = service.recordQuickChallengeWin();
      AudioService.instance.play(Sfx.coin);
      setState(() => _challengeWon = true);
      _showBadgeSnack(earned);
    }
  }

  void _showBadgeSnack(List<Achievement> earned) {
    if (earned.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('New badge: ${earned.first.emoji} ${earned.first.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final carColor = carStyles[progress.selectedCar % carStyles.length].color;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SkyBackground(
        top: widget.from.skyTop,
        bottom: widget.to.skyTop,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _arrived ? 'You made it!' : 'Travelling to ${widget.to.name}...',
                        style: AppText.heading(),
                      ),
                    ),
                    StatChip(emoji: '🪙', value: '${progress.coins}'),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: _drive,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform(_drive.value);
                    const carWidth = 150.0;
                    final carX = -carWidth + (width + carWidth - 40) * t;
                    return Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        // Rolling hills for a sense of movement
                        Positioned(
                          left: -((_drive.value * 220) % 220),
                          right: -220,
                          bottom: 110,
                          height: 120,
                          child: const CustomPaint(painter: _HillsPainter()),
                        ),
                        // Road
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 120,
                          child: CustomPaint(painter: _RoadPainter(_drive.value)),
                        ),
                        // Destination signpost
                        Positioned(
                          right: 8,
                          bottom: 112,
                          child: Column(
                            children: [
                              Text(widget.to.emoji, style: const TextStyle(fontSize: 54)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.ink, width: 2),
                                ),
                                child: Text(widget.to.name, style: AppText.small()),
                              ),
                            ],
                          ),
                        ),
                        // Coins
                        for (var i = 0; i < _coinPositions.length; i++)
                          if (!_tapped.contains(i) && carX + carWidth * 0.5 < _coinPositions[i] * width)
                            Positioned(
                              left: _coinPositions[i] * width - 26,
                              bottom: _coinHeights[i],
                              child: _CoinButton(
                                key: Key('coin_$i'),
                                onTap: () {
                                  AudioService.instance.play(Sfx.coin);
                                  setState(() => _tapped.add(i));
                                },
                              ),
                            ),
                        // Car with a driver
                        Positioned(
                          left: carX,
                          bottom: 36,
                          child: CartoonCar(
                            color: carColor,
                            width: carWidth,
                            wheelTurn: _drive.value * 60,
                            driver: CartoonKid(look: progress.avatar, size: 46),
                          ),
                        ),
                        if (!_arrived)
                          Positioned(
                            top: 10,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Text('Tap the coins! 🪙', style: AppText.body())
                                  .animate(onPlay: (c) => c.repeat(reverse: true))
                                  .fade(begin: 0.5, end: 1, duration: 700.ms),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              if (_arrived) _arrivalCard() else _skipBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skipBar() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: CartoonButton(
          label: 'Skip',
          icon: Icons.fast_forward_rounded,
          color: Colors.white,
          textColor: AppColors.ink,
          compact: true,
          onPressed: _skip,
        ),
      );

  Widget _arrivalCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: CartoonCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🔓 New destination unlocked!', style: AppText.small().copyWith(fontWeight: FontWeight.w700)),
            Text('${widget.to.emoji} ${widget.to.name}', style: AppText.title().copyWith(fontSize: 28)),
            const SizedBox(height: 4),
            Text('Coins collected on the road: 🪙 $_coinsEarned', style: AppText.body()),
            const SizedBox(height: 12),
            CartoonButton(
              label: 'Start Level ${widget.to.id}',
              icon: Icons.play_arrow_rounded,
              color: AppColors.green,
              onPressed: () => openLevel(context, widget.to, replace: true),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CartoonButton(
                    label: _challengeWon ? 'Done! ✓' : 'Quick challenge +5🪙',
                    color: AppColors.purple,
                    compact: true,
                    onPressed: _challengeWon ? null : _quickChallenge,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CartoonButton(
                    label: 'Back',
                    color: AppColors.blue,
                    compact: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ).animate().slideY(begin: 0.4, duration: 400.ms, curve: Curves.easeOutBack).fadeIn(),
    );
  }
}

class _CoinButton extends StatelessWidget {
  const _CoinButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.yellow,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: 3),
          ),
          child: Text('RM', style: AppText.small().copyWith(fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -8, duration: 600.ms),
    );
  }
}

class _QuickChallengeSheet extends StatefulWidget {
  const _QuickChallengeSheet({required this.challenge});
  final QuickChallenge challenge;

  @override
  State<_QuickChallengeSheet> createState() => _QuickChallengeSheetState();
}

class _QuickChallengeSheetState extends State<_QuickChallengeSheet> {
  final Set<String> _wrong = {};

  @override
  Widget build(BuildContext context) {
    final c = widget.challenge;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: CartoonCard(
          color: const Color(0xFFEDE7FF),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('⚡ Quick challenge', style: AppText.heading()),
              const SizedBox(height: 10),
              Text(c.prompt, style: AppText.question(), textAlign: TextAlign.center),
              if (c.visual.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(c.visual, style: AppText.title(), textAlign: TextAlign.center),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final option in c.options)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: GestureDetector(
                        key: Key('quick_$option'),
                        onTap: _wrong.contains(option)
                            ? null
                            : () {
                                if (option == c.answer) {
                                  Navigator.pop(context, true);
                                } else {
                                  AudioService.instance.play(Sfx.wrong);
                                  setState(() => _wrong.add(option));
                                }
                              },
                        child: Container(
                          width: 84,
                          height: 70,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _wrong.contains(option) ? Colors.grey.shade300 : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.ink, width: 3),
                            boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, 4))],
                          ),
                          child: Text(option, style: AppText.title()),
                        ),
                      ),
                    ),
                ],
              ),
              if (_wrong.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('Not quite, try another one!', style: AppText.body()),
              ],
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Skip', style: AppText.body(Colors.black54)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF8EDB8B);
    final outline = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final path = Path()..moveTo(0, size.height);
    const step = 220.0;
    for (var x = 0.0; x < size.width; x += step) {
      path.quadraticBezierTo(x + step / 2, size.height * 0.1, x + step, size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawPath(path, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF6B6F85),
    );
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, 0),
      Paint()
        ..color = AppColors.ink
        ..strokeWidth = 6,
    );
    final dash = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final offset = -(progress * 400) % 70;
    for (var x = offset; x < size.width; x += 70) {
      canvas.drawLine(Offset(x, size.height * 0.62), Offset(x + 36, size.height * 0.62), dash);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) => oldDelegate.progress != progress;
}
