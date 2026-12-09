import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class KidLook {
  const KidLook(this.name, this.skin, this.hair, this.shirt, this.hairStyle, [this.cost = 0]);
  final String name;

  /// Coins needed to unlock this character (0 = free from the start).
  final int cost;
  final Color skin;
  final Color hair;
  final Color shirt;

  /// 0 = short curly, 1 = pigtails, 2 = round glasses + short, 3 = cap,
  /// 4 = short swept fringe, 5 = bun + bow, 6 = tudung + glasses, 7 = songkok + glasses, 8 = astronaut, 9 = ranger hat.
  final int hairStyle;
}

/// Friendly characters: the first four are free, the rest are bought with coins.
const List<KidLook> kidLooks = [
  KidLook('Aiman', Color(0xFFE0A370), Color(0xFF3A2416), Color(0xFF3B9CFF), 0),
  KidLook('Mia', Color(0xFFF1BE94), Color(0xFF5B3A22), Color(0xFFFFC21F), 1),
  KidLook('Kenji', Color(0xFFF7D1AE), Color(0xFFE5A63A), Color(0xFFFF5A5F), 2),
  KidLook('Priya', Color(0xFFC98A5B), Color(0xFF1E1A1A), Color(0xFF3CCB6B), 3),
  KidLook('Daniel', Color(0xFFD9A06B), Color(0xFF2B1B12), Color(0xFFFF8A3D), 4, 40),
  KidLook('Sofea', Color(0xFFF1BE94), Color(0xFF3A2416), Color(0xFFB46BFF), 5, 60),
  KidLook('Lia', Color(0xFFE8B68A), Color(0xFF3A2416), Color(0xFFFF7BAC), 6, 60),
  KidLook('Abbas', Color(0xFFD9A06B), Color(0xFF1E1A1A), Color(0xFF2FB5A8), 7, 80),
  KidLook('Astro', Color(0xFFF1BE94), Color(0xFF5B3A22), Color(0xFFEDEFF5), 8, 120),
  KidLook('Ranger', Color(0xFFC98A5B), Color(0xFF1E1A1A), Color(0xFF6BBF4A), 9, 120),
];

/// Characters every player owns from the start.
const Set<int> freeKidLooks = {0, 1, 2, 3};

/// A flat cartoon kid drawn with code (no image files needed).
class CartoonKid extends StatelessWidget {
  const CartoonKid({super.key, this.look = 0, this.size = 120, this.walk});

  final int look;
  final double size;

  /// When set, little shoes are drawn and swing with this walking phase (radians).
  /// Null means standing still with no shoes, as on the menus.
  final double? walk;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _KidPainter(kidLooks[look % kidLooks.length], walk)),
    );
  }
}

class _KidPainter extends CustomPainter {
  _KidPainter(this.look, this.walk);
  final KidLook look;
  final double? walk;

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

    // Shoes (only while walking): they swing and lift in turn
    if (walk != null) {
      for (final side in [-1.0, 1.0]) {
        final swing = math.sin(walk! + (side > 0 ? math.pi : 0));
        final foot = Rect.fromCenter(
          center: Offset(w * (0.5 + side * 0.13) + swing * w * 0.07, h * 0.98 - math.max(0, swing) * h * 0.05),
          width: w * 0.24,
          height: h * 0.1,
        );
        canvas.drawOval(foot, _fill(AppColors.ink));
      }
    }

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

