import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/achievements_data.dart';
import '../models/player_progress.dart';
import '../theme/app_theme.dart';
import 'cartoon_car.dart';
import 'cartoon_character.dart';

/// Home screen picture: the player's own car and character driving along a
/// sunny road past hills, with maths symbols floating in the sky.
class HomeHero extends StatefulWidget {
  const HomeHero({super.key, required this.progress});

  final PlayerProgress progress;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drive = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _drive.dispose();
    super.dispose();
  }

  static const _symbols = [
    ('+', AppColors.orange, 0.03, 0.04, 900),
    ('×', AppColors.pink, 0.10, 0.36, 1000),
    ('=', AppColors.green, 0.37, 0.0, 1050),
    ('−', AppColors.blue, 0.86, 0.04, 1100),
    ('÷', AppColors.purple, 0.84, 0.36, 1200),
  ];

  @override
  Widget build(BuildContext context) {
    final p = widget.progress;
    return SizedBox(
      height: 190,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          const h = 190.0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _drive,
                  builder: (context, _) =>
                      CustomPaint(painter: _ScenePainter(_drive.value)),
                ),
              ),
              for (final s in _symbols)
                Positioned(
                  left: w * s.$3,
                  top: h * s.$4,
                  child: _SymbolBubble(symbol: s.$1, color: s.$2)
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(
                        begin: 0,
                        end: -8,
                        duration: s.$5.ms,
                        curve: Curves.easeInOut,
                      ),
                ),
              if (p.usesCar)
                Positioned(
                  left: (w - 170) / 2,
                  bottom: 20,
                  child:
                      AnimatedBuilder(
                            animation: _drive,
                            builder: (context, _) => CartoonCar(
                              color: carColors[p.carColor % carColors.length]
                                  .color,
                              shape: p.selectedCar,
                              width: 170,
                              wheelTurn: _drive.value * 12.57,
                              driver: CartoonKid(look: p.avatar, size: 46),
                            ),
                          )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .moveY(begin: 0, end: -4, duration: 300.ms),
                ),
              // No car yet: the character walks along the road on foot
              if (!p.usesCar)
                Positioned(
                  left: (w - 96) / 2,
                  bottom: 18,
                  child: AnimatedBuilder(
                    animation: _drive,
                    builder: (context, _) => Transform.translate(
                      offset: Offset(
                        0,
                        -math.sin(_drive.value * 4 * math.pi).abs() * 4,
                      ),
                      child: CartoonKid(
                        look: p.avatar,
                        size: 96,
                        walk: _drive.value * 4 * math.pi,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SymbolBubble extends StatelessWidget {
  const _SymbolBubble({required this.symbol, required this.color});
  final String symbol;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: Text(
        symbol,
        style: AppText.heading(Colors.white).copyWith(fontSize: 24, height: 1),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.t);

  /// 0..1, repeats. Moves the road marks so the car looks like it is driving.
  final double t;

  Paint _fill(Color c) => Paint()..color = c;
  Paint get _line => Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Mini birds: tiny "v" shapes that flap and drift
    const birds = [
      (0.55, 0.16, 1.0, 0.0),
      (0.68, 0.27, 0.7, 0.33),
      (0.46, 0.30, 0.55, 0.66),
    ];
    for (final b in birds) {
      final flap = math.sin((t + b.$4) * 2 * math.pi * 3); // 3 flaps per cycle
      final c = Offset(
        w * b.$1 + math.sin((t + b.$4) * 2 * math.pi) * 6,
        h * b.$2 + math.cos((t + b.$4) * 2 * math.pi) * 3,
      );
      final span = 16 * b.$3;
      final lift = (3 + 6 * flap) * b.$3;
      final bird = Path()
        ..moveTo(c.dx - span, c.dy - lift)
        ..quadraticBezierTo(
          c.dx - span * 0.4,
          c.dy - lift * 0.2 + 2 * b.$3,
          c.dx,
          c.dy,
        )
        ..quadraticBezierTo(
          c.dx + span * 0.4,
          c.dy - lift * 0.2 + 2 * b.$3,
          c.dx + span,
          c.dy - lift,
        );
      canvas.drawPath(
        bird,
        Paint()
          ..color = AppColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * b.$3 + 0.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Hills
    final back = Path()
      ..moveTo(0, h * 0.8)
      ..quadraticBezierTo(w * 0.2, h * 0.38, w * 0.45, h * 0.7)
      ..quadraticBezierTo(w * 0.7, h * 0.42, w, h * 0.66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, _fill(const Color(0xFF8EDB8A)));
    canvas.drawPath(back, _line);
    final front = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.3, h * 0.6, w * 0.6, h * 0.82)
      ..quadraticBezierTo(w * 0.85, h * 0.68, w, h * 0.84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, _fill(AppColors.green));
    canvas.drawPath(front, _line);

    // Road
    final road = RRect.fromRectAndRadius(
      Rect.fromLTWH(-6, h - 34, w + 12, 30),
      const Radius.circular(10),
    );
    canvas.drawRRect(road, _fill(const Color(0xFF5A5D75)));
    canvas.drawRRect(road, _line);

    // Moving dashes (they slide left, so the car seems to move right)
    const dash = 26.0;
    const gap = 22.0;
    const period = dash + gap;
    final dashPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var x = -period + t * period * -1; x < w + period; x += period) {
      canvas.drawLine(Offset(x, h - 19), Offset(x + dash, h - 19), dashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.t != t;
}
