import 'package:flutter/material.dart';

import '../data/achievements_data.dart';
import '../data/locations_data.dart';
import '../services/app_scope.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_car.dart';
import '../widgets/cartoon_character.dart';
import '../widgets/cartoon_ui.dart';
import 'home_screen.dart';

/// Create or edit the player. Only a nickname and a character are stored:
/// no real name, e-mail, photo or location is ever collected.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _name;
  late int _avatar;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    final p = AppScope.of(context).progress;
    _name = TextEditingController(text: p.profileCreated ? p.nickname : '');
    _avatar = p.avatar;
    _loaded = true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final scope = AppScope.of(context);
    scope.service.createProfile(_name.text, _avatar);
    FocusScope.of(context).unfocus();
    if (widget.firstRun) {
      Navigator.of(context).pushReplacement(gameRoute(const HomeScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved!'), duration: Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final p = scope.progress;
    final totalStars = gameLocations.length * 3;

    return Scaffold(
      body: SkyBackground(
        top: AppColors.sky,
        bottom: AppColors.cream,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (!widget.firstRun)
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.firstRun ? 'Create your explorer' : 'My profile',
                        style: AppText.title().copyWith(fontSize: 28),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CartoonCard(
                  child: Column(
                    children: [
                      Text('Pick your character', style: AppText.heading()),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(kidLooks.length, (i) {
                          final selected = i == _avatar;
                          return GestureDetector(
                            key: Key('avatar_$i'),
                            onTap: () {
                              AudioService.instance.play(Sfx.tap);
                              setState(() => _avatar = i);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: selected ? AppColors.yellow : Colors.transparent,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected ? AppColors.ink : Colors.transparent,
                                  width: kOutline,
                                ),
                              ),
                              child: CartoonKid(look: i, size: 66),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _name,
                        maxLength: 12,
                        textCapitalization: TextCapitalization.words,
                        style: AppText.heading(),
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: 'Your nickname',
                          counterText: '',
                          filled: true,
                          fillColor: const Color(0xFFFFF8E8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.ink, width: 2.5),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.ink, width: 2.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Use a nickname, not your real name.', style: AppText.small(Colors.black54)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                CartoonButton(
                  label: widget.firstRun ? "Let's start!" : 'Save',
                  icon: Icons.check_rounded,
                  color: AppColors.green,
                  onPressed: _save,
                ),
                if (!widget.firstRun) ...[
                  const SizedBox(height: 20),
                  CartoonCard(
                    child: Column(
                      children: [
                        Text('My journey', style: AppText.heading()),
                        const SizedBox(height: 10),
                        _StatRow('Current level', 'Level ${p.nextLevel(gameLocations.length)}'),
                        _StatRow('Stars', '⭐ ${p.totalStars} / $totalStars'),
                        _StatRow('Points', '${p.points}'),
                        _StatRow('Coins', '🪙 ${p.coins}'),
                        _StatRow('Completed levels', '${p.completedLevels} / ${gameLocations.length}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  CartoonCard(
                    child: Column(
                      children: [
                        Text('Garage', style: AppText.heading()),
                        Text('Spend coins on a new car colour!', style: AppText.small(Colors.black54)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: List.generate(carStyles.length, (i) => _CarTile(index: i)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.body()),
          Text(value, style: AppText.body().copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _CarTile extends StatelessWidget {
  const _CarTile({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final p = scope.progress;
    final style = carStyles[index];
    final owned = p.ownedCars.contains(index);
    final selected = p.selectedCar == index;
    return GestureDetector(
      key: Key('car_$index'),
      onTap: () {
        final ok = scope.service.buyOrSelectCar(index);
        if (ok) {
          AudioService.instance.play(owned ? Sfx.tap : Sfx.coin);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('You need ${style.cost - p.coins} more coins. Keep travelling to collect them!'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.yellow : const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.ink, width: selected ? kOutline : 2),
        ),
        child: Column(
          children: [
            CartoonCar(color: style.color, width: 70),
            const SizedBox(height: 2),
            Text(
              selected ? 'In use' : (owned ? 'Use' : '🪙 ${style.cost}'),
              style: AppText.small().copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