    // Tudung (behind the face) and astronaut helmet (glass bowl)
    if (look.hairStyle == 6) {
      final scarf = Rect.fromCircle(center: headCenter.translate(0, headR * 0.1), radius: headR * 1.3);
      canvas.drawOval(scarf, _fill(const Color(0xFFFF7BAC)));
      canvas.drawOval(scarf, _line);
    }
    if (look.hairStyle == 8) {
      canvas.drawCircle(headCenter, headR * 1.32, _fill(const Color(0xFFCFE8FF)));
      canvas.drawCircle(headCenter, headR * 1.32, _line);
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
      case 4: // short side-swept fringe (stays inside the picture)
        final c = headCenter;
        final r = headR;
        final swept = Path()
          ..addArc(Rect.fromCircle(center: c, radius: r * 1.1), math.pi * 1.06, math.pi * 0.88)
          ..quadraticBezierTo(c.dx + r * 0.62, c.dy - r * 0.9, c.dx - r * 0.05, c.dy - r * 0.48)
          ..quadraticBezierTo(c.dx - r * 0.55, c.dy - r * 0.2, c.dx - r * 1.03, c.dy - r * 0.3)
          ..close();
        canvas.drawPath(swept, hairPaint);
        canvas.drawPath(swept, _line);
        // a strand showing the sweep
        canvas.drawPath(
          Path()
            ..moveTo(c.dx + r * 0.1, c.dy - r * 1.05)
            ..quadraticBezierTo(c.dx - r * 0.25, c.dy - r * 0.85, c.dx - r * 0.55, c.dy - r * 0.62),
          _line..strokeWidth = 2,
        );
        break;
      case 5: // bun and bow
        final bun = headCenter.translate(0, -headR * 1.15);
        canvas.drawCircle(bun, headR * 0.38, hairPaint);
        canvas.drawCircle(bun, headR * 0.38, _line);
        _fringe(canvas, headCenter, headR, hairPaint);
        for (final dx in [-1.0, 1.0]) {
          final bow = Path()
            ..moveTo(bun.dx, bun.dy + headR * 0.42)
            ..lineTo(bun.dx + dx * headR * 0.5, bun.dy + headR * 0.2)
            ..lineTo(bun.dx + dx * headR * 0.5, bun.dy + headR * 0.64)
            ..close();
          canvas.drawPath(bow, _fill(AppColors.pink));
          canvas.drawPath(bow, _line..strokeWidth = 2);
        }
        break;
      case 6: // tudung: scarf frames the face
        final band = Path()
          ..addArc(Rect.fromCircle(center: headCenter, radius: headR * 1.02), 3.3, 2.55)
          ..close();
        canvas.drawPath(band, _fill(const Color(0xFFFF7BAC)));
        canvas.drawPath(band, _line);
        break;
      case 7: // songkok
        final cap = RRect.fromRectAndRadius(
          Rect.fromLTWH(headCenter.dx - headR * 0.85, headCenter.dy - headR * 1.25, headR * 1.7, headR * 0.8),
          Radius.circular(headR * 0.18),
        );
        canvas.drawRRect(cap, _fill(AppColors.ink));
        canvas.drawRRect(cap, _line);
        canvas.drawLine(
          Offset(headCenter.dx - headR * 0.85, headCenter.dy - headR * 0.72),
          Offset(headCenter.dx + headR * 0.85, headCenter.dy - headR * 0.72),
          _fill(AppColors.yellow)..style = PaintingStyle.stroke..strokeWidth = 4,
        );
        break;
      case 8: // astronaut: glass shine over the face
        canvas.drawArc(
          Rect.fromCircle(center: headCenter, radius: headR * 1.15),
          3.6,
          0.9,
          false,
          _fill(Colors.white)..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round,
        );
        break;
      case 9: // ranger hat
        final dome = Path()
          ..addArc(Rect.fromCircle(center: headCenter.translate(0, -headR * 0.15), radius: headR * 0.9), 3.14, 3.14)
          ..close();
        canvas.drawPath(dome, _fill(const Color(0xFFC9A25A)));
        canvas.drawPath(dome, _line);
        final brimR = Rect.fromCenter(
          center: headCenter.translate(0, -headR * 0.2),
          width: headR * 2.7,
          height: headR * 0.4,
        );
        canvas.drawOval(brimR, _fill(const Color(0xFFC9A25A)));
        canvas.drawOval(brimR, _line);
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

    // Glasses. Kenji, Lia (tudung) and Abbas (songkok) wear them; theirs are a little
    // smaller and the mouth sits lower, leaving a clear gap under the glasses.
    final roomyGlasses = look.hairStyle == 2 || look.hairStyle == 6 || look.hairStyle == 7;
    if (look.hairStyle == 2 || roomyGlasses) {
      for (final dx in [-1.0, 1.0]) {
        final e = Offset(headCenter.dx + dx * headR * 0.42, eyeY);
        canvas.drawCircle(e, headR * (roomyGlasses ? 0.27 : 0.3), _line..strokeWidth = 2.5);
      }
      canvas.drawLine(
        Offset(headCenter.dx - headR * 0.12, eyeY),
        Offset(headCenter.dx + headR * 0.12, eyeY),
        _line,
      );
    }

    // Cheeks and smile
    final drop = roomyGlasses ? headR * 0.14 : 0.0;
    for (final dx in [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(headCenter.dx + dx * headR * 0.7, headCenter.dy + headR * 0.4 + drop),
        headR * 0.12,
        _fill(AppColors.pink.withValues(alpha: 0.45)),
      );
    }
    final smile = Path()
      ..moveTo(headCenter.dx - headR * 0.3, headCenter.dy + headR * 0.38 + drop)
      ..quadraticBezierTo(headCenter.dx, headCenter.dy + headR * 0.75 + drop, headCenter.dx + headR * 0.3, headCenter.dy + headR * 0.38 + drop);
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
  bool shouldRepaint(covariant _KidPainter oldDelegate) => oldDelegate.look != look || oldDelegate.walk != walk;
}
