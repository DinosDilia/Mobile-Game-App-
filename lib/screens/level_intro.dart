import 'package:flutter/material.dart';

import '../models/game_location.dart';
import '../models/question.dart';
import '../services/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_ui.dart';
import 'game_screen.dart';

/// Shows a short story introduction for [location], then starts the level.
/// Pass [replace] to swap the current screen instead of stacking on top.
Future<void> openLevel(BuildContext context, GameLocation location, {bool replace = false}) async {
  final start = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => _IntroSheet(location: location),
  );
  if (start == true && context.mounted) {
    final route = gameRoute(GameScreen(location: location));
    if (replace) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }
}

class _IntroSheet extends StatelessWidget {
  const _IntroSheet({required this.location});
  final GameLocation location;

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final stars = progress.levelStars[location.id] ?? 0;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: CartoonCard(
          color: location.skyTop,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(location.emoji, style: const TextStyle(fontSize: 64)),
              Text('Level ${location.id}', style: AppText.small()),
              Text(location.name, style: AppText.title().copyWith(fontSize: 30), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text(location.intro, style: AppText.body(), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text(
                '${location.questionCount} challenges · about 3-5 minutes',
                style: AppText.small(Colors.black54),
              ),
              if (stars > 0) ...[
                const SizedBox(height: 8),
                StarRow(stars: stars, size: 30),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CartoonButton(
                      label: 'Not now',
                      color: Colors.white,
                      textColor: AppColors.ink,
                      compact: true,
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: CartoonButton(
                      label: stars > 0 ? 'Play again' : "Let's go!",
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.green,
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small label describing a question's category, used in the game screen.
String categoryLabel(MathCategory category) => '${category.emoji} ${category.label}';
