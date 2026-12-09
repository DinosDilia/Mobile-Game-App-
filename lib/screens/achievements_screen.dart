import 'package:flutter/material.dart';

import '../data/achievements_data.dart';
import '../data/locations_data.dart';
import '../services/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_ui.dart';

/// Personal dashboard: badges, stars per level and best scores.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).progress;
    final earnedCount = allAchievements.where((a) => p.achievements.contains(a.id)).length;

    return Scaffold(
      body: SkyBackground(
        top: const Color(0xFFFFE9A8),
        bottom: AppColors.cream,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text('My achievements', style: AppText.title().copyWith(fontSize: 28))),
                  ],
                ),
                const SizedBox(height: 16),
                CartoonCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Stat('🏅', '$earnedCount/${allAchievements.length}', 'Badges'),
                      _Stat('⭐', '${p.totalStars}/${gameLocations.length * 3}', 'Stars'),
                      _Stat('🎯', '${p.points}', 'Points'),
                      _Stat('🪙', '${p.coins}', 'Coins'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text('Level records', style: AppText.heading()),
                const SizedBox(height: 8),
                for (final location in gameLocations)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CartoonCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Text(location.emoji, style: const TextStyle(fontSize: 30)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(location.name, style: AppText.body().copyWith(fontWeight: FontWeight.w700)),
                                Text(
                                  p.isCompleted(location.id)
                                      ? 'Best score: ${p.levelBestPoints[location.id] ?? 0}'
                                      : (p.isUnlocked(location.id) ? 'Not finished yet' : 'Locked'),
                                  style: AppText.small(Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          StarRow(stars: p.levelStars[location.id] ?? 0, size: 24),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Text('Badges', style: AppText.heading()),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                  children: [
                    for (final a in allAchievements) _BadgeTile(achievement: a, earned: p.achievements.contains(a.id)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.emoji, this.value, this.label);
  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 26)),
        Text(value, style: AppText.body().copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: AppText.small(Colors.black54)),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.achievement, required this.earned});
  final Achievement achievement;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    return CartoonCard(
      color: earned ? const Color(0xFFFFF1C2) : Colors.grey.shade200,
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: earned ? 1 : 0.3,
            child: Text(earned ? achievement.emoji : '🔒', style: const TextStyle(fontSize: 38)),
          ),
          const SizedBox(height: 4),
          Text(
            achievement.title,
            style: AppText.body().copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          Text(
            achievement.description,
            style: AppText.small(Colors.black54),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
