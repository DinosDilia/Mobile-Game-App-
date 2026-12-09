import 'package:flutter/material.dart';

import 'question.dart';

/// A travel destination. Each one is a level in the game.
class GameLocation {
  const GameLocation({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.intro,
    required this.skyTop,
    required this.skyBottom,
    required this.accent,
    required this.mix,
  });

  final int id;
  final String name;
  final String emoji;
  final String tagline;
  final String intro;
  final Color skyTop;
  final Color skyBottom;
  final Color accent;

  /// How many easy / medium / hard questions a play-through uses.
  final Map<Difficulty, int> mix;

  int get questionCount => mix.values.fold(0, (a, b) => a + b);
}
