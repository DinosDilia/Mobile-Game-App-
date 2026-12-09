import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Where the driver's head sits for each car shape, as (centre x, centre y) in
/// fractions of the car width. Each point is inside that car's window.
const List<(double, double)> _driverSpot = [
  (0.495, 0.217), // 0 hatchback
  (0.535, 0.245), // 1 sport
  (0.47, 0.16), // 2 van
  (0.385, 0.2), // 3 jeep
  (0.65, 0.19), // 4 pickup
  (0.56, 0.27), // 5 rocket
];

/// A side-view cartoon car. [shape] picks the car type (0-5, see `carStyles`).
/// [wheelTurn] (radians) spins the wheels.
class CartoonCar extends StatelessWidget {
  const CartoonCar({
    super.key,
    required this.color,
    this.shape = 0,
    this.width = 150,
    this.wheelTurn = 0,
    this.driver,
  });

  final Color color;
  final int shape;
  final double width;
  final double wheelTurn;
  final Widget? driver;

  @override
  Widget build(BuildContext context) {
    final s = shape.clamp(0, _driverSpot.length - 1);
    final spot = _driverSpot[s];
    return SizedBox(
      width: width,
      height: width * 0.62,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _CarPainter(color, s, wheelTurn))),
          // Only the head of the driver is shown (top 62% of the kid), in front of the glass.
          if (driver != null)
            Positioned(
              left: width * (spot.$1 - 0.15),
              top: width * (spot.$2 - 0.114),
              child: ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: 0.62,
                  child: SizedBox(width: width * 0.3, height: width * 0.3, child: driver),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  _CarPainter(this.color, this.shape, this.turn);
  final Color color;
  final int shape;
  final double turn;

  static const _glass = Color(0xFFCDEEFF);

  Paint _fill(Color c) => Paint()..color = c;
  Paint get _line => Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.round;

  void _shape(Canvas canvas, Path path, Color fill) {
    canvas.drawPath(path, _fill(fill));
    canvas.drawPath(path, _line);
  }

  void _box(Canvas canvas, Rect r, double radius, Color fill) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
    canvas.drawRRect(rr, _fill(fill));
    canvas.drawRRect(rr, _line);
  }

