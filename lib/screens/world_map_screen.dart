import 'package:flutter/material.dart';

import '../data/locations_data.dart';
import '../models/game_location.dart';
import '../services/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_ui.dart';
import 'level_intro.dart';

/// The map shows every destination, which are open, and the stars earned.
/// Finished levels can be played again at any time.
class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({super.key});

  static const double _spacing = 175;
  static const double _top = 30;

  static Offset nodeCenter(int index, double width) {
    final x = index.isEven ? width * 0.27 : width * 0.73;
    return Offset(x, _top + 50 + index * _spacing);
  }

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final total = gameLocations.length;
    final done = progress.completedLevels;

    return Scaffold(
      body: SkyBackground(
        top: AppColors.sky,
        bottom: const Color(0xFFCDF2C4),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text('World Map', style: AppText.title().copyWith(fontSize: 28))),
                    StatChip(emoji: '⭐', value: '${progress.totalStars}'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Journey progress: $done of $total destinations', style: AppText.small()),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.ink, width: 2.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: LinearProgressIndicator(
                          value: done / total,
                          minHeight: 14,
                          backgroundColor: Colors.white,
                          color: AppColors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = _top + 100 + total * _spacing;
                    return SingleChildScrollView(
                      child: SizedBox(
                        width: width,
                        height: height,
                        child: Stack(
                          children: [
                            Positioned.fill(child: CustomPaint(painter: _RoadPainter(total, width))),
                            for (var i = 0; i < total; i++)
                              _positionedNode(context, gameLocations[i], i, width),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _positionedNode(BuildContext context, GameLocation location, int index, double width) {
    final center = nodeCenter(index, width);
    const nodeWidth = 150.0;
    return Positioned(
      left: center.dx - nodeWidth / 2,
      top: center.dy - 52,
      width: nodeWidth,
      child: _MapNode(location: location),
    );
  }
}

class _MapNode extends StatelessWidget {
  const _MapNode({required this.location});
  final GameLocation location;

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final unlocked = progress.isUnlocked(location.id);
    final stars = progress.levelStars[location.id] ?? 0;

    return GestureDetector(
      key: Key('level_${location.id}'),
      onTap: () {
        if (unlocked) {
          openLevel(context, location);
        } else {
          final previous = locationById(location.id - 1);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text('Finish ${previous.name} first to unlock ${location.name}!'),
              duration: const Duration(seconds: 2),
            ));
        }
      },
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 104,
                height: 104,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unlocked ? location.accent : Colors.grey.shade400,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: kOutline + 1),
                  boxShadow: const [BoxShadow(color: AppColors.ink, offset: Offset(0, 5))],
                ),
                child: Opacity(
                  opacity: unlocked ? 1 : 0.45,
                  child: Text(location.emoji, style: const TextStyle(fontSize: 50)),
                ),
              ),
              if (!unlocked)
                const Positioned(
                  right: -2,
                  bottom: -2,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.ink,
                    child: Icon(Icons.lock_rounded, color: Colors.white, size: 20),
                  ),
                ),
              Positioned(
                left: -6,
                top: -6,
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: Colors.white,
                  child: Text('${location.id}', style: AppText.small().copyWith(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Text(
              location.name,
              style: AppText.small().copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 2),
          StarRow(stars: stars, size: 24),
        ],
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.count, this.width);
  final int count;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i < count; i++) {
      final p = WorldMapScreen.nodeCenter(i, width);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        final prev = WorldMapScreen.nodeCenter(i - 1, width);
        final midY = (prev.dy + p.dy) / 2;
        path.cubicTo(prev.dx, midY, p.dx, midY, p.dx, p.dy);
      }
    }
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..color = AppColors.ink;
    final road = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFE3A8);
    canvas.drawPath(path, outline);
    canvas.drawPath(path, road);

    // Dashed centre line
    final dash = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final segment = metric.extractPath(distance, distance + 10);
        canvas.drawPath(segment, dash);
        distance += 22;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) =>
      oldDelegate.count != count || oldDelegate.width != width;
}
