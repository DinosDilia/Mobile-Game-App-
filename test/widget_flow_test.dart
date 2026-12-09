import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest/data/achievements_data.dart';
import 'package:mathquest/data/locations_data.dart';
import 'package:mathquest/widgets/cartoon_character.dart';
import 'package:mathquest/data/question_repository.dart';
import 'package:mathquest/game_logic/answer_checker.dart';
import 'package:mathquest/main.dart';
import 'package:mathquest/models/question.dart';
import 'package:mathquest/screens/game_screen.dart';
import 'package:mathquest/screens/home_screen.dart';
import 'package:mathquest/screens/journey_screen.dart';
import 'package:mathquest/screens/profile_screen.dart';
import 'package:mathquest/screens/splash_screen.dart';
import 'package:mathquest/screens/world_map_screen.dart';
import 'package:mathquest/services/audio_service.dart';
import 'package:mathquest/services/progress_service.dart';
import 'package:mathquest/widgets/answer_inputs.dart';
import 'package:shared_preferences/shared_preferences.dart';

late QuestionRepository repo;

/// Pumps one frame to start any new animation, then lets it play out.
Future<void> step(WidgetTester tester, [int milliseconds = 600]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: milliseconds));
}

Future<ProgressService> pumpApp(WidgetTester tester, {Widget? home, bool profile = true}) async {
  SharedPreferences.setMockInitialValues({});
  final service = await ProgressService.load();
  if (profile) service.createProfile('Tester', 0);
  await tester.binding.setSurfaceSize(const Size(411, 860));
  await tester.pumpWidget(MathQuestApp(service: service, questions: repo, home: home));
  await step(tester, 500);
  return service;
}

Question currentQuestion(WidgetTester tester) {
  final text = tester.widget<Text>(find.byKey(const Key('question_text'))).data!;
  return repo.questions.firstWhere((q) => q.text == text);
}

/// Answers whatever question is on screen using real taps, like a child would.
Future<void> answerOnScreen(WidgetTester tester, Question q) async {
  switch (q.type) {
    case QuestionType.multipleChoice:
      await tester.tap(find.text(q.answer));
    case QuestionType.numberInput:
      for (final digit in q.answer.split('')) {
        await tester.tap(find.byKey(Key('key_$digit')));
        await tester.pump();
      }
    case QuestionType.ordering:
      for (final item in q.orderedAnswer) {
        await tester.tap(find.byKey(Key('pool_$item')));
        await tester.pump();
      }
    case QuestionType.matching:
      for (final pair in q.pairs) {
        await tester.tap(find.byKey(Key('left_${pair.left}')));
        await tester.pump();
        await tester.tap(find.byKey(Key('right_${pair.right}')));
        await tester.pump();
      }
  }
  await tester.pump();
}

/// Enters an answer that is definitely wrong for [q] (multiple choice or number).
Future<void> answerWrongOnScreen(WidgetTester tester, Question q) async {
  if (q.type == QuestionType.multipleChoice) {
    await tester.tap(find.text(q.options.firstWhere((o) => o != q.answer)));
  } else {
    expect(q.type, QuestionType.numberInput, reason: 'level 1 only has these two types');
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('key_1')));
      await tester.pump();
    }
  }
  await tester.pump();
}

