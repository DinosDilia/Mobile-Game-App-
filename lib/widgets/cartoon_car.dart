import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A side-view cartoon car. [wheelTurn] (radians) spins the wheels.
class CartoonCar extends StatelessWidget {
  const CartoonCar({super.key, required this.color, this.width = 150, this.wheelTurn = 0, this.driver});

  final Color color;
  final double width;
  final double wheelTurn;
  final Widget? driver;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.62,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (driver != null)
            Positioned(
              left: width * 0.36,
              top: -width * 0.02,
              child: SizedBox(width: width * 0.3, height: width * 0.3, child: driver),
            ),
          Positioned.fill(child: CustomPaint(painter: _CarPainter(color, wheelTurn))),
        ],
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  _CarPainter(this.color, this.turn);
  final Color color;
  final double turn;

  Paint _fill(Color c) => Paint()..color = c;
  Paint get _line => Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cabin
    final cabin = Path()
      ..moveTo(w * 0.22, h * 0.52)
      ..lineTo(w * 0.32, h * 0.18)
      ..quadraticBezierTo(w * 0.34, h * 0.1, w * 0.42, h * 0.1)
      ..lineTo(w * 0.62, h * 0.1)
      ..quadraticBezierTo(w * 0.7, h * 0.1, w * 0.74, h * 0.2)
      ..lineTo(w * 0.84, h * 0.52)
      ..close();
    canvas.drawPath(cabin, _fill(color));
    canvas.drawPath(cabin, _line);

    // Window
    final window = Path()
      ..moveTo(w * 0.3, h * 0.47)
      ..lineTo(w * 0.37, h * 0.22)
      ..lineTo(w * 0.62, h * 0.22)
      ..lineTo(w * 0.7, h * 0.47)
      ..close();
    canvas.drawPath(window, _fill(const Color(0xFFCDEEFF)));
    canvas.drawPath(window, _line);

    // Body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.04, h * 0.45, w * 0.92, h * 0.32),
      Radius.circular(h * 0.14),
    );
    canvas.drawRRect(body, _fill(color));
    canvas.drawRRect(body, _line);

    // Headlight + stripe
    canvas.drawCircle(Offset(w * 0.9, h * 0.56), h * 0.06, _fill(AppColors.yellow));
    canvas.drawLine(Offset(w * 0.12, h * 0.62), Offset(w * 0.8, h * 0.62), _line..strokeWidth = 2);

    // Wheels
    for (final cx in [w * 0.27, w * 0.73]) {
      final c = Offset(cx, h * 0.8);
      canvas.drawCircle(c, h * 0.17, _fill(AppColors.ink));
      canvas.drawCircle(c, h * 0.08, _fill(Colors.grey.shade300));
      final spoke = Paint()
        ..color = AppColors.ink
        ..strokeWidth = 2.5;
      for (var i = 0; i < 3; i++) {
        final a = turn + i * math.pi * 2 / 3;
        canvas.drawLine(c, c + Offset.fromDirection(a, h * 0.08), spoke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CarPainter oldDelegate) =>
      oldDelegate.turn != turn || oldDelegate.color != color;
}
