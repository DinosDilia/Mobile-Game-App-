import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/achievements_data.dart';
import '../game_logic/level_session.dart';
import '../models/player_progress.dart';
import '../widgets/cartoon_character.dart';

/// Holds the player's progress, saves it locally and notifies the UI.
class ProgressService extends ChangeNotifier {
  ProgressService({SharedPreferences? preferences, PlayerProgress? initial})
      : _prefs = preferences,
        progress = initial ?? PlayerProgress();

  static const storageKey = 'mathquest_progress_v1';

  SharedPreferences? _prefs;
  PlayerProgress progress;

  static Future<ProgressService> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(storageKey);
    PlayerProgress? progress;
    if (saved != null) {
      try {
        progress = PlayerProgress.decode(saved);
      } catch (_) {
        progress = null; // Corrupted save: start fresh rather than crash.
      }
    }
    return ProgressService(preferences: prefs, initial: progress);
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(storageKey, progress.encode());
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  void createProfile(String nickname, int avatar) {
    final cleaned = nickname.trim();
    progress.nickname = cleaned.isEmpty ? 'Explorer' : cleaned;
    if (progress.ownedAvatars.contains(avatar)) progress.avatar = avatar;
    progress.profileCreated = true;
    _changed();
  }

  /// Applies a finished level. Returns achievements that were just earned.
  List<Achievement> applyLevelResult(LevelResult result) {
    final p = progress;
    final bestStars = p.levelStars[result.locationId] ?? 0;
    if (result.stars > bestStars) p.levelStars[result.locationId] = result.stars;
    if (!p.levelStars.containsKey(result.locationId)) {
      p.levelStars[result.locationId] = result.stars;
    }
    final bestPoints = p.levelBestPoints[result.locationId] ?? 0;
    if (result.points > bestPoints) p.levelBestPoints[result.locationId] = result.points;

    p.points += result.points;
    p.coins += result.coins;
    p.correctAnswers += result.correct;
    p.firstTryCorrect += result.firstTry;
    p.hintsUsed += result.hintsUsed;
    p.levelsPlayed += 1;
    result.categoryCorrect.forEach((category, count) {
      p.categoryCorrect.update(category, (v) => v + count, ifAbsent: () => count);
    });

    final earned = _awardAchievements();
    _changed();
    return earned;
  }

  List<Achievement> _awardAchievements() {
    final earned = <Achievement>[];
    for (final a in allAchievements) {
      if (!progress.achievements.contains(a.id) && a.isEarned(progress)) {
        progress.achievements.add(a.id);
        earned.add(a);
      }
    }
    return earned;
  }

  void addCoins(int amount) {
    if (amount <= 0) return;
    progress.coins += amount;
    _awardAchievements();
    _changed();
  }

  List<Achievement> recordQuickChallengeWin() {
    progress.quickChallengesWon += 1;
    progress.coins += 5;
    final earned = _awardAchievements();
    _changed();
    return earned;
  }

  /// Buys a character with coins. Returns false when the player cannot afford it.
  /// Already owned characters return true and cost nothing.
  bool buyAvatar(int index) {
    if (index < 0 || index >= kidLooks.length) return false;
    if (!progress.ownedAvatars.contains(index)) {
      final cost = kidLooks[index].cost;
      if (progress.coins < cost) return false;
      progress.coins -= cost;
      progress.ownedAvatars.add(index);
      _changed();
    }
    return true;
  }

  /// Buys a car type with coins, or selects it if already owned.
  /// Returns false when the player cannot afford it.
  bool buyOrSelectCar(int index) {
    if (index < 0 || index >= carStyles.length) return false;
    if (!progress.ownedCars.contains(index)) {
      final cost = carStyles[index].cost;
      if (progress.coins < cost) return false;
      progress.coins -= cost;
      progress.ownedCars.add(index);
    }
    progress.selectedCar = index;
    _awardAchievements();
    _changed();
    return true;
  }

  /// Chooses to travel on foot even though the player owns cars.
  void walkOnFoot() {
    progress.selectedCar = -1;
    _changed();
  }

  /// Paints the car currently in use. Free, and other cars keep their own colour.
  void setCarColor(int index) {
    if (index < 0 || index >= carColors.length || !progress.usesCar) return;
    progress.carPaint[progress.selectedCar] = index;
    _changed();
  }

  void setSound(bool value) {
    progress.soundOn = value;
    _changed();
  }

  void setMusic(bool value) {
    progress.musicOn = value;
    _changed();
  }

  /// Wipes all progress but keeps the sound settings.
  void reset() {
    final sound = progress.soundOn;
    final music = progress.musicOn;
    progress = PlayerProgress(soundOn: sound, musicOn: music);
    _changed();
  }
}
