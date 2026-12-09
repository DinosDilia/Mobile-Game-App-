import 'dart:math';

import '../models/game_location.dart';
import '../models/question.dart';

/// Chooses the questions for one play-through of a level.
///
/// Each location has a "mix" of easy / medium / hard questions. Questions are
/// picked at random inside each difficulty and played from easy to hard, so
/// difficulty rises gradually inside a level and across the five levels.
class QuestionSelector {
  static List<Question> select(
    GameLocation location,
    List<Question> allQuestions, {
    Random? random,
  }) {
    final rng = random ?? Random();
    final pool = allQuestions.where((q) => q.location == location.id).toList();
    final chosen = <Question>[];

    for (final difficulty in Difficulty.values) {
      final group = pool.where((q) => q.difficulty == difficulty).toList()..shuffle(rng);
      chosen.addAll(group.take(location.mix[difficulty] ?? 0));
    }

    // If a location has too few questions for its mix, top up from the rest.
    final target = location.questionCount;
    if (chosen.length < target) {
      final rest = pool.where((q) => !chosen.contains(q)).toList()..shuffle(rng);
      chosen.addAll(rest.take(target - chosen.length));
    }

    chosen.sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
    return chosen;
  }
}
