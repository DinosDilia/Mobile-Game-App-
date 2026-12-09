import 'package:flutter/material.dart';

import '../services/app_scope.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_ui.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: CartoonCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⚠️', style: TextStyle(fontSize: 44)),
              Text('Start again?', style: AppText.title()),
              const SizedBox(height: 6),
              Text(
                'This will delete your stars, coins, badges and progress. This cannot be undone.',
                style: AppText.body(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              CartoonButton(
                label: 'Keep my progress',
                color: AppColors.green,
                onPressed: () => Navigator.pop(dialogContext, false),
              ),
              const SizedBox(height: 10),
              CartoonButton(
                label: 'Yes, reset',
                color: AppColors.red,
                compact: true,
                onPressed: () => Navigator.pop(dialogContext, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true && context.mounted) {
      AppScope.of(context).service.reset();
      Navigator.of(context).pushAndRemoveUntil(
        gameRoute(const ProfileScreen(firstRun: true)),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final p = scope.progress;

    return Scaffold(
      body: SkyBackground(
        top: AppColors.sky,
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
                    Text('Settings', style: AppText.title().copyWith(fontSize: 28)),
                  ],
                ),
                const SizedBox(height: 16),
                CartoonCard(
                  child: Column(
                    children: [
                      _SwitchRow(
                        key: const Key('sound_switch'),
                        emoji: '🔊',
                        label: 'Sound effects',
                        value: p.soundOn,
                        onChanged: (v) {
                          scope.service.setSound(v);
                          AudioService.instance.apply(sound: v, music: p.musicOn);
                        },
                      ),
                      const Divider(height: 20, thickness: 1.5, color: Colors.black12),
                      _SwitchRow(
                        key: const Key('music_switch'),
                        emoji: '🎵',
                        label: 'Music',
                        value: p.musicOn,
                        onChanged: (v) {
                          scope.service.setMusic(v);
                          AudioService.instance.apply(sound: p.soundOn, music: v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                CartoonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('About MathQuest', style: AppText.heading()),
                      const SizedBox(height: 6),
                      Text(
                        'MathQuest helps children practise real-life maths: money, time, shapes, patterns and data.\n\n'
                        '• Works fully offline.\n'
                        '• No ads and no purchases.\n'
                        '• Only a nickname is saved, on this device.',
                        style: AppText.body(),
                      ),
                      const SizedBox(height: 6),
                      Text('Version 1.0.0', style: AppText.small(Colors.black54)),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                CartoonButton(
                  label: 'Reset progress',
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.red,
                  onPressed: () => _confirmReset(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.emoji,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String emoji;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 30)),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppText.question())),
        Switch(
          value: value,
          activeThumbColor: AppColors.green,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
