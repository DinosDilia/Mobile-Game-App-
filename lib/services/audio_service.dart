import 'package:audioplayers/audioplayers.dart';

enum Sfx { tap, correct, wrong, coin, star, win }

/// Plays short sound effects and looping background music.
/// Every call is wrapped so a missing audio device can never crash the game.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  bool soundOn = true;
  bool musicOn = true;
  bool _musicStarted = false;

  AudioPlayer? _music;
  final List<AudioPlayer> _effectPlayers = [];
  int _nextPlayer = 0;

  static const _files = {
    Sfx.tap: 'audio/tap.wav',
    Sfx.correct: 'audio/correct.wav',
    Sfx.wrong: 'audio/wrong.wav',
    Sfx.coin: 'audio/coin.wav',
    Sfx.star: 'audio/star.wav',
    Sfx.win: 'audio/win.wav',
  };

  Future<void> play(Sfx effect) async {
    if (!soundOn) return;
    try {
      if (_effectPlayers.isEmpty) {
        for (var i = 0; i < 4; i++) {
          final player = AudioPlayer();
          await player.setPlayerMode(PlayerMode.lowLatency);
          _effectPlayers.add(player);
        }
      }
      final player = _effectPlayers[_nextPlayer++ % _effectPlayers.length];
      await player.stop();
      await player.play(AssetSource(_files[effect]!), volume: 0.8);
    } catch (_) {}
  }

  Future<void> startMusic() async {
    _musicStarted = true;
    if (!musicOn) return;
    try {
      _music ??= AudioPlayer();
      await _music!.setReleaseMode(ReleaseMode.loop);
      await _music!.play(AssetSource('audio/music.wav'), volume: 0.25);
    } catch (_) {}
  }

  Future<void> stopMusic() async {
    try {
      await _music?.stop();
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
