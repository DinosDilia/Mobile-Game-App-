import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum Sfx { tap, correct, wrong, coin, star, win }

/// Plays short sound effects and looping background music.
/// Every call is wrapped so a missing audio device can never crash the game.
///
/// Two things keep it fast and reliable on Android:
/// * Every sound uses "mix with others" focus. Without it each new sound steals
///   audio focus and the music is silenced the first time a button is tapped.
/// * Effects are loaded once at start-up into pools, so a tap plays instantly.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  bool soundOn = true;
  bool musicOn = true;
  bool _musicStarted = false;
  Future<void>? _initFuture;

  AudioPlayer? _music;
  final Map<Sfx, AudioPool> _pools = {};

  static const _files = {
    Sfx.tap: 'audio/tap.wav',
    Sfx.correct: 'audio/correct.wav',
    Sfx.wrong: 'audio/wrong.wav',
    Sfx.coin: 'audio/coin.wav',
    Sfx.star: 'audio/star.wav',
    Sfx.win: 'audio/win.wav',
  };

  /// Loads every effect. Safe to call many times; the work happens once.
  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    try {
      final context = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();
      await AudioPlayer.global.setAudioContext(context);
      for (final entry in _files.entries) {
        _pools[entry.key] = await AudioPool.create(
          source: AssetSource(entry.value),
          maxPlayers: 4,
          minPlayers: 2,
          playerMode: PlayerMode.lowLatency,
          audioContext: context,
        );
      }
      final music = AudioPlayer();
      await music.setAudioContext(context);
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setSource(AssetSource('audio/music.wav'));
      await music.setVolume(0.3);
      _music = music;
    } catch (e) {
      debugPrint('Audio could not start: $e');
    }
  }

  Future<void> play(Sfx effect) async {
    if (!soundOn) return;
    try {
      await init();
      await _pools[effect]?.start(volume: 1.0);
    } catch (e) {
      debugPrint('Sound failed: $e');
    }
  }

  Future<void> startMusic() async {
    _musicStarted = true;
    if (!musicOn) return;
    try {
      await init();
      await _music?.resume();
    } catch (e) {
      debugPrint('Music failed: $e');
    }
  }

  Future<void> stopMusic() async {
    try {
      await _music?.pause();
    } catch (_) {}
  }

  /// Called when the settings change.
  Future<void> apply({required bool sound, required bool music}) async {
    soundOn = sound;
    final musicChanged = musicOn != music;
    musicOn = music;
    if (musicChanged || (music && _musicStarted)) {
      if (music) {
        await startMusic();
      } else {
        await stopMusic();
      }
    }
  }
}