  void _wheel(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(c, r, _fill(AppColors.ink));
    canvas.drawCircle(c, r * 0.48, _fill(Colors.grey.shade300));
    final spoke = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 2.5;
    for (var i = 0; i < 3; i++) {
      final a = turn + i * math.pi * 2 / 3;
      canvas.drawLine(c, c + Offset.fromDirection(a, r * 0.48), spoke);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    var wheelR = h * 0.17;
    var wheelY = h * 0.8;
    var wheelXs = [w * 0.27, w * 0.73];

    switch (shape) {
      case 1: // sport: low and long, with a spoiler
        wheelR = h * 0.15;
        wheelY = h * 0.82;
        _box(canvas, Rect.fromLTWH(w * 0.05, h * 0.3, w * 0.12, h * 0.07), 4, AppColors.ink);
        canvas.drawLine(Offset(w * 0.09, h * 0.37), Offset(w * 0.09, h * 0.52), _line);
        final cabin = Path()
          ..moveTo(w * 0.3, h * 0.52)
          ..lineTo(w * 0.44, h * 0.26)
          ..lineTo(w * 0.62, h * 0.26)
          ..lineTo(w * 0.8, h * 0.52)
          ..close();
        _shape(canvas, cabin, color);
        final window = Path()
          ..moveTo(w * 0.37, h * 0.48)
          ..lineTo(w * 0.47, h * 0.31)
          ..lineTo(w * 0.6, h * 0.31)
          ..lineTo(w * 0.72, h * 0.48)
          ..close();
        _shape(canvas, window, _glass);
        _box(canvas, Rect.fromLTWH(w * 0.03, h * 0.46, w * 0.94, h * 0.3), h * 0.13, color);
        canvas.drawLine(Offset(w * 0.1, h * 0.58), Offset(w * 0.86, h * 0.58), _fill(Colors.white)..strokeWidth = 5);
        canvas.drawCircle(Offset(w * 0.91, h * 0.55), h * 0.05, _fill(AppColors.yellow));
      case 2: // family van: tall box with three windows
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.05, w * 0.92, h * 0.7), h * 0.12, color);
        _box(canvas, Rect.fromLTWH(w * 0.1, h * 0.13, w * 0.2, h * 0.24), 5, _glass);
        _box(canvas, Rect.fromLTWH(w * 0.36, h * 0.13, w * 0.22, h * 0.24), 5, _glass);
        final front = Path()
          ..moveTo(w * 0.64, h * 0.13)
          ..lineTo(w * 0.8, h * 0.13)
          ..lineTo(w * 0.9, h * 0.37)
          ..lineTo(w * 0.64, h * 0.37)
          ..close();
        _shape(canvas, front, _glass);
        canvas.drawLine(Offset(w * 0.06, h * 0.52), Offset(w * 0.94, h * 0.52), _line..strokeWidth = 2);
        canvas.drawCircle(Offset(w * 0.9, h * 0.62), h * 0.06, _fill(AppColors.yellow));
      case 3: // explorer jeep: boxy, roof rack, big wheels, spare tyre
        wheelR = h * 0.2;
        wheelY = h * 0.78;
        _box(canvas, Rect.fromLTWH(w * 0.2, h * 0.1, w * 0.62, h * 0.42), 6, color);
        _box(canvas, Rect.fromLTWH(w * 0.26, h * 0.18, w * 0.5, h * 0.27), 4, _glass);
        canvas.drawLine(Offset(w * 0.51, h * 0.18), Offset(w * 0.51, h * 0.45), _line..strokeWidth = 2.5);
        canvas.drawLine(Offset(w * 0.24, h * 0.06), Offset(w * 0.78, h * 0.06), _line);
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.42, w * 0.92, h * 0.3), 8, color);
        canvas.drawCircle(Offset(w * 0.045, h * 0.55), h * 0.14, _fill(AppColors.ink));
        canvas.drawCircle(Offset(w * 0.045, h * 0.55), h * 0.06, _fill(Colors.grey.shade300));
        canvas.drawCircle(Offset(w * 0.92, h * 0.52), h * 0.055, _fill(AppColors.yellow));
      case 4: // pickup: cabin at the front, open bed behind
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.36, w * 0.44, h * 0.14), 3, Color.lerp(color, AppColors.ink, 0.25)!);
        final cab = Path()
          ..moveTo(w * 0.5, h * 0.5)
          ..lineTo(w * 0.52, h * 0.14)
          ..quadraticBezierTo(w * 0.53, h * 0.08, w * 0.6, h * 0.08)
          ..lineTo(w * 0.72, h * 0.08)
          ..quadraticBezierTo(w * 0.77, h * 0.08, w * 0.8, h * 0.18)
          ..lineTo(w * 0.88, h * 0.5)
          ..close();
        _shape(canvas, cab, color);
        final window = Path()
          ..moveTo(w * 0.56, h * 0.45)
          ..lineTo(w * 0.57, h * 0.17)
          ..lineTo(w * 0.73, h * 0.17)
          ..lineTo(w * 0.8, h * 0.45)
          ..close();
        _shape(canvas, window, _glass);
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.45, w * 0.92, h * 0.32), h * 0.1, color);
        canvas.drawCircle(Offset(w * 0.91, h * 0.55), h * 0.06, _fill(AppColors.yellow));
        wheelXs = [w * 0.25, w * 0.74];
      case 5: // rocket racer: pointed body, fin and flame
        wheelR = h * 0.12;
        wheelY = h * 0.84;
        final flame = Path()
          ..moveTo(w * 0.12, h * 0.42)
          ..lineTo(w * 0.0, h * 0.52)
          ..lineTo(w * 0.12, h * 0.62)
          ..close();
        _shape(canvas, flame, const Color(0xFFFF9F1C));
        final fin = Path()
          ..moveTo(w * 0.14, h * 0.5)
          ..lineTo(w * 0.1, h * 0.14)
          ..lineTo(w * 0.34, h * 0.42)
          ..close();
        _shape(canvas, fin, Color.lerp(color, AppColors.ink, 0.2)!);
        final body = Path()
          ..moveTo(w * 0.12, h * 0.34)
          ..quadraticBezierTo(w * 0.4, h * 0.2, w * 0.72, h * 0.3)
          ..quadraticBezierTo(w * 0.99, h * 0.42, w * 0.97, h * 0.55)
          ..quadraticBezierTo(w * 0.9, h * 0.76, w * 0.5, h * 0.76)
          ..lineTo(w * 0.12, h * 0.76)
          ..close();
        _shape(canvas, body, color);
        canvas.drawCircle(Offset(w * 0.56, h * 0.44), h * 0.14, _fill(_glass));
        canvas.drawCircle(Offset(w * 0.56, h * 0.44), h * 0.14, _line);
        canvas.drawLine(Offset(w * 0.2, h * 0.62), Offset(w * 0.9, h * 0.62), _fill(Colors.white)..strokeWidth = 3);
        wheelXs = [w * 0.3, w * 0.74];
      default: // 0: hatchback (the free starter car)
        final cabin = Path()
          ..moveTo(w * 0.22, h * 0.52)
          ..lineTo(w * 0.32, h * 0.18)
          ..quadraticBezierTo(w * 0.34, h * 0.1, w * 0.42, h * 0.1)
          ..lineTo(w * 0.62, h * 0.1)
          ..quadraticBezierTo(w * 0.7, h * 0.1, w * 0.74, h * 0.2)
          ..lineTo(w * 0.84, h * 0.52)
          ..close();
        _shape(canvas, cabin, color);
        final window = Path()
          ..moveTo(w * 0.3, h * 0.47)
          ..lineTo(w * 0.37, h * 0.22)
          ..lineTo(w * 0.62, h * 0.22)
          ..lineTo(w * 0.7, h * 0.47)
          ..close();
        _shape(canvas, window, _glass);
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.45, w * 0.92, h * 0.32), h * 0.14, color);
        canvas.drawCircle(Offset(w * 0.9, h * 0.56), h * 0.06, _fill(AppColors.yellow));
        canvas.drawLine(Offset(w * 0.12, h * 0.62), Offset(w * 0.8, h * 0.62), _line..strokeWidth = 2);
    }

    for (final cx in wheelXs) {
      _wheel(canvas, Offset(cx, wheelY), wheelR);
    }
  }

  @override
  bool shouldRepaint(covariant _CarPainter oldDelegate) =>
      oldDelegate.turn != turn || oldDelegate.color != color || oldDelegate.shape != shape;
}
