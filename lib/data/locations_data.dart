import 'package:flutter/material.dart';

import '../models/game_location.dart';
import '../models/question.dart';

/// All destinations in the game. To add a new level, add a location here and
/// add questions with the matching "location" id to assets/data/questions.json.
const List<GameLocation> gameLocations = [
  GameLocation(
    id: 1,
    name: 'Supermarket',
    emoji: '🛒',
    tagline: 'Prices, money and change',
    intro: 'Welcome to the supermarket! Help shoppers add prices, find the best deals and count their change.',
    skyTop: Color(0xFFFFE1B8),
    skyBottom: Color(0xFFFFB26B),
    accent: AppAccent.orange,
    mix: {Difficulty.easy: 3, Difficulty.medium: 2, Difficulty.hard: 0},
  ),
  GameLocation(
    id: 2,
    name: 'City Adventure',
    emoji: '🚌',
    tagline: 'Time, distance and graphs',
    intro: 'Hop on the bus! Read schedules, work out journey times and measure distances around the city.',
    skyTop: Color(0xFFB6E3FF),
    skyBottom: Color(0xFF6CB8FF),
    accent: AppAccent.blue,
    mix: {Difficulty.easy: 2, Difficulty.medium: 2, Difficulty.hard: 1},
  ),
  GameLocation(
    id: 3,
    name: 'Amusement Park',
    emoji: '🎡',
    tagline: 'Shapes, area and patterns',
    intro: 'Roll up, roll up! The park is full of shapes and patterns waiting to be solved.',
    skyTop: Color(0xFFFFC7E1),
    skyBottom: Color(0xFFFF8FBF),
    accent: AppAccent.pink,
    mix: {Difficulty.easy: 2, Difficulty.medium: 2, Difficulty.hard: 1},
  ),
  GameLocation(
    id: 4,
    name: 'Nature Park',
    emoji: '🌳',
    tagline: 'Sequences and number puzzles',
    intro: 'Let\'s explore the forest! Nature is full of number patterns, from growing plants to busy butterflies.',
    skyTop: Color(0xFFC8F2C0),
    skyBottom: Color(0xFF7DDB7A),
    accent: AppAccent.green,
    mix: {Difficulty.easy: 1, Difficulty.medium: 3, Difficulty.hard: 1},
  ),
  GameLocation(
    id: 5,
    name: 'Space Adventure',
    emoji: '🚀',
    tagline: 'Data, chance and logic',
    intro: 'Three, two, one... blast off! Use graphs, chance and logic to help the astronauts on their mission.',
    skyTop: Color(0xFF8E7BFF),
    skyBottom: Color(0xFF4B3BC4),
    accent: AppAccent.purple,
    mix: {Difficulty.easy: 1, Difficulty.medium: 2, Difficulty.hard: 2},
  ),
];

class AppAccent {
  static const orange = Color(0xFFFF8A3D);
  static const blue = Color(0xFF3B9CFF);
  static const pink = Color(0xFFFF6FA8);
  static const green = Color(0xFF3CCB6B);
  static const purple = Color(0xFF7C5CFF);
}

GameLocation locationById(int id) => gameLocations.firstWhere((l) => l.id == id);
