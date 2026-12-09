import 'package:flutter/material.dart';

import '../services/audio_service.dart';
import '../theme/app_theme.dart';

const double kOutline = 3;

/// A rounded card with a thick dark outline and a chunky bottom shadow,
/// like the flat cartoon illustrations the game is styled after.
class CartoonCard extends StatelessWidget {
  const CartoonCard({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.shadow = true,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.ink, width: kOutline),
        boxShadow: shadow
            ? const [BoxShadow(color: AppColors.ink, offset: Offset(0, 5))]
            : null,
      ),
      child: child,
    );
  }
}

/// A big friendly button that squishes when pressed. Never decorative:
/// [onPressed] is required.
class CartoonButton extends StatefulWidget {
  const CartoonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.orange,
    this.icon,
    this.compact = false,
    this.textColor = AppColors.white,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;
  final bool compact;
  final Color textColor;

  @override
  State<CartoonButton> createState() => _CartoonButtonState();
}

class _CartoonButtonState extends State<CartoonButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final color = enabled ? widget.color : Colors.grey.shade400;
    final vPad = widget.compact ? 10.0 : 16.0;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: enabled
          ? () {
              AudioService.instance.play(Sfx.tap);
              widget.onPressed!();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        padding: EdgeInsets.symmetric(vertical: vPad, horizontal: 24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.ink, width: kOutline),
          boxShadow: [
            BoxShadow(color: AppColors.ink, offset: Offset(0, _pressed ? 1 : 5)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: widget.textColor, size: widget.compact ? 22 : 28),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: (widget.compact ? AppText.body(widget.textColor) : AppText.button(widget.textColor))
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round icon button used in top bars (back, pause, settings...).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.white,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: () {
          AudioService.instance.play(Sfx.tap);
          onPressed();
        },
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: kOutline),
            boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, 3))],
          ),
          child: Icon(icon, color: AppColors.ink, size: 28),
        ),
      ),
    );
  }
}

/// Shows 3 stars, filled according to [stars].
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 28, this.max = 3});

  final int stars;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(max, (i) {
        final filled = i < stars;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? AppColors.yellow : Colors.black26,
          shadows: filled ? const [Shadow(color: AppColors.ink, blurRadius: 0, offset: Offset(0, 2))] : null,
        );
      }),
    );
  }
}

/// A small pill with an emoji and a number (coins, stars, points).
class StatChip extends StatelessWidget {
  const StatChip({super.key, required this.emoji, required this.value, this.color = AppColors.white});

  final String emoji;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 6),
          Text(value, style: AppText.body().copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Page background: a soft sky gradient with a few fluffy clouds.
class SkyBackground extends StatelessWidget {
  const SkyBackground({
    super.key,
    required this.child,
    this.top = const Color(0xFFB6E3FF),
    this.bottom = const Color(0xFFFFF4E0),
    this.clouds = true,
  });

  final Widget child;
  final Color top;
  final Color bottom;
  final bool clouds;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
      ),
      child: Stack(
        children: [
          if (clouds) ...const [
            Positioned(top: 70, left: -20, child: Cloud(width: 110)),
            Positioned(top: 140, right: -30, child: Cloud(width: 140)),
            Positioned(top: 300, left: 30, child: Cloud(width: 80)),
          ],
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class Cloud extends StatelessWidget {
  const Cloud({super.key, this.width = 100});
  final double width;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.85,
      child: SizedBox(
        width: width,
        height: width * 0.55,
        child: Stack(
          children: [
            Positioned(bottom: 0, left: 0, right: 0, child: _blob(width, width * 0.35)),
            Positioned(bottom: width * 0.15, left: width * 0.12, child: _blob(width * 0.4, width * 0.4)),
            Positioned(bottom: width * 0.15, right: width * 0.15, child: _blob(width * 0.5, width * 0.5)),
          ],
        ),
      ),
    );
  }

  Widget _blob(double w, double h) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(h)),
      );
}

/// Pushes a screen with a short fade + slide, used everywhere for consistency.
Route<T> gameRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}
