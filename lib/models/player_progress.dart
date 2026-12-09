import 'dart:convert';

import '../data/achievements_data.dart';

/// Everything the game remembers about the player. Stored locally only.
/// We keep a nickname and nothing else personal.
class PlayerProgress {
  PlayerProgress({
    this.nickname = 'Explorer',
    this.avatar = 0,
    this.profileCreated = false,
    this.points = 0,
    this.coins = 0,
    Map<int, int>? levelStars,
    Map<int, int>? levelBestPoints,
    Set<String>? achievements,
    Map<String, int>? categoryCorrect,
    Set<int>? ownedCars,
    Set<int>? ownedAvatars,
    this.selectedCar = 0,
    Map<int, int>? carPaint,
    this.correctAnswers = 0,
    this.firstTryCorrect = 0,
    this.hintsUsed = 0,
    this.levelsPlayed = 0,
    this.quickChallengesWon = 0,
    this.soundOn = true,
    this.musicOn = true,
  })  : levelStars = levelStars ?? {},
        levelBestPoints = levelBestPoints ?? {},
        achievements = achievements ?? {},
        categoryCorrect = categoryCorrect ?? {},
        ownedCars = ownedCars ?? {},
        ownedAvatars = ownedAvatars ?? {0, 1, 2, 3},
        carPaint = carPaint ?? {};

  String nickname;
  int avatar;
  bool profileCreated;
  int points;
  int coins;

  /// Best stars (1-3) per completed location id.
  final Map<int, int> levelStars;
  final Map<int, int> levelBestPoints;
  final Set<String> achievements;

  /// Correct answers per category name (e.g. "quantity").
  final Map<String, int> categoryCorrect;
  /// Car types owned. New players start with none and travel on foot.
  final Set<int> ownedCars;

  bool get hasCar => ownedCars.isNotEmpty;

  /// True when the player owns a car AND has chosen to drive it. The player can
  /// also choose to walk (selectedCar = -1) even after buying cars.
  bool get usesCar => ownedCars.contains(selectedCar);

  /// Characters the player owns. 0-3 are free; the rest are bought with coins.
  final Set<int> ownedAvatars;
  /// Index into `carStyles` (the car type in use), or -1 to travel on foot.
  int selectedCar;

  /// Paint colour (index into `carColors`) chosen for each car type. Painting is free.
  /// Cars that were never painted use their own starting colour, see [paintOf].
  final Map<int, int> carPaint;

  int paintOf(int car) => carPaint[car] ?? car % carColors.length;

  /// Colour of the car currently in use.
  int get carColor => paintOf(selectedCar);
  int correctAnswers;
  int firstTryCorrect;
  int hintsUsed;
  int levelsPlayed;
  int quickChallengesWon;
  bool soundOn;
  bool musicOn;

  int get totalStars => levelStars.values.fold(0, (a, b) => a + b);
  int get completedLevels => levelStars.length;

  bool isCompleted(int locationId) => levelStars.containsKey(locationId);

  /// A level is unlocked when the one before it has been completed.
  bool isUnlocked(int locationId) => locationId == 1 || isCompleted(locationId - 1);

  /// The level the "Continue" button should open.
  int nextLevel(int totalLevels) {
    for (var id = 1; id <= totalLevels; id++) {
      if (!isCompleted(id)) return id;
    }
    return totalLevels;
  }

  Map<String, dynamic> toJson() => {
        'nickname': nickname,
        'avatar': avatar,
        'profileCreated': profileCreated,
        'points': points,
        'coins': coins,
        'levelStars': levelStars.map((k, v) => MapEntry('$k', v)),
        'levelBestPoints': levelBestPoints.map((k, v) => MapEntry('$k', v)),
        'achievements': achievements.toList(),
        'categoryCorrect': categoryCorrect,
        'ownedCars': ownedCars.toList(),
        'ownedAvatars': ownedAvatars.toList(),
        'selectedCar': selectedCar,
        'carPaint': carPaint.map((k, v) => MapEntry('$k', v)),
        'correctAnswers': correctAnswers,
        'firstTryCorrect': firstTryCorrect,
        'hintsUsed': hintsUsed,
        'levelsPlayed': levelsPlayed,
        'quickChallengesWon': quickChallengesWon,
        'soundOn': soundOn,
        'musicOn': musicOn,
      };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    Map<int, int> intMap(Object? raw) => ((raw as Map?) ?? {})
        .map((k, v) => MapEntry(int.parse('$k'), (v as num).toInt()));
    // Old saves sold car colours. Turn them into the new system: keep the colour the
    // player was using and give back the coins they spent on colours.
    final oldColourSave = json['carColor'] == null && json['carPaint'] == null && json['ownedCars'] != null;
    const oldColourCosts = [0, 20, 30, 40, 50, 60];
    var refund = 0;
    if (oldColourSave) {
      for (final e in (json['ownedCars'] as List)) {
        final i = (e as num).toInt();
        if (i > 0 && i < oldColourCosts.length) refund += oldColourCosts[i];
      }
    }
    return PlayerProgress(
      nickname: (json['nickname'] as String?) ?? 'Explorer',
      avatar: (json['avatar'] as int?) ?? 0,
      profileCreated: (json['profileCreated'] as bool?) ?? false,
      points: (json['points'] as int?) ?? 0,
      coins: ((json['coins'] as int?) ?? 0) + refund,
      levelStars: intMap(json['levelStars']),
      levelBestPoints: intMap(json['levelBestPoints']),
      achievements: ((json['achievements'] as List?) ?? const []).map((e) => '$e').toSet(),
      categoryCorrect: ((json['categoryCorrect'] as Map?) ?? {})
          .map((k, v) => MapEntry('$k', (v as num).toInt())),
      ownedCars: oldColourSave
          ? {0}
          : ((json['ownedCars'] as List?) ?? const []).map((e) => (e as num).toInt()).toSet(),
      ownedAvatars: {
        0, 1, 2, 3,
        ...((json['ownedAvatars'] as List?) ?? const []).map((e) => (e as num).toInt()),
      },
      selectedCar: oldColourSave ? 0 : (json['selectedCar'] as int?) ?? 0,
      carPaint: json['carPaint'] != null
          ? intMap(json['carPaint'])
          : {
              // Older saves had one colour for the car in use.
              if (oldColourSave) 0: (json['selectedCar'] as int?) ?? 0,
              if (!oldColourSave && json['carColor'] != null) (json['selectedCar'] as int?) ?? 0: json['carColor'] as int,
            },
      correctAnswers: (json['correctAnswers'] as int?) ?? 0,
      firstTryCorrect: (json['firstTryCorrect'] as int?) ?? 0,
      hintsUsed: (json['hintsUsed'] as int?) ?? 0,
      levelsPlayed: (json['levelsPlayed'] as int?) ?? 0,
      quickChallengesWon: (json['quickChallengesWon'] as int?) ?? 0,
      soundOn: (json['soundOn'] as bool?) ?? true,
      musicOn: (json['musicOn'] as bool?) ?? true,
    );
  }

  String encode() => jsonEncode(toJson());

  static PlayerProgress decode(String source) =>
      PlayerProgress.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
