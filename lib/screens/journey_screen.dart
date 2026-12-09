import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/achievements_data.dart';
import '../game_logic/quick_challenge.dart';
import '../models/game_location.dart';
import '../services/app_scope.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cartoon_car.dart';
import '../widgets/cartoon_character.dart';
import '../widgets/cartoon_ui.dart';
import 'level_intro.dart';

/// The between-level activity.
///
/// With a car:
/// 1. The car drives in and parks, and the driver hops out.
/// 2. The child taps coins. The character walks to each one (in the order tapped)
///    and jumps so their head bumps the coin.
/// 3. After the last coin the character walks back, hops into the car and the car
///    drives to the end of the road.
/// 4. The destination unlocks and an optional quick challenge is offered.
///
/// Before the player has bought a car, the character simply walks in, collects
/// the tapped coins, and walks on to the destination.
class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key, required this.from, required this.to});

  final GameLocation from;
  final GameLocation to;

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

enum _Phase {
  // With a car
  driveIn,
  exiting,
  collecting,
  returning,
  boarding,
  driveOut,
  arrived,
  // On foot (no car bought yet): the character just walks
  walkIn,
  walkOut,
}

class _JourneyScreenState extends State<JourneyScreen>
    with SingleTickerProviderStateMixin {
  // Scene layout (logical pixels, measured from the bottom of the scene).
  static const _carW = 110.0;
  static const _kidSize = 56.0;
  static const _kidFeet = 34.0;
  static const _headTop = _kidFeet + _kidSize * 0.9;
  static const _coinBox = 52.0;

  /// Where each coin sits along the road (0..1 of the width) and its height.
  static const _coinFractions = [0.32, 0.44, 0.56, 0.68, 0.80];
  static const _coinBottoms = [118.0, 150.0, 118.0, 150.0, 118.0];

  /// Coins each collected coin is worth. They are added to the wallet on arrival.
  static const _coinValue = 2;

  static const _parkX = 0.0;
  static const _doorX =
      _parkX + _carW + 22; // where the kid stands next to the car
  static const _walkSpeed = 170.0; // pixels per second
  static const _jumpSeconds = 0.6;

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _width = 360;

  /// Players who have not bought a car yet travel on foot.
  late bool _hasCar;
  bool _modeChosen = false;

  _Phase _phase = _Phase.driveIn;
  double _phaseTime = 0;
  double _carX = -_carW;
  double _scroll = 0; // distance driven, moves the hills and road marks
  double _wheel = 0;

  double _kidX = _doorX;
  double _kidLift = 0;
  double _kidOpacity = 0;
  double _walk = 0;
  bool _walking = false;

  final List<int> _queue = [];
  final Set<int> _queued = {};
  final Set<int> _collected = {};
  int? _target;
  double _jump = -1; // < 0 when not jumping, otherwise 0..1
  bool _jumpHit = false;

  bool _challengeWon = false;
  int _coinsEarned = 0;

  bool get _arrived => _phase == _Phase.arrived;

  /// How far along the route map the little car is (0 = start, 1 = destination).
  double get _routeProgress {
    switch (_phase) {
      case _Phase.driveIn:
      case _Phase.exiting:
      case _Phase.walkIn:
        return 0;
      case _Phase.walkOut:
        return 0.7 +
            0.3 *
                ((_kidX - _width * 0.16) / (_width + _kidSize - _width * 0.16))
                    .clamp(0.0, 1.0);
      case _Phase.collecting:
        return 0.7 * _collected.length / _coinFractions.length;
      case _Phase.returning:
      case _Phase.boarding:
        return 0.7;
      case _Phase.driveOut:
        return 0.7 + 0.3 * (_phaseTime / 2.0).clamp(0.0, 1.0);
      case _Phase.arrived:
        return 1;
    }
  }

  double _coinX(int i) => _coinFractions[i] * _width;

  /// How high the kid must jump so their head reaches the coin.
  double _apex(int i) => (_coinBottoms[i] + _coinBox / 2 - 12) - _headTop;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_modeChosen) return;
    _modeChosen = true;
    _hasCar = AppScope.of(context).progress.usesCar;
    if (!_hasCar) {
      _phase = _Phase.walkIn;
      _kidX = -_kidSize;
      _kidOpacity = 1;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _setPhase(_Phase phase) {
    _phase = phase;
    _phaseTime = 0;
  }

  void _moveCar(double x) {
    final delta = x - _carX;
    _carX = x;
    _scroll += delta;
    _wheel += delta / 11;
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    if (_arrived) return;
    _phaseTime += dt;
    _walking = false;

    switch (_phase) {
      case _Phase.driveIn:
        const seconds = 1.4;
        final u = (_phaseTime / seconds).clamp(0.0, 1.0);
        _moveCar(-_carW + (_parkX + _carW) * Curves.easeOut.transform(u));
        if (u >= 1) {
          _kidX = _doorX;
          _setPhase(_Phase.exiting);
        }
      case _Phase.exiting:
        const seconds = 0.45;
        final u = (_phaseTime / seconds).clamp(0.0, 1.0);
        _kidOpacity = u;
        _kidX = _carX + _carW * 0.45 + (_doorX - (_carX + _carW * 0.45)) * u;
        _kidLift = 40 * 4 * u * (1 - u);
        if (u >= 1) {
          _kidLift = 0;
          _setPhase(_Phase.collecting);
        }
      case _Phase.collecting:
        _collecting(dt);
      case _Phase.returning:
        _walking = true;
        _walkToward(_doorX, 190, dt);
        if ((_kidX - _doorX).abs() < 1) _setPhase(_Phase.boarding);
      case _Phase.boarding:
        const seconds = 0.4;
        final u = (_phaseTime / seconds).clamp(0.0, 1.0);
        _kidOpacity = 1 - u;
        _kidLift = 26 * u;
        _kidX = _doorX + (_carX + _carW * 0.45 - _doorX) * u;
        if (u >= 1) _setPhase(_Phase.driveOut);
      case _Phase.driveOut:
        const seconds = 2.0;
        final u = (_phaseTime / seconds).clamp(0.0, 1.0);
        _moveCar(_parkX + (_width + 30 - _parkX) * Curves.easeIn.transform(u));
        if (u >= 1) _arrive();
      case _Phase.walkIn:
        // The character walks in from the left edge to the starting spot.
        _walking = true;
        final startX = _width * 0.16;
        final before = _kidX;
        _walkToward(startX, 150, dt);
        _scroll += _kidX - before;
        if ((_kidX - startX).abs() < 1) _setPhase(_Phase.collecting);
      case _Phase.walkOut:
        // After the last coin the character walks off to the next stop.
        _walking = true;
        final before = _kidX;
        _walkToward(_width + _kidSize, 190, dt);
        _scroll += _kidX - before;
        if (_kidX >= _width + _kidSize - 1) _arrive();
      case _Phase.arrived:
        break;
    }
    if (mounted) setState(() {});
  }

  void _walkToward(double x, double speed, double dt) {
    final dx = x - _kidX;
    final step = speed * dt;
    _kidX = dx.abs() <= step ? x : _kidX + dx.sign * step;
    _walk += dt * 14;
  }

  void _collecting(double dt) {
    if (_jump >= 0) {
      _jump += dt / _jumpSeconds;
      final u = _jump.clamp(0.0, 1.0);
      _kidLift = _apex(_target!) * 4 * u * (1 - u);
      if (!_jumpHit && u >= 0.5) {
        _jumpHit = true;
        _collect(_target!);
      }
      if (_jump >= 1) {
        _jump = -1;
        _kidLift = 0;
        _target = null;
      }
      return;
    }
    if (_target == null && _queue.isNotEmpty) _target = _queue.removeAt(0);
    final target = _target;
    if (target != null) {
      _walking = true;
      _walkToward(_coinX(target), _walkSpeed, dt);
      if ((_kidX - _coinX(target)).abs() < 1) {
        _jump = 0;
        _jumpHit = false;
      }
      return;
    }
    if (_collected.length == _coinFractions.length) {
      _setPhase(_hasCar ? _Phase.returning : _Phase.walkOut);
    }
  }

  void _collect(int i) {
    _queued.remove(i);
    _collected.add(i);
    AudioService.instance.play(Sfx.coin);
  }

  void _onCoinTap(int i) {
    if (_collected.contains(i) || _queued.contains(i)) return;
    final canQueue =
        _phase == _Phase.driveIn ||
        _phase == _Phase.exiting ||
        _phase == _Phase.collecting ||
        _phase == _Phase.walkIn;
    if (!canQueue) return;
    AudioService.instance.play(Sfx.tap);
    _queued.add(i);
    _queue.add(i);
  }

  void _arrive() {
    if (_arrived || !mounted) return;
    // Collected coins are worth 2 each; coins left behind (when the child
    // skips) are worth 1 each, so skipping is never a loss.
    final left = _coinFractions.length - _collected.length;
    _coinsEarned = _collected.length * _coinValue + left;
    AppScope.of(context).service.addCoins(_coinsEarned);
    AudioService.instance.play(Sfx.star);
    _phase = _Phase.arrived;
    _ticker.stop();
    setState(() {});
  }

  void _skip() {
    _carX = _width - _carW - 20;
    _kidOpacity = 0;
    _arrive();
  }

  Future<void> _quickChallenge() async {
    final won = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) =>
          _QuickChallengeSheet(challenge: QuickChallenge.generate()),
    );
    if (won == true && mounted) {
      final service = AppScope.of(context).service;
      final before = service.progress.coins;
      service.recordQuickChallengeWin();
      final gained = service.progress.coins - before;
      AudioService.instance.play(Sfx.coin);
      setState(() => _challengeWon = true);
      _showCoinMessage(gained);
    }
  }

  void _showCoinMessage(int gained) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 3),
          content: Text(
            'Successfully gained extra $gained coins! 🪙',
            style: AppText.body(
              Colors.white,
            ).copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
        ),
      );
  }

  String get _hint {
    switch (_phase) {
      case _Phase.driveIn:
      case _Phase.exiting:
      case _Phase.collecting:
      case _Phase.walkIn:
        return 'Tap the coins! 🪙';
      case _Phase.returning:
      case _Phase.boarding:
        return 'All done! Back to the car...';
      case _Phase.driveOut:
      case _Phase.walkOut:
        return 'Off we go!';
      case _Phase.arrived:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final carColor = carColors[progress.carColor % carColors.length].color;
    final driverInCar =
        _phase == _Phase.driveIn || _phase == _Phase.driveOut || _arrived;

    return Scaffold(
      body: SkyBackground(
        top: widget.from.skyTop,
        bottom: widget.to.skyTop,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _arrived
                            ? 'You made it!'
                            : 'Travelling to ${widget.to.name}...',
                        style: AppText.heading(),
                      ),
                    ),
                    StatChip(emoji: '🪙', value: '${progress.coins}'),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    _width = box.maxWidth;
                    return Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        // Rolling hills and road move only while the car drives
                        Positioned(
                          left: -((_scroll * 0.4) % 220),
                          right: -220,
                          bottom: 110,
                          height: 120,
                          child: const CustomPaint(painter: _HillsPainter()),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 120,
                          child: CustomPaint(
                            painter: _RoadPainter(_scroll / 400),
                          ),
                        ),
                        // Route map in the sky: from where, to where
                        Positioned(
                          top: 130,
                          left: 22,
                          right: 22,
                          child: _RouteMap(
                            from: widget.from,
                            to: widget.to,
                            progress: _routeProgress,
                          ),
                        ),
                        // Coins
                        for (var i = 0; i < _coinFractions.length; i++)
                          if (!_collected.contains(i))
                            Positioned(
                              left: _coinX(i) - _coinBox / 2,
                              bottom: _coinBottoms[i],
                              child: _CoinButton(
                                key: Key('coin_$i'),
                                queued: _queued.contains(i),
                                onTap: () => _onCoinTap(i),
                              ),
                            )
                          else
                            Positioned(
                              left: _coinX(i) - 20,
                              bottom: _coinBottoms[i] + 40,
                              child:
                                  Text(
                                        '+$_coinValue',
                                        style: AppText.heading(
                                          AppColors.orange,
                                        ),
                                      )
                                      .animate()
                                      .moveY(
                                        begin: 0,
                                        end: -34,
                                        duration: 700.ms,
                                      )
                                      .fadeOut(delay: 350.ms, duration: 350.ms),
                            ),
                        // Car (the driver is only inside while it is driving).
                        // Players without a car walk instead, so no car is drawn.
                        if (_hasCar)
                          Positioned(
                            left: _carX,
                            bottom: 36,
                            child: CartoonCar(
                              color: carColor,
                              shape: progress.selectedCar,
                              width: _carW,
                              wheelTurn: _wheel,
                              driver: driverInCar
                                  ? CartoonKid(look: progress.avatar, size: 36)
                                  : null,
                            ),
                          ),
                        // The character, walking and jumping for coins
                        if (_kidOpacity > 0 && !_arrived)
                          Positioned(
                            left: _kidX - _kidSize / 2,
                            bottom:
                                _kidFeet +
                                _kidLift +
                                (_walking ? math.sin(_walk).abs() * 4 : 0),
                            child: Opacity(
                              opacity: _kidOpacity.clamp(0.0, 1.0),
                              child: CartoonKid(
                                look: progress.avatar,
                                size: _kidSize,
                                walk: _walking ? _walk : 0,
                              ),
                            ),
                          ),
                        if (!_arrived && _hint.isNotEmpty)
                          Positioned(
                            top: 26,
                            left: 0,
                            right: 0,
                            child: Center(
                              child:
                                  Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            22,
                                          ),
                                          border: Border.all(
                                            color: AppColors.ink,
                                            width: 3,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: AppColors.ink,
                                              offset: Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          _hint,
                                          style: AppText.heading(),
                                        ),
                                      )
                                      .animate(
                                        onPlay: (c) => c.repeat(reverse: true),
                                      )
                                      .scale(
                                        begin: const Offset(1, 1),
                                        end: const Offset(1.05, 1.05),
                                        duration: 800.ms,
                                        curve: Curves.easeInOut,
                                      ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              if (_arrived) _arrivalCard() else _skipBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skipBar() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    child: CartoonButton(
      label: 'Skip',
      icon: Icons.fast_forward_rounded,
      color: Colors.white,
      textColor: AppColors.ink,
      compact: true,
      onPressed: _skip,
    ),
  );

  Widget _arrivalCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child:
          CartoonCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🔓 New destination unlocked!',
                      style: AppText.small().copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${widget.to.emoji} ${widget.to.name}',
                      style: AppText.title().copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Coins collected on the road: 🪙 $_coinsEarned',
                      style: AppText.body(),
                    ),
                    const SizedBox(height: 12),
                    CartoonButton(
                      label: 'Start Level ${widget.to.id}',
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.green,
                      onPressed: () =>
                          openLevel(context, widget.to, replace: true),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: CartoonButton(
                            label: _challengeWon
                                ? 'Done! ✓'
                                : 'Quick challenge +5🪙',
                            color: AppColors.purple,
                            compact: true,
                            onPressed: _challengeWon ? null : _quickChallenge,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CartoonButton(
                            label: 'Back',
                            color: AppColors.blue,
                            compact: true,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
              .animate()
              .slideY(begin: 0.4, duration: 400.ms, curve: Curves.easeOutBack)
              .fadeIn(),
    );
  }
}

/// A small map: where we left, where we are going, and a line that fills in as we travel.
class _RouteMap extends StatelessWidget {
  const _RouteMap({
    required this.from,
    required this.to,
    required this.progress,
  });

  final GameLocation from;
  final GameLocation to;
  final double progress;

  static const _node = 58.0;

  /// Room above the circles for the "Next stop" label.
  static const _top = 40.0;

  Widget _stop(GameLocation place, {required bool reached}) {
    return SizedBox(
      width: 132,
      child: Column(
        children: [
          Container(
            width: _node,
            height: _node,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: reached ? AppColors.green : AppColors.ink,
                width: reached ? 5 : 3,
              ),
            ),
            child: Text(place.emoji, style: const TextStyle(fontSize: 30)),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                place.name,
                style: AppText.small().copyWith(fontWeight: FontWeight.w700),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _top + 78,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          // The line runs between the centres of the two circles.
          final start = 66.0;
          final end = w - 66.0;
          const lineY = _top + _node / 2;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RouteLinePainter(start, end, lineY, progress),
                ),
              ),
              Positioned(left: 0, top: _top, child: _stop(from, reached: true)),
              Positioned(
                right: 0,
                top: _top,
                child: _stop(to, reached: progress >= 1),
              ),
              // "Next stop" label above the destination
              Positioned(
                right: 0,
                top: 0,
                width: 132,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.ink, width: 2.5),
                    ),
                    child: Text(
                      'Next stop',
                      style: AppText.small(
                        Colors.white,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  _RouteLinePainter(this.start, this.end, this.y, this.progress);
  final double start;
  final double end;
  final double y;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final done = start + (end - start) * progress;
    const dash = 9.0;
    const gap = 7.0;
    for (var x = start; x < end; x += dash + gap) {
      final travelled = x < done;
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dash).clamp(start, end), y),
        Paint()
          ..color = travelled ? AppColors.green : AppColors.ink
          ..strokeWidth = travelled ? 6 : 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RouteLinePainter old) =>
      old.progress != progress || old.end != end;
}

class _CoinButton extends StatelessWidget {
  const _CoinButton({super.key, required this.onTap, this.queued = false});
  final VoidCallback onTap;

  /// True once tapped: the character is on the way to collect it.
  final bool queued;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child:
          Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: queued ? AppColors.green : AppColors.ink,
                      width: queued ? 5 : 3,
                    ),
                  ),
                  child: Text(
                    'RM',
                    style: AppText.small().copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -8, duration: 600.ms),
    );
  }
}

