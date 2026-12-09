import 'dart:convert';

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
    this.selectedCar = 0,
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
        ownedCars = ownedCars ?? {0};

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
  final Set<int> ownedCars;
  int selectedCar;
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
        'selectedCar': selectedCar,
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
    return PlayerProgress(
      nickname: (json['nickname'] as String?) ?? 'Explorer',
      avatar: (json['avatar'] as int?) ?? 0,
      profileCreated: (json['profileCreated'] as bool?) ?? false,
      points: (json['points'] as int?) ?? 0,
      coins: (json['coins'] as int?) ?? 0,
      levelStars: intMap(json['levelStars']),
      levelBestPoints: intMap(json['levelBestPoints']),
      achievements: ((json['achievements'] as List?) ?? const []).map((e) => '$e').toSet(),
      categoryCorrect: ((json['categoryCorrect'] as Map?) ?? {})
          .map((k, v) => MapEntry('$k', (v as num).toInt())),
      ownedCars: ((json['ownedCars'] as List?) ?? const [0]).map((e) => (e as num).toInt()).toSet(),
      selectedCar: (json['selectedCar'] as int?) ?? 0,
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