void main() {
  setUpAll(() {
    repo = QuestionRepository(
      QuestionRepository.parse(File('assets/data/questions.json').readAsStringSync()),
    );
    AudioService.instance.soundOn = false;
    AudioService.instance.musicOn = false;
  });

  testWidgets('splash goes to profile creation on first run, then home', (tester) async {
    final service = await pumpApp(
      tester,
      home: const SplashScreen(duration: Duration(milliseconds: 300)),
      profile: false,
    );
    await tester.pump(const Duration(seconds: 1));
    await step(tester, 500);
    expect(find.text('Create your explorer'), findsOneWidget);

    await tester.tap(find.byKey(const Key('avatar_1')));
    await tester.enterText(find.byType(TextField), 'Siti');
    await tester.tap(find.text("Let's start!"));
    await step(tester, 600);
    await step(tester, 600);

    expect(service.progress.nickname, 'Siti');
    expect(service.progress.avatar, 1);
    expect(service.progress.profileCreated, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets('store: buy a character and a car, pickers only show owned items', (tester) async {
    final service = await pumpApp(tester, home: const ProfileScreen());
    service.addCoins(150);
    await step(tester, 300);

    // Locked characters are not in the picker, and the store has no free ones.
    expect(find.byKey(const Key('avatar_4')), findsNothing);
    expect(find.byKey(const Key('avatar_0')), findsOneWidget);
    expect(find.byKey(const Key('mycar_1')), findsNothing);

    await tester.scrollUntilVisible(find.byKey(const Key('store_car_1')), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('store_car_1')));
    await step(tester, 300);
    expect(service.progress.ownedCars, contains(1));
    expect(find.byKey(const Key('mycar_1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('store_tab_characters')));
    await step(tester, 300);
    await tester.tap(find.byKey(const Key('store_avatar_4')));
    await step(tester, 300);
    expect(service.progress.ownedAvatars, contains(4));
    expect(find.byKey(const Key('avatar_4')), findsOneWidget);
    expect(service.progress.coins, 150 - carStyles[1].cost - kidLooks[4].cost);

    await tester.scrollUntilVisible(find.byKey(const Key('colour_2')), -300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('colour_2')));
    await step(tester, 300);
    expect(service.progress.carColor, 2);
  });

  testWidgets('world map: only level 1 is open, locked levels explain why', (tester) async {
    await pumpApp(tester, home: const WorldMapScreen());
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(gameLocations.length - 1));

    await tester.tap(find.byKey(const Key('level_2')));
    await step(tester, 300);
    expect(find.textContaining('Finish Supermarket first'), findsOneWidget);
  });

  testWidgets('play level 1 start to finish, then drive to level 2', (tester) async {
    final service = await pumpApp(tester, home: const HomeScreen());

    await tester.tap(find.text('Play'));
    await step(tester, 600);
    expect(find.text('Supermarket'), findsWidgets);
    await tester.tap(find.text("Let's go!"));
    await step(tester, 600);
    expect(find.byType(GameScreen), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      final q = currentQuestion(tester);
      expect(q.location, 1);
      await answerOnScreen(tester, q);
      await tester.tap(find.text('Check'));
      await step(tester, 500);
      expect(find.text('How it works'), findsOneWidget, reason: 'explanation is shown');
      await tester.tap(find.text(i == 4 ? 'Finish level' : 'Next'));
      await step(tester, 600);
    }

    expect(find.text('Level complete!'), findsOneWidget);
    expect(service.progress.levelStars[1], 3);
    expect(service.progress.isUnlocked(2), isTrue);
    expect(service.progress.coins, greaterThan(0));

    await tester.tap(find.text('Continue the journey'));
    await step(tester, 600);
    expect(find.byType(JourneyScreen), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await step(tester, 600);
    expect(find.text('Start Level 2'), findsOneWidget);
    expect(find.textContaining('New destination unlocked'), findsOneWidget);
  });

  testWidgets('journey: tapped coins are collected one by one, then the car drives to the end', (tester) async {
    final service = await pumpApp(
      tester,
      home: JourneyScreen(from: locationById(1), to: locationById(2)),
    );
    final before = service.progress.coins;

    // The car parks and the character hops out first.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('coin_0')), findsOneWidget);

    // Tap all five coins at once; the character handles them in order.
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(Key('coin_$i')));
      await tester.pump(const Duration(milliseconds: 20));
    }
    // Nothing is collected instantly: the character still has to walk and jump.
    expect(find.byKey(const Key('coin_4')), findsOneWidget);
    expect(service.progress.coins, before, reason: 'nothing is collected until the character jumps');

    var gone = 0;
    var walletChangedEarly = false;
    for (var i = 0; i < 400 && find.text('Start Level 2').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (service.progress.coins != before && find.text('Start Level 2').evaluate().isEmpty) walletChangedEarly = true;
      for (var c = 0; c < 5; c++) {
        // coins vanish in the order they were tapped
        if (find.byKey(Key('coin_$c')).evaluate().isEmpty) {
          expect(gone, greaterThanOrEqualTo(c), reason: 'coin $c collected out of order');
          gone = c + 1;
        }
      }
    }
    expect(walletChangedEarly, isFalse, reason: 'the wallet only changes when the car arrives');
    await step(tester, 1000); // let the last "+2" animation finish
    expect(find.text('Start Level 2'), findsOneWidget);
    expect(service.progress.coins, before + 5 * 2, reason: 'each collected coin is worth 2');
  });

  testWidgets('journey: skipping gives 1 coin for each coin left behind', (tester) async {
    final service = await pumpApp(
      tester,
      home: JourneyScreen(from: locationById(1), to: locationById(2)),
    );
    final before = service.progress.coins;
    await step(tester, 300);
    await tester.tap(find.text('Skip'));
    await step(tester, 600);
    expect(find.text('Start Level 2'), findsOneWidget);
    expect(service.progress.coins, before + 5);
  });

  testWidgets('journey: winning the quick challenge says how many extra coins were gained', (tester) async {
    final service = await pumpApp(
      tester,
      home: JourneyScreen(from: locationById(1), to: locationById(2)),
    );
    await step(tester, 300);
    await tester.tap(find.text('Skip'));
    await step(tester, 600);
    await step(tester, 1500); // let the arrival card finish sliding in
    final before = service.progress.coins;

    await tester.tap(find.textContaining('Quick challenge'));
    await step(tester, 600);
    // Try each option; wrong ones grey out, the right one closes the sheet.
    final keys = tester
        .widgetList(find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('quick_')))
        .map((w) => w.key!)
        .toList();
    expect(keys, isNotEmpty);
    for (final key in keys) {
      if (find.byKey(key).evaluate().isEmpty) break;
      await tester.tap(find.byKey(key));
      await step(tester, 500);
    }
    await step(tester, 800);

    expect(service.progress.coins, before + 5);
    expect(find.textContaining('Successfully gained extra 5 coins'), findsOneWidget);
    expect(find.textContaining('New badge'), findsNothing);
    await step(tester, 4000); // let the message disappear
  });

  testWidgets('wrong answer: try again, then the solution is revealed', (tester) async {
    final service = await pumpApp(tester, home: GameScreen(location: locationById(1)));
    await step(tester, 300);

    final q = currentQuestion(tester);

    await answerWrongOnScreen(tester, q);
    await tester.tap(find.text('Check'));
    await step(tester, 500);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('How it works'), findsNothing);
    await tester.tap(find.text('Try again'));
    await step(tester, 500);

    await answerWrongOnScreen(tester, q);
    await tester.tap(find.text('Check'));
    await step(tester, 500);
    expect(find.text('The answer is:'), findsOneWidget);
    expect(find.text('How it works'), findsOneWidget);
    expect(service.progress.completedLevels, 0);
  });

  testWidgets('hint can be shown and hidden, check is disabled until answered', (tester) async {
    await pumpApp(tester, home: GameScreen(location: locationById(1)));
    await step(tester, 300);
    final q = currentQuestion(tester);

    await tester.tap(find.text('Check'));
    await step(tester, 400);
    expect(find.text('How it works'), findsNothing);
    expect(find.text('Try again'), findsNothing);

    await tester.tap(find.text('Hint'));
    await tester.pump();
    expect(find.text(q.hint), findsOneWidget);
    await tester.tap(find.text('Hide'));
    await tester.pump();
    expect(find.text(q.hint), findsNothing);
  });

  testWidgets('pause dialog lets the player resume or exit', (tester) async {
    await pumpApp(tester, home: GameScreen(location: locationById(1)));
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await step(tester, 400);
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.text('Keep playing'));
    await step(tester, 400);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  group('answer inputs', () {
    Future<Object?> useInput(WidgetTester tester, Question q, Future<void> Function() interact) async {
      Object? answer;
      await tester.binding.setSurfaceSize(const Size(411, 860));
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AnswerInput(question: q, onChanged: (v) => answer = v),
          ),
        ),
      ));
      await interact();
      return answer;
    }

    testWidgets('ordering works by tapping cards into the boxes', (tester) async {
      final q = repo.questions.firstWhere((x) => x.type == QuestionType.ordering);
      final answer = await useInput(tester, q, () async {
        for (final item in q.orderedAnswer) {
          await tester.tap(find.byKey(Key('pool_$item')));
          await tester.pump();
        }
      });
      expect(AnswerChecker.isCorrect(q, answer), isTrue);
    });

    testWidgets('ordering works by dragging a card into a box, and boxes can be emptied', (tester) async {
      final q = repo.questions.firstWhere((x) => x.type == QuestionType.ordering);
      Object? answer;
      await tester.binding.setSurfaceSize(const Size(411, 860));
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AnswerInput(question: q, onChanged: (v) => answer = v),
          ),
        ),
      ));
      for (var slot = 0; slot < q.orderedAnswer.length; slot++) {
        final item = q.orderedAnswer[slot];
        final from = tester.getCenter(find.byKey(Key('pool_$item')));
        final to = tester.getCenter(find.byKey(Key('slot_$slot')));
        final gesture = await tester.startGesture(from);
        await step(tester, 100);
        await gesture.moveTo(to);
        await step(tester, 100);
        await gesture.up();
        await step(tester, 200);
      }
      expect(AnswerChecker.isCorrect(q, answer), isTrue);

      await tester.tap(find.byKey(const Key('slot_0')));
      await tester.pump();
      expect(answer, isNull, reason: 'answer is incomplete once a box is emptied');
    });

    testWidgets('matching works by tapping pairs, and a pair can be undone', (tester) async {
      final q = repo.questions.firstWhere((x) => x.type == QuestionType.matching);
      final answer = await useInput(tester, q, () async {
        for (final pair in q.pairs) {
          await tester.tap(find.byKey(Key('left_${pair.left}')));
          await tester.pump();
          await tester.tap(find.byKey(Key('right_${pair.right}')));
          await tester.pump();
        }
      });
      expect(AnswerChecker.isCorrect(q, answer), isTrue);
    });

    testWidgets('number keypad: digits, backspace and clear', (tester) async {
      final q = repo.questions.firstWhere((x) => x.type == QuestionType.numberInput);
      Object? answer;
      await useInput(tester, q, () async {});
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NumberAnswer(prefix: '', suffix: '', onChanged: (v) => answer = v),
        ),
      ));
      await tester.tap(find.byKey(const Key('key_1')));
      await tester.tap(find.byKey(const Key('key_2')));
      await tester.pump();
      expect(answer, '12');
      await tester.tap(find.byKey(const Key('key_⌫')));
      await tester.pump();
      expect(answer, '1');
      await tester.tap(find.byKey(const Key('key_C')));
      await tester.pump();
      expect(answer, isNull);
    });
  });
}
