import '../models/game_location.dart';
import '../models/question.dart';
import 'answer_checker.dart';

/// What happened for one question.
class QuestionOutcome {
  QuestionOutcome({
    required this.question,
    required this.correct,
    required this.attempts,
    required this.usedHint,
    required this.points,
    required this.coins,
  });

  final Question question;
  final bool correct;
  final int attempts;
  final bool usedHint;
  final int points;
  final int coins;
}

/// Immediate feedback after the player presses "Check".
class AnswerFeedback {
  const AnswerFeedback({
    required this.correct,
    required this.finished,
    required this.points,
  });

  final bool correct;

  /// True when the question is over (answered correctly, or answer revealed).
  final bool finished;
  final int points;
}

/// The summary shown at the end of a level.
class LevelResult {
  const LevelResult({
    required this.locationId,
    required this.stars,
    required this.points,
    required this.maxPoints,
    required this.correct,
    required this.total,
    required this.firstTry,
    required this.hintsUsed,
    required this.coins,
    required this.categoryCorrect,
  });

  final int locationId;
  final int stars;
  final int points;
  final int maxPoints;
  final int correct;
  final int total;
  final int firstTry;
  final int hintsUsed;
  final int coins;
  final Map<String, int> categoryCorrect;
}

/// Runs one play-through of a level: tracks attempts, hints, points and stars.
class LevelSession {
  LevelSession({required this.location, required this.questions})
      : assert(questions.isNotEmpty);

  static const int maxAttempts = 2;
  static const int pointsFirstTry = 100;
  static const int pointsSecondTry = 50;
  static const int hintPenalty = 20;
  static const int minPointsIfCorrect = 10;
  static const int threeStarBonusCoins = 10;

  final GameLocation location;
  final List<Question> questions;
  final List<QuestionOutcome> outcomes = [];

  int index = 0;
  int _attempts = 0;
  bool _hintUsed = false;

  Question get current => questions[index];
  int get total => questions.length;
  bool get isLast => index == questions.length - 1;
  bool get hintUsed => _hintUsed;
  int get attempts => _attempts;
  bool get isFinished => outcomes.length == questions.length;
  int get pointsSoFar => outcomes.fold(0, (sum, o) => sum + o.points);

  void useHint() => _hintUsed = true;

  /// Checks the answer. Wrong answers get one more try; after that the
  /// solution is revealed (no punishment beyond earning no points).
  AnswerFeedback submit(Object? answer) {
    _attempts++;
    final correct = AnswerChecker.isCorrect(current, answer);

    if (correct) {
      final points = pointsFor(_attempts, _hintUsed);
      outcomes.add(QuestionOutcome(
        question: current,
        correct: true,
        attempts: _attempts,
        usedHint: _hintUsed,
        points: points,
        coins: _attempts == 1 ? 5 : 3,
      ));
      return AnswerFeedback(correct: true, finished: true, points: points);
    }

    if (_attempts >= maxAttempts) {
      outcomes.add(QuestionOutcome(
        question: current,
        correct: false,
        attempts: _attempts,
        usedHint: _hintUsed,
        points: 0,
        coins: 0,
      ));
      return const AnswerFeedback(correct: false, finished: true, points: 0);
    }

    return const AnswerFeedback(correct: false, finished: false, points: 0);
  }

  /// Moves to the next question. Returns false if the level is finished.
  bool next() {
    if (isLast) return false;
    index++;
    _attempts = 0;
    _hintUsed = false;
    return true;
  }

  static int pointsFor(int attempt, bool usedHint) {
    final base = attempt == 1 ? pointsFirstTry : pointsSecondTry;
    final result = usedHint ? base - hintPenalty : base;
    return result < minPointsIfCorrect ? minPointsIfCorrect : result;
  }

  /// Stars: 3 for 80%+ of the possible points, 2 for 50%+, otherwise 1.
  /// Finishing a level always earns at least one star so it never feels like failure.
  static int starsFor(int points, int maxPoints) {
    if (maxPoints <= 0) return 1;
    final ratio = points / maxPoints;
    if (ratio >= 0.8) return 3;
    if (ratio >= 0.5) return 2;
    return 1;
  }

  LevelResult buildResult() {
    final points = pointsSoFar;
    final maxPoints = total * pointsFirstTry;
    final stars = starsFor(points, maxPoints);
    final categories = <String, int>{};
    for (final o in outcomes.where((o) => o.correct)) {
      categories.update(o.question.category.name, (v) => v + 1, ifAbsent: () => 1);
    }
    final coins = outcomes.fold<int>(0, (s, o) => s + o.coins) +
        (stars == 3 ? threeStarBonusCoins : 0);
    return LevelResult(
      locationId: location.id,
      stars: stars,
      points: points,
      maxPoints: maxPoints,
      correct: outcomes.where((o) => o.correct).length,
      total: total,
      firstTry: outcomes.where((o) => o.correct && o.attempts == 1).length,
      hintsUsed: outcomes.where((o) => o.usedHint).length,
      coins: coins,
      categoryCorrect: categories,
    );
  }
}
