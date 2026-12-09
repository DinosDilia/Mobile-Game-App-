import 'package:flutter/material.dart';

import '../models/player_progress.dart';

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.isEarned,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final bool Function(PlayerProgress progress) isEarned;
}

final List<Achievement> allAchievements = [
  Achievement(
    id: 'first_trip',
    title: 'First Trip',
    description: 'Finish your first level.',
    emoji: '🎒',
    isEarned: (p) => p.completedLevels >= 1,
  ),
  Achievement(
    id: 'shopper',
    title: 'Smart Shopper',
    description: 'Get 3 stars in the Supermarket.',
    emoji: '🛒',
    isEarned: (p) => (p.levelStars[1] ?? 0) >= 3,
  ),
  Achievement(
    id: 'traveller',
    title: 'Great Traveller',
    description: 'Finish 3 levels.',
    emoji: '🧭',
    isEarned: (p) => p.completedLevels >= 3,
  ),
  Achievement(
    id: 'explorer',
    title: 'Math Explorer',
    description: 'Finish all 5 levels.',
    emoji: '🏆',
    isEarned: (p) => p.completedLevels >= 5,
  ),
  Achievement(
    id: 'star_collector',
    title: 'Star Collector',
    description: 'Collect 8 stars.',
    emoji: '⭐',
    isEarned: (p) => p.totalStars >= 8,
  ),
  Achievement(
    id: 'perfect_star',
    title: 'Super Star',
    description: 'Collect all 15 stars.',
    emoji: '🌟',
    isEarned: (p) => p.totalStars >= 15,
  ),
  Achievement(
    id: 'sharp',
    title: 'Sharp Mind',
    description: 'Answer 10 questions right on the first try.',
    emoji: '🧠',
    isEarned: (p) => p.firstTryCorrect >= 10,
  ),
  Achievement(
    id: 'never_give_up',
    title: 'Never Give Up',
    description: 'Answer 25 questions correctly in total.',
    emoji: '💪',
    isEarned: (p) => p.correctAnswers >= 25,
  ),
  Achievement(
    id: 'coin_saver',
    title: 'Coin Saver',
    description: 'Collect 50 coins.',
    emoji: '🪙',
    isEarned: (p) => p.coins >= 50 || p.ownedCars.length > 1,
  ),
  Achievement(
    id: 'quick_thinker',
    title: 'Quick Thinker',
    description: 'Win 3 quick challenges on the road.',
    emoji: '⚡',
    isEarned: (p) => p.quickChallengesWon >= 3,
  ),
  Achievement(
    id: 'quantity_pro',
    title: 'Number Whiz',
    description: 'Get 5 Quantity questions right.',
    emoji: '🔢',
    isEarned: (p) => (p.categoryCorrect['quantity'] ?? 0) >= 5,
  ),
  Achievement(
    id: 'data_pro',
    title: 'Data Detective',
    description: 'Get 5 Uncertainty & Data questions right.',
    emoji: '📊',
    isEarned: (p) => (p.categoryCorrect['data'] ?? 0) >= 5,
  ),
];

/// Car types that can be bought with coins. They are cosmetic only.
/// The index is also the drawing shape used by `CartoonCar`.
class CarStyle {
  const CarStyle(this.name, this.cost);
  final String name;
  final int cost;
}

const List<CarStyle> carStyles = [
  CarStyle('Little Hatch', 20),
  CarStyle('Zippy Sport', 60),
  CarStyle('Family Van', 50),
  CarStyle('Explorer Jeep', 80),
  CarStyle('Pickup', 70),
  CarStyle('Rocket Racer', 150),
];

/// Paint colours. Every colour is free for every car.
class CarColor {
  const CarColor(this.name, this.color);
  final String name;
  final Color color;
}

const List<CarColor> carColors = [
  CarColor('Red', Color(0xFFFF5A5F)),
  CarColor('Blue', Color(0xFF3B9CFF)),
  CarColor('Green', Color(0xFF3CCB6B)),
  CarColor('Yellow', Color(0xFFFFC21F)),
  CarColor('Purple', Color(0xFF7C5CFF)),
  CarColor('Pink', Color(0xFFFF6FA8)),
  CarColor('Orange', Color(0xFFFF8A3D)),
  CarColor('Teal', Color(0xFF2FB5A8)),
];
