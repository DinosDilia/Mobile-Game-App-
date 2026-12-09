import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest/data/achievements_data.dart';
import 'package:mathquest/data/locations_data.dart';
import 'package:mathquest/data/question_repository.dart';
import 'package:mathquest/game_logic/answer_checker.dart';
import 'package:mathquest/game_logic/level_session.dart';
import 'package:mathquest/game_logic/question_selector.dart';
import 'package:mathquest/game_logic/quick_challenge.dart';
import 'package:mathquest/models/player_progress.dart';
import 'package:mathquest/models/question.dart';
import 'package:mathquest/services/progress_service.dart';
import 'package:mathquest/widgets/cartoon_character.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Question> loadQuestions() =>
    QuestionRepository.parse(File('assets/data/questions.json').readAsStringSync());

Question byId(List<Question> all, String id) => all.firstWhere((q) => q.id == id);

/// A correct answer for any question, used to simulate a perfect player.
Object correctAnswerFor(Question q) {
  switch (q.type) {
    case QuestionType.multipleChoice:
    case QuestionType.numberInput:
      return q.answer;
    case QuestionType.ordering:
      return q.orderedAnswer;
    case QuestionType.matching:
      return {for (final p in q.pairs) p.left: p.right};
  }
}

void main() {
  final questions = loadQuestions();

  group('question bank', () {
    test('has at least 10 questions per PISA category and 40 in total', () {
      expect(questions.length, greaterThanOrEqualTo(40));
      for (final category in MathCategory.values) {
        expect(questions.where((q) => q.category == category).length, greaterThanOrEqualTo(10),
            reason: category.label);
      }
    });

    test('ids are unique and every question is well formed', () {
      expect(questions.map((q) => q.id).toSet().length, questions.length);
      for (final q in questions) {
        expect(q.text, isNotEmpty, reason: q.id);
        expect(q.explanation, isNotEmpty, reason: q.id);
        expect(q.hint, isNotEmpty, reason: q.id);
        expect(q.skill, isNotEmpty, reason: q.id);
        switch (q.type) {
          case QuestionType.multipleChoice:
            expect(q.options, contains(q.answer), reason: q.id);
            expect(q.options.toSet().length, q.options.length, reason: '${q.id} duplicate options');
          case QuestionType.numberInput:
            expect(num.tryParse(q.answer), isNotNull, reason: q.id);
          case QuestionType.ordering:
            expect(q.items.toSet(), q.orderedAnswer.toSet(), reason: q.id);
            final numbers = q.orderedAnswer.map(num.parse).toList();
            expect(numbers, [...numbers]..sort(), reason: '${q.id} should be ascending');
          case QuestionType.matching:
            expect(q.pairs.map((p) => p.right).toSet().length, q.pairs.length, reason: q.id);
        }
      }
    });

    test('every location has enough questions of each difficulty for its mix', () {
      for (final location in gameLocations) {
        for (final difficulty in Difficulty.values) {
          final available =
              questions.where((q) => q.location == location.id && q.difficulty == difficulty).length;
          expect(available, greaterThanOrEqualTo(location.mix[difficulty] ?? 0),
              reason: '${location.name} $difficulty');
        }
      }
    });
  });

  group('AnswerChecker', () {
    test('multiple choice', () {
      final q = byId(questions, 'q01');
      expect(AnswerChecker.isCorrect(q, 'RM 10'), isTrue);
      expect(AnswerChecker.isCorrect(q, 'RM 8'), isFalse);
      expect(AnswerChecker.isCorrect(q, null), isFalse);
    });

    test('number input ignores spaces and leading zeros', () {
      final q = byId(questions, 'q02');
      expect(AnswerChecker.isCorrect(q, '7'), isTrue);
      expect(AnswerChecker.isCorrect(q, ' 07 '), isTrue);
      expect(AnswerChecker.isCorrect(q, '8'), isFalse);
      expect(AnswerChecker.isCorrect(q, 'abc'), isFalse);
      expect(AnswerChecker.isCorrect(q, ''), isFalse);
    });

    test('ordering needs the exact order', () {
      final q = byId(questions, 'q28');
      expect(AnswerChecker.isCorrect(q, ['85', '120', '150', '200']), isTrue);
      expect(AnswerChecker.isCorrect(q, ['120', '85', '150', '200']), isFalse);
      expect(AnswerChecker.isCorrect(q, ['85', '120']), isFalse);
    });

    test('matching needs every pair right', () {
      final q = byId(questions, 'q30');
      final right = {for (final p in q.pairs) p.left: p.right};
      expect(AnswerChecker.isCorrect(q, right), isTrue);
      final swapped = Map<String, String>.from(right);
      final keys = swapped.keys.toList();
      final temp = swapped[keys[0]]!;
      swapped[keys[0]] = swapped[keys[1]]!;
      swapped[keys[1]] = temp;
      expect(AnswerChecker.isCorrect(q, swapped), isFalse);
      expect(AnswerChecker.isCorrect(q, {keys[0]: right[keys[0]]}), isFalse);
    });

    test('a perfect answer is accepted for every question in the bank', () {
      for (final q in questions) {
        expect(AnswerChecker.isCorrect(q, correctAnswerFor(q)), isTrue, reason: q.id);
      }
    });
  });

  group('question maths is right', () {
    test('spot checks of the arithmetic behind the answers', () {
      expect(6 + 4, int.parse('10'));
      expect(num.parse(byId(questions, 'q04').answer), 3 * 12);
      expect(num.parse(byId(questions, 'q06').answer), 20 - (9 + 5));
      expect(num.parse(byId(questions, 'q08').answer), 20 - (2 * 3 + 3 * 2));
      expect(num.parse(byId(questions, 'q10').answer), 2 * 2 * 5);
      expect(num.parse(byId(questions, 'q16').answer), 2 * (8 + 5));
      expect(num.parse(byId(questions, 'q20').answer), 6 * 4);
      expect(num.parse(byId(questions, 'q23').answer), 8 * 5 - 2 * 5);
      expect(num.parse(byId(questions, 'q27').answer), 24 * 2);
      expect(num.parse(byId(questions, 'q29').answer), 5 + 3 * 4);
      expect(num.parse(byId(questions, 'q31').answer), 11 + 5);
      expect(num.parse(byId(questions, 'q34').answer), 9 - 4);
      expect(num.parse(byId(questions, 'q36').answer), 4 + 6 + 5);
      expect(num.parse(byId(questions, 'q38').answer), 50 - 4 * 10);
    });
  });

  group('QuestionSelector', () {
    test('picks the level mix, plays easy before hard, no repeats', () {
      for (final location in gameLocations) {
        final picked = QuestionSelector.select(location, questions, random: Random(1));
        expect(picked.length, location.questionCount);
        expect(picked.every((q) => q.location == location.id), isTrue);
        expect(picked.map((q) => q.id).toSet().length, picked.length);
        for (var i = 1; i < picked.length; i++) {
          expect(picked[i].difficulty.index, greaterThanOrEqualTo(picked[i - 1].difficulty.index));
        }
      }
    });

    test('difficulty rises across the five levels', () {
      double average(int locationId) {
        final picked = QuestionSelector.select(locationById(locationId), questions, random: Random(2));
        return picked.map((q) => q.difficulty.index).reduce((a, b) => a + b) / picked.length;
      }

      expect(average(1), lessThan(average(5)));
    });
  });

  group('LevelSession scoring', () {
    LevelSession perfectSession() {
      final location = locationById(1);
      return LevelSession(
        location: location,
        questions: QuestionSelector.select(location, questions, random: Random(3)),
      );
    }

    test('a perfect run earns 3 stars and full points', () {
      final session = perfectSession();
      do {
        final feedback = session.submit(correctAnswerFor(session.current));
        expect(feedback.correct, isTrue);
        expect(feedback.points, LevelSession.pointsFirstTry);
      } while (session.next());
      final result = session.buildResult();
      expect(result.stars, 3);
      expect(result.points, 500);
      expect(result.correct, 5);
      expect(result.firstTry, 5);
      expect(result.coins, 5 * 5 + LevelSession.threeStarBonusCoins);
      expect(session.isFinished, isTrue);
    });

    test('a wrong answer gets a second chance worth half the points', () {
      final session = perfectSession();
      final first = session.submit('definitely wrong');
      expect(first.correct, isFalse);
      expect(first.finished, isFalse);
      final second = session.submit(correctAnswerFor(session.current));
      expect(second.correct, isTrue);
      expect(second.points, LevelSession.pointsSecondTry);
    });

    test('after two wrong answers the solution is revealed for 0 points', () {
      final session = perfectSession();
      session.submit('wrong');
      final second = session.submit('wrong again');
      expect(second.correct, isFalse);
      expect(second.finished, isTrue);
      expect(second.points, 0);
      expect(session.outcomes.single.correct, isFalse);
    });

    test('using a hint costs points but never goes below the minimum', () {
      expect(LevelSession.pointsFor(1, true), 80);
      expect(LevelSession.pointsFor(2, true), 30);
      expect(LevelSession.pointsFor(2, false), 50);
      final session = perfectSession();
      session.useHint();
      expect(session.submit(correctAnswerFor(session.current)).points, 80);
      session.next();
      expect(session.hintUsed, isFalse, reason: 'hint flag resets for the next question');
    });

    test('star thresholds', () {
      expect(LevelSession.starsFor(500, 500), 3);
      expect(LevelSession.starsFor(400, 500), 3);
      expect(LevelSession.starsFor(399, 500), 2);
      expect(LevelSession.starsFor(250, 500), 2);
      expect(LevelSession.starsFor(249, 500), 1);
      expect(LevelSession.starsFor(0, 500), 1, reason: 'finishing always earns at least one star');
    });

    test('struggling through a whole level still finishes with 1 star', () {
      final session = perfectSession();
      do {
        session.submit('wrong');
        session.submit('wrong');
      } while (session.next());
      final result = session.buildResult();
      expect(result.stars, 1);
      expect(result.points, 0);
      expect(result.correct, 0);
    });
  });

  group('QuickChallenge', () {
    test('always has the answer among 3 distinct options', () {
      for (var seed = 0; seed < 200; seed++) {
        final c = QuickChallenge.generate(Random(seed));
        expect(c.options.length, 3, reason: 'seed $seed');
        expect(c.options.toSet().length, 3, reason: 'seed $seed');
        expect(c.options, contains(c.answer), reason: 'seed $seed');
      }
    });

    test('all six kinds appear, and the answers are correct', () {
      final prompts = <String>{};
      for (var seed = 0; seed < 300; seed++) {
        final c = QuickChallenge.generate(Random(seed));
        final p = c.prompt;
        if (p.contains('comes next')) {
          prompts.add('pattern');
        } else if (p.contains('+')) {
          prompts.add('add');
        } else if (p.contains('sides')) {
          prompts.add('shape');
        } else if (p.contains('−')) {
          prompts.add('subtract');
          final m = RegExp(r'(\d+) − (\d+)').firstMatch(p)!;
          expect(c.answer, '${int.parse(m[1]!) - int.parse(m[2]!)}');
        } else if (p.contains('can you see')) {
          prompts.add('count');
          expect(c.answer, '${c.visual.split(' ').length}');
        } else if (p.contains('double')) {
          prompts.add('double');
          final n = int.parse(RegExp(r'double (\d+)').firstMatch(p)![1]!);
          expect(c.answer, '${n * 2}');
        }
        expect(int.parse(c.answer), greaterThan(0));
      }
      expect(prompts, {'pattern', 'add', 'shape', 'subtract', 'count', 'double'});
    });
  });

  group('ProgressService', () {
    LevelResult result(int locationId, {int stars = 3, int points = 450, int coins = 20}) => LevelResult(
          locationId: locationId,
          stars: stars,
          points: points,
          maxPoints: 500,
          correct: 5,
          total: 5,
          firstTry: 4,
          hintsUsed: 0,
          coins: coins,
          categoryCorrect: const {'quantity': 5},
        );

    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('only level 1 is open at the start; finishing a level opens the next', () async {
      final service = await ProgressService.load();
      final p = service.progress;
      expect(p.isUnlocked(1), isTrue);
      expect(p.isUnlocked(2), isFalse);
      expect(p.nextLevel(5), 1);

      service.applyLevelResult(result(1));
      expect(p.isUnlocked(2), isTrue);
      expect(p.isUnlocked(3), isFalse);
      expect(p.nextLevel(5), 2);
      expect(p.totalStars, 3);
      expect(p.completedLevels, 1);
    });

    test('replaying keeps the best stars and best score', () async {
      final service = await ProgressService.load();
      service.applyLevelResult(result(1, stars: 3, points: 480));
      service.applyLevelResult(result(1, stars: 1, points: 100));
      expect(service.progress.levelStars[1], 3);
      expect(service.progress.levelBestPoints[1], 480);
      expect(service.progress.completedLevels, 1);
      expect(service.progress.points, 580, reason: 'total points keep adding up');
    });

    test('progress survives an app restart', () async {
      final service = await ProgressService.load();
      service.createProfile('Aiman', 2);
      service.applyLevelResult(result(1));
      service.applyLevelResult(result(2, stars: 2));
      service.setSound(false);
      await Future<void>.delayed(Duration.zero);

      final reloaded = await ProgressService.load();
      final p = reloaded.progress;
      expect(p.nickname, 'Aiman');
      expect(p.avatar, 2);
      expect(p.levelStars, {1: 3, 2: 2});
      expect(p.isUnlocked(3), isTrue);
      expect(p.coins, 40);
      expect(p.soundOn, isFalse);
      expect(p.achievements, contains('first_trip'));
    });

    test('achievements are awarded once', () async {
      final service = await ProgressService.load();
      final first = service.applyLevelResult(result(1));
      expect(first.map((a) => a.id), containsAll(['first_trip', 'shopper']));
      final again = service.applyLevelResult(result(1));
      expect(again.map((a) => a.id), isNot(contains('first_trip')));
    });

    test('cars: new players have no car, the first one has to be bought', () async {
      final service = await ProgressService.load();
      expect(service.progress.hasCar, isFalse);
      expect(carStyles[0].cost, greaterThan(0), reason: 'even the starter car costs coins');
      expect(service.buyOrSelectCar(0), isFalse);
      expect(service.progress.hasCar, isFalse);

      service.addCoins(carStyles[0].cost);
      expect(service.buyOrSelectCar(0), isTrue);
      expect(service.progress.hasCar, isTrue);
      expect(service.progress.coins, 0);
    });

    test('cars: types cost coins, can switch back, colours are always free', () async {
      final service = await ProgressService.load();
      service.addCoins(carStyles[0].cost);
      expect(service.buyOrSelectCar(0), isTrue);
      expect(service.buyOrSelectCar(1), isFalse);
      expect(service.progress.selectedCar, 0);

      service.addCoins(carStyles[1].cost + 5);
      expect(service.buyOrSelectCar(1), isTrue);
      expect(service.progress.coins, 5);
      expect(service.progress.selectedCar, 1);

      expect(service.buyOrSelectCar(0), isTrue);
      expect(service.buyOrSelectCar(1), isTrue, reason: 'owned cars are free to reselect');
      expect(service.progress.coins, 5);

      service.setCarColor(3);
      expect(service.progress.carColor, 3);
      expect(service.progress.coins, 5, reason: 'painting costs nothing');
      service.buyOrSelectCar(0);
      expect(service.progress.carColor, 0, reason: 'the hatch keeps its own colour');
      expect(service.progress.paintOf(1), 3, reason: 'the sport car kept the colour it was given');
      service.buyOrSelectCar(1);
      service.setCarColor(999);
      expect(service.progress.carColor, 3, reason: 'invalid colour is ignored');
    });

    test('cars: owned cars keep the order they were bought in, even after saving', () async {
      final service = await ProgressService.load();
      service.addCoins(500);
      for (final i in [2, 0, 3]) {
        service.buyOrSelectCar(i);
      }
      expect(service.progress.ownedCars.toList(), [2, 0, 3]);
      final again = PlayerProgress.decode(service.progress.encode());
      expect(again.ownedCars.toList(), [2, 0, 3]);
    });

    test('cars: an owner can choose to walk, and pick a car again for free', () async {
      final service = await ProgressService.load();
      service.addCoins(carStyles[0].cost + 3);
      service.buyOrSelectCar(0);
      expect(service.progress.usesCar, isTrue);

      service.walkOnFoot();
      expect(service.progress.hasCar, isTrue, reason: 'the car is still owned');
      expect(service.progress.usesCar, isFalse);
      service.setCarColor(4);
      expect(service.progress.carPaint, isEmpty, reason: 'no car in use, nothing to paint');

      final again = PlayerProgress.decode(service.progress.encode());
      expect(again.usesCar, isFalse, reason: 'walking choice is saved');

      expect(service.buyOrSelectCar(0), isTrue);
      expect(service.progress.usesCar, isTrue);
      expect(service.progress.coins, 3, reason: 'driving again costs nothing');
    });

    test('cars: old colour saves are converted and the coins refunded', () {
      final old = PlayerProgress.fromJson({
        'coins': 10,
        'ownedCars': [0, 1, 2],
        'selectedCar': 2,
      });
      expect(old.ownedCars, {0});
      expect(old.selectedCar, 0);
      expect(old.carColor, 2, reason: 'keeps the colour they were driving');
      expect(old.coins, 10 + 20 + 30);

      final again = PlayerProgress.decode(old.encode());
      expect(again.coins, old.coins, reason: 'a converted save must not refund twice');
    });

    test('characters: 4 are free, the rest need coins and cannot be selected until bought', () async {
      final service = await ProgressService.load();
      expect(service.progress.ownedAvatars, {0, 1, 2, 3});
      expect(kidLooks.length, greaterThan(4));

      expect(service.buyAvatar(4), isFalse);
      service.createProfile('Lia', 4);
      expect(service.progress.avatar, 0, reason: 'locked character must not be selectable');

      service.addCoins(kidLooks[4].cost + 5);
      expect(service.buyAvatar(4), isTrue);
      expect(service.progress.coins, 5);
      expect(service.buyAvatar(4), isTrue, reason: 'owned characters cost nothing again');
      expect(service.progress.coins, 5);
      service.createProfile('Lia', 4);
      expect(service.progress.avatar, 4);
    });

    test('characters: purchases survive save and load, old saves still load', () async {
      final service = await ProgressService.load();
      service.addCoins(200);
      service.buyAvatar(5);
      final again = PlayerProgress.decode(service.progress.encode());
      expect(again.ownedAvatars, contains(5));
      final old = PlayerProgress.fromJson({'nickname': 'Old', 'avatar': 2});
      expect(old.ownedAvatars, {0, 1, 2, 3});
    });

    test('reset clears progress but keeps sound settings', () async {
      final service = await ProgressService.load();
      service.createProfile('Mia', 1);
      service.applyLevelResult(result(1));
      service.setMusic(false);
      service.reset();
      final p = service.progress;
      expect(p.completedLevels, 0);
      expect(p.coins, 0);
      expect(p.profileCreated, isFalse);
      expect(p.musicOn, isFalse);

      final reloaded = await ProgressService.load();
      expect(reloaded.progress.completedLevels, 0);
    });

    test('a corrupted save does not crash the app', () async {
      SharedPreferences.setMockInitialValues({ProgressService.storageKey: '{not json'});
      final service = await ProgressService.load();
      expect(service.progress.completedLevels, 0);
    });

    test('PlayerProgress JSON round trip', () {
      final p = PlayerProgress(nickname: 'Kid', coins: 12)
        ..levelStars[1] = 2
        ..achievements.add('first_trip');
      final copy = PlayerProgress.decode(p.encode());
      expect(copy.nickname, 'Kid');
      expect(copy.coins, 12);
      expect(copy.levelStars, {1: 2});
      expect(copy.achievements, {'first_trip'});
    });
  });
}
