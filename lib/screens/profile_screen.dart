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
    // Start with the chosen character in view (the row scrolls sideways).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_avatarScroll.hasClients) return;
      final owned = [
        for (var i = 0; i < kidLooks.length; i++)
          if (p.ownedAvatars.contains(i)) i,
      ];
      final position = owned.indexOf(_avatar).clamp(0, owned.length);
      _avatarScroll.jumpTo(
        (position * (_avatarTileWidth + 8.0) - 60).clamp(
          0.0,
          _avatarScroll.position.maxScrollExtent,
        ),
      );
    });
  }

  static const _avatarTileWidth = 76.0;
  final ScrollController _avatarScroll = ScrollController();

  @override
  void dispose() {
    _name.dispose();
    _avatarScroll.dispose();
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

  /// Only characters the player owns are shown. New ones are bought in the Store.
  Widget _avatarTile(int i) {
    final look = kidLooks[i];
    final selected = i == _avatar;
    return GestureDetector(
      key: Key('avatar_$i'),
      onTap: () {
        AudioService.instance.play(Sfx.tap);
        setState(() => _avatar = i);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 76,
        padding: const EdgeInsets.fromLTRB(2, 2, 2, 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.yellow : const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.ink,
            width: selected ? kOutline : 2,
          ),
        ),
        child: Column(
          children: [
            CartoonKid(look: i, size: 62),
            Text(
              look.name,
              style: AppText.small().copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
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
                      if (!widget.firstRun)
                        Text(
                          p.ownedAvatars.length > 3
                              ? 'Swipe to choose. Buy more in the Store below!'
                              : 'Buy more in the Store below!',
                          style: AppText.small(Colors.black54),
                          textAlign: TextAlign.center,
                        ),
                      const SizedBox(height: 10),
                      // One row that swipes sideways, so the characters never stack up.
                      LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          controller: _avatarScroll,
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minWidth: box.maxWidth),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < kidLooks.length; i++)
                                  if (p.ownedAvatars.contains(i))
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: _avatarTile(i),
                                    ),
                              ],
                            ),
                          ),
                        ),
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
                            borderSide: const BorderSide(
                              color: AppColors.ink,
                              width: 2.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.ink,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Use a nickname, not your real name.',
                        style: AppText.small(Colors.black54),
                      ),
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
                        _StatRow(
                          'Current level',
                          'Level ${p.nextLevel(gameLocations.length)}',
                        ),
                        _StatRow('Stars', '⭐ ${p.totalStars} / $totalStars'),
                        _StatRow('Points', '${p.points}'),
                        _StatRow('Coins', '🪙 ${p.coins}'),
                        _StatRow(
                          'Completed levels',
                          '${p.completedLevels} / ${gameLocations.length}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  CartoonCard(
                    child: Column(
                      children: [
                        Text('My car', style: AppText.heading()),
                        const SizedBox(height: 10),
                        if (!p.hasCar)
                          Text(
                            'You travel on foot for now. Collect coins on your journeys, then buy your first car in the Store below!',
                            style: AppText.body(),
                            textAlign: TextAlign.center,
                          )
                        else ...[
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: [
                              // Walk first, then cars in the order they were bought
                              // (newest on the right).
                              const _WalkTile(),
                              for (final i in p.ownedCars) _MyCarTile(index: i),
                            ],
                          ),
                          if (p.usesCar) ...[
                            const SizedBox(height: 14),
                            Text(
                              'Colour',
                              style: AppText.body().copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: [
                                for (var i = 0; i < carColors.length; i++)
                                  _ColourDot(index: i),
                              ],
                            ),
                          ] else ...[
                            const SizedBox(height: 10),
                            Text(
                              'You are travelling on foot. Pick a car to drive again!',
                              style: AppText.small(Colors.black54),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _StoreCard(),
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
          Text(
            value,
            style: AppText.body().copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Owned cars only: tap to drive it on the journey.
/// "No car": the character walks on the journeys, even if cars are owned.
class _WalkTile extends StatelessWidget {
  const _WalkTile();

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final selected = !scope.progress.usesCar;
    return GestureDetector(
      key: const Key('mywalk'),
      onTap: () {
        scope.service.walkOnFoot();
        AudioService.instance.play(Sfx.tap);
      },
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.yellow : const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.ink,
            width: selected ? kOutline : 2,
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 43,
              child: CartoonKid(look: scope.progress.avatar, size: 52, walk: 0),
            ),
            const SizedBox(height: 2),
            Text('Walk', style: AppText.small(), textAlign: TextAlign.center),
            Text(
              selected ? 'In use' : 'Use',
              style: AppText.small().copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyCarTile extends StatelessWidget {
  const _MyCarTile({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final selected = scope.progress.selectedCar == index;
    return GestureDetector(
      key: Key('mycar_$index'),
      onTap: () {
        scope.service.buyOrSelectCar(
          index,
        ); // already owned, so this only selects it
        AudioService.instance.play(Sfx.tap);
      },
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.yellow : const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.ink,
            width: selected ? kOutline : 2,
          ),
        ),
        child: Column(
          children: [
            CartoonCar(
              color: carColors[scope.progress.paintOf(index)].color,
              shape: index,
              width: 70,
            ),
            const SizedBox(height: 2),
            Text(
              carStyles[index].name,
              style: AppText.small(),
              textAlign: TextAlign.center,
            ),
            Text(
              selected ? 'In use' : 'Use',
              style: AppText.small().copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// One paint colour. Tapping it repaints the car for free.
class _ColourDot extends StatelessWidget {
  const _ColourDot({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final selected = scope.progress.carColor == index;
    return GestureDetector(
      key: Key('colour_$index'),
      onTap: () {
        scope.service.setCarColor(index);
        AudioService.instance.play(Sfx.tap);
      },
      child: Tooltip(
        message: carColors[index].name,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: carColors[index].color,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: selected ? 4 : 2),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
              : null,
        ),
      ),
    );
  }
}

/// The one place to spend coins: two categories, cars and characters.
class _StoreCard extends StatefulWidget {
  const _StoreCard();

  @override
  State<_StoreCard> createState() => _StoreCardState();
}

class _StoreCardState extends State<_StoreCard> {
  bool _showCars = true;

  Widget _tab(String label, bool active, VoidCallback onTap, Key key) {
    return Expanded(
      child: GestureDetector(
        key: key,
        onTap: () {
          AudioService.instance.play(Sfx.tap);
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.yellow : const Color(0xFFFFF8E8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.ink,
              width: active ? kOutline : 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppText.body().copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  void _buy(String name, int cost, bool Function() purchase) {
    final scope = AppScope.of(context);
    final missing = cost - scope.progress.coins;
    if (purchase()) {
      AudioService.instance.play(Sfx.coin);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You got $name!'),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You need $missing more coins. Keep travelling to collect them!',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final p = scope.progress;
    return CartoonCard(
      child: Column(
        children: [
          Text('Store', style: AppText.heading()),
          Text(
            'Spend your coins! You have 🪙 ${p.coins}',
            style: AppText.small(Colors.black54),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _tab(
                '🚗 Cars',
                _showCars,
                () => setState(() => _showCars = true),
                const Key('store_tab_cars'),
              ),
              const SizedBox(width: 10),
              _tab(
                '🙂 Characters',
                !_showCars,
                () => setState(() => _showCars = false),
                const Key('store_tab_characters'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: _showCars
                ? [
                    for (var i = 0; i < carStyles.length; i++)
                      _StoreItem(
                        key: Key('store_car_$i'),
                        owned: p.ownedCars.contains(i),
                        cost: carStyles[i].cost,
                        label: carStyles[i].name,
                        picture: CartoonCar(
                          color: carColors[p.paintOf(i)].color,
                          shape: i,
                          width: 70,
                        ),
                        onBuy: () =>
                            _buy(carStyles[i].name, carStyles[i].cost, () {
                              if (p.ownedCars.contains(i)) return true;
                              return scope.service.buyOrSelectCar(i);
                            }),
                      ),
                  ]
                : [
                    for (var i = 0; i < kidLooks.length; i++)
                      if (kidLooks[i].cost > 0)
                        _StoreItem(
                          key: Key('store_avatar_$i'),
                          owned: p.ownedAvatars.contains(i),
                          cost: kidLooks[i].cost,
                          label: kidLooks[i].name,
                          picture: CartoonKid(look: i, size: 62),
                          onBuy: () => _buy(
                            kidLooks[i].name,
                            kidLooks[i].cost,
                            () => scope.service.buyAvatar(i),
                          ),
                        ),
                  ],
          ),
        ],
      ),
    );
  }
}

class _StoreItem extends StatelessWidget {
  const _StoreItem({
    super.key,
    required this.owned,
    required this.cost,
    required this.picture,
    required this.onBuy,
    this.label,
  });

  final bool owned;
  final int cost;
  final Widget picture;
  final VoidCallback onBuy;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: owned ? null : onBuy,
      child: Container(
        width: 96,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: owned ? const Color(0xFFE3F6E8) : const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.ink, width: 2),
        ),
        child: Column(
          children: [
            picture,
            if (label != null) Text(label!, style: AppText.small()),
            Text(
              owned ? '✅ Owned' : '🪙 $cost',
              style: AppText.small().copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
