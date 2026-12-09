import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class KidLook {
  const KidLook(this.name, this.skin, this.hair, this.shirt, this.hairStyle);
  final String name;
  final Color skin;
  final Color hair;
  final Color shirt;

  /// 0 = short curly, 1 = pigtails, 2 = round glasses + short, 3 = cap.
  final int hairStyle;
}

/// Four friendly characters the player can choose from.
const List<KidLook> kidLooks = [
  KidLook('Aiman', Color(0xFFE0A370), Color(0xFF3A2416), Color(0xFF3B9CFF), 0),
  KidLook('Mia', Color(0xFFF1BE94), Color(0xFF5B3A22), Color(0xFFFFC21F), 1),
  KidLook('Kenji', Color(0xFFF7D1AE), Color(0xFFE5A63A), Color(0xFFFF5A5F), 2),
  KidLook('Priya', Color(0xFFC98A5B), Color(0xFF1E1A1A), Color(0xFF3CCB6B), 3),
];

/// A flat cartoon kid drawn with code (no image files needed).
class CartoonKid extends StatelessWidget {
  const CartoonKid({super.key, this.look = 0, this.size = 120});

  final int look;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _KidPainter(kidLooks[look % kidLooks.length])),
    );
  }
}

class _KidPainter extends CustomPainter {
  _KidPainter(this.look);
  final KidLook look;

  Paint _fill(Color c) => Paint()..color = c;
  Paint get _line => Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final headCenter = Offset(w / 2, h * 0.38);
    final headR = w * 0.28;

    // Body (shirt)
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.2, h * 0.64, w * 0.6, h * 0.36),
      Radius.circular(w * 0.18),
    );
    canvas.drawRRect(body, _fill(look.shirt));
    canvas.drawRRect(body, _line);

    // Back hair (pigtails)
    if (look.hairStyle == 1) {
      for (final dx in [-1.0, 1.0]) {
        final c = Offset(headCenter.dx + dx * headR * 1.05, headCenter.dy + headR * 0.25);
        canvas.drawCircle(c, headR * 0.34, _fill(look.hair));
        canvas.drawCircle(c, headR * 0.34, _line);
      }
    }

    // Head
    canvas.drawCircle(headCenter, headR, _fill(look.skin));
    canvas.drawCircle(headCenter, headR, _line);

    // Hair
    final hairPaint = _fill(look.hair);
    switch (look.hairStyle) {
      case 0: // curly puffs
        for (var i = 0; i < 5; i++) {
          final angle = 3.3 + i * 0.62;
          final c = headCenter + Offset.fromDirection(angle, headR * 0.82);
          canvas.drawCircle(c, headR * 0.34, hairPaint);
          canvas.drawCircle(c, headR * 0.34, _line);
        }
        canvas.drawCircle(headCenter, headR, _fill(look.skin));
        canvas.drawCircle(headCenter, headR, _line);
        _fringe(canvas, headCenter, headR, hairPaint);
        break;
      case 3: // cap
        final cap = Path()
          ..addArc(Rect.fromCircle(center: headCenter, radius: headR * 1.02), 3.14, 3.14)
          ..close();
        canvas.drawPath(cap, _fill(AppColors.purple));
        canvas.drawPath(cap, _line);
        final brim = RRect.fromRectAndRadius(
          Rect.fromLTWH(headCenter.dx - headR * 0.1, headCenter.dy - headR * 0.2, headR * 1.3, headR * 0.28),
          const Radius.circular(8),
        );
        canvas.drawRRect(brim, _fill(AppColors.purple));
        canvas.drawRRect(brim, _line);
        break;
      default:
        _fringe(canvas, headCenter, headR, hairPaint);
    }

    // Eyes
    final eyeY = headCenter.dy + headR * 0.05;
    for (final dx in [-1.0, 1.0]) {
      final e = Offset(headCenter.dx + dx * headR * 0.42, eyeY);
      canvas.drawOval(Rect.fromCenter(center: e, width: headR * 0.26, height: headR * 0.34), _fill(AppColors.ink));
      canvas.drawCircle(e.translate(-1.5, -3), headR * 0.05, _fill(Colors.white));
    }

    // Glasses
    if (look.hairStyle == 2) {
      for (final dx in [-1.0, 1.0]) {
        final e = Offset(headCenter.dx + dx * headR * 0.42, eyeY);
        canvas.drawCircle(e, headR * 0.3, _line..strokeWidth = 2.5);
      }
      canvas.drawLine(
        Offset(headCenter.dx - headR * 0.12, eyeY),
        Offset(headCenter.dx + headR * 0.12, eyeY),
        _line,
      );
    }

    // Cheeks and smile
    for (final dx in [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(headCenter.dx + dx * headR * 0.7, headCenter.dy + headR * 0.4),
        headR * 0.12,
        _fill(AppColors.pink.withValues(alpha: 0.45)),
      );
    }
    final smile = Path()
      ..moveTo(headCenter.dx - headR * 0.3, headCenter.dy + headR * 0.38)
      ..quadraticBezierTo(headCenter.dx, headCenter.dy + headR * 0.75, headCenter.dx + headR * 0.3, headCenter.dy + headR * 0.38);
    canvas.drawPath(smile, _line..strokeWidth = 3);
  }

  void _fringe(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx - r, c.dy - r * 0.1)
      ..quadraticBezierTo(c.dx - r * 0.9, c.dy - r * 1.25, c.dx, c.dy - r * 1.1)
      ..quadraticBezierTo(c.dx + r * 0.9, c.dy - r * 1.25, c.dx + r, c.dy - r * 0.1)
      ..quadraticBezierTo(c.dx + r * 0.4, c.dy - r * 0.55, c.dx, c.dy - r * 0.5)
      ..quadraticBezierTo(c.dx - r * 0.4, c.dy - r * 0.55, c.dx - r, c.dy - r * 0.1)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawPath(path, _line);
  }

  @override
  bool shouldRepaint(covariant _KidPainter oldDelegate) => oldDelegate.look != look;
}
