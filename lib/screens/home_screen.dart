import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/locations_data.dart';
import '../services/app_scope.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_character.dart';
import '../widgets/home_hero.dart';
import '../widgets/cartoon_ui.dart';
import 'achievements_screen.dart';
import 'level_intro.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'world_map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    AudioService.instance.startMusic();
  }

  void _push(Widget page) => Navigator.of(context).push(gameRoute(page));

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final hasProgress = progress.completedLevels > 0;
    final continueLevel = locationById(progress.nextLevel(gameLocations.length));

    return Scaffold(
      body: SkyBackground(
        top: AppColors.sky,
        bottom: AppColors.peach,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              children: [
                _PlayerBar(onTap: () => _push(const ProfileScreen())),
                const SizedBox(height: 16),
                CartoonCard(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  child: Column(
                    children: [
                      Text('MathQuest', style: AppText.title(AppColors.orange).copyWith(fontSize: 40)),
                      Text('Travel. Solve. Discover!', style: AppText.small()),
                    ],
                  ),
                ).animate().slideY(begin: -0.3, duration: 450.ms, curve: Curves.easeOutBack).fadeIn(),
                const SizedBox(height: 8),
                SizedBox(height: (MediaQuery.of(context).size.height * 0.04).clamp(0.0, 32.0)),
                HomeHero(progress: progress),
                // Pushes the buttons lower on taller screens (never less than 12).
                SizedBox(height: (MediaQuery.of(context).size.height * 0.06).clamp(12.0, 56.0)),
                if (hasProgress) ...[
                  CartoonButton(
                    label: 'Continue · ${continueLevel.name}',
                    icon: Icons.play_arrow_rounded,
                    color: AppColors.green,
                    onPressed: () => openLevel(context, continueLevel),
                  ),
                  const SizedBox(height: 14),
                  CartoonButton(
                    label: 'Choose a level',
                    icon: Icons.map_rounded,
                    color: AppColors.blue,
                    onPressed: () => _push(const WorldMapScreen()),
                  ),
                ] else ...[
                  CartoonButton(
                    label: 'Play',
                    icon: Icons.play_arrow_rounded,
                    color: AppColors.green,
                    onPressed: () => openLevel(context, gameLocations.first),
                  ),
                  const SizedBox(height: 14),
                  CartoonButton(
                    label: 'World map',
                    icon: Icons.map_rounded,
                    color: AppColors.blue,
                    onPressed: () => _push(const WorldMapScreen()),
                  ),
                ],
                SizedBox(height: (MediaQuery.of(context).size.height * 0.05).clamp(22.0, 54.0)),
                Row(
                  children: [
                    Expanded(
                      child: _MenuTile(
                        emoji: '🏅',
                        label: 'Awards',
                        color: AppColors.yellow,
                        onTap: () => _push(const AchievementsScreen()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MenuTile(
                        emoji: '🙂',
                        label: 'Profile',
                        color: AppColors.pink,
                        onTap: () => _push(const ProfileScreen()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MenuTile(
                        emoji: '⚙️',
                        label: 'Settings',
                        color: AppColors.sky,
                        onTap: () => _push(const SettingsScreen()),
                      ),
                    ),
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

class _PlayerBar extends StatelessWidget {
  const _PlayerBar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).progress;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: kOutline),
            ),
            child: CartoonKid(look: p.avatar, size: 52),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(p.nickname, style: AppText.heading(), overflow: TextOverflow.ellipsis),
          ),
          StatChip(emoji: '⭐', value: '${p.totalStars}'),
          const SizedBox(width: 8),
          StatChip(emoji: '🪙', value: '${p.coins}'),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.emoji, required this.label, required this.color, required this.onTap});

  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AudioService.instance.play(Sfx.tap);
        onTap();
      },
      child: CartoonCard(
        color: color,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 4),
            Text(label, style: AppText.small().copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