class _QuickChallengeSheet extends StatefulWidget {
  const _QuickChallengeSheet({required this.challenge});
  final QuickChallenge challenge;

  @override
  State<_QuickChallengeSheet> createState() => _QuickChallengeSheetState();
}

class _QuickChallengeSheetState extends State<_QuickChallengeSheet> {
  final Set<String> _wrong = {};

  @override
  Widget build(BuildContext context) {
    final c = widget.challenge;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: CartoonCard(
          color: const Color(0xFFEDE7FF),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('⚡ Quick challenge', style: AppText.heading()),
              const SizedBox(height: 10),
              Text(
                c.prompt,
                style: AppText.question(),
                textAlign: TextAlign.center,
              ),
              if (c.visual.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  c.visual,
                  style: AppText.title(),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final option in c.options)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: GestureDetector(
                        key: Key('quick_$option'),
                        onTap: _wrong.contains(option)
                            ? null
                            : () {
                                if (option == c.answer) {
                                  Navigator.pop(context, true);
                                } else {
                                  AudioService.instance.play(Sfx.wrong);
                                  setState(() => _wrong.add(option));
                                }
                              },
                        child: Container(
                          width: 84,
                          height: 70,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _wrong.contains(option)
                                ? Colors.grey.shade300
                                : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.ink, width: 3),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.ink,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(option, style: AppText.title()),
                        ),
                      ),
                    ),
                ],
              ),
              if (_wrong.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('Not quite, try another one!', style: AppText.body()),
              ],
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Skip', style: AppText.body(Colors.black54)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF8EDB8B);
    final outline = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final path = Path()..moveTo(0, size.height);
    const step = 220.0;
    for (var x = 0.0; x < size.width; x += step) {
      path.quadraticBezierTo(
        x + step / 2,
        size.height * 0.1,
        x + step,
        size.height,
      );
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawPath(path, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF6B6F85),
    );
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, 0),
      Paint()
        ..color = AppColors.ink
        ..strokeWidth = 6,
    );
    final dash = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final offset = -(progress * 400) % 70;
    for (var x = offset; x < size.width; x += 70) {
      canvas.drawLine(
        Offset(x, size.height * 0.62),
        Offset(x + 36, size.height * 0.62),
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
