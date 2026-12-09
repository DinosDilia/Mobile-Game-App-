import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/question.dart';
import '../theme/app_theme.dart';
import 'cartoon_ui.dart';

/// Text version of the correct answer, shown when the solution is revealed.
String correctAnswerText(Question q) {
  switch (q.type) {
    case QuestionType.multipleChoice:
      return q.answer;
    case QuestionType.numberInput:
      return [q.prefix, q.answer, q.suffix].where((s) => s.isNotEmpty).join(' ');
    case QuestionType.ordering:
      return q.orderedAnswer.map((e) => q.unit.isEmpty ? e : '$e ${q.unit}').join('  →  ');
    case QuestionType.matching:
      return q.pairs.map((p) => '${p.left}  =  ${p.right}').join('\n');
  }
}

const _cheers = ['Great job!', 'Awesome!', 'Super!', 'Brilliant!', 'You got it!'];
const _tryAgain = ['Nice try! Have another go.', 'So close! Try once more.', 'Not quite. You can do it!'];
const _reveal = [
  "That's okay, mistakes help us learn!",
  "Let's look at how to solve it together.",
  'Good effort! Now you know for next time.',
];

/// The feedback shown after every answer. It never scolds the player.
class FeedbackSheet extends StatelessWidget {
  const FeedbackSheet({
    super.key,
    required this.question,
    required this.correct,
    required this.finished,
    required this.points,
    required this.isLast,
    required this.seed,
  });

  final Question question;
  final bool correct;

  /// True if the question is over (correct, or solution revealed).
  final bool finished;
  final int points;
  final bool isLast;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final String emoji;
    final String title;
    final Color color;
    if (correct) {
      emoji = '🎉';
      title = _cheers[seed % _cheers.length];
      color = const Color(0xFFD4F8DC);
    } else if (!finished) {
      emoji = '🤔';
      title = _tryAgain[seed % _tryAgain.length];
      color = const Color(0xFFFFF1C2);
    } else {
      emoji = '💡';
      title = _reveal[seed % _reveal.length];
      color = const Color(0xFFFFE0D0);
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: CartoonCard(
          color: color,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 44))
                      .animate()
                      .scale(duration: 400.ms, curve: Curves.elasticOut),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: AppText.heading())),
                  if (correct) StatChip(emoji: '⭐', value: '+$points', color: AppColors.yellow),
                ],
              ),
              if (!finished) ...[
                const SizedBox(height: 10),
                Text('Tip: tap the 💡 button for a hint.', style: AppText.body()),
              ],
              if (finished) ...[
                const SizedBox(height: 12),
                if (!correct) ...[
                  Text('The answer is:', style: AppText.small()),
                  Text(correctAnswerText(question), style: AppText.heading(AppColors.purple)),
                  const SizedBox(height: 8),
                ],
                Text('How it works', style: AppText.small().copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(question.explanation, style: AppText.body()),
                const SizedBox(height: 6),
                Text('Skill: ${question.skill}', style: AppText.small(Colors.black54)),
              ],
              const SizedBox(height: 16),
              CartoonButton(
                label: !finished ? 'Try again' : (isLast ? 'Finish level' : 'Next'),
                icon: !finished ? Icons.refresh_rounded : Icons.arrow_forward_rounded,
                color: !finished ? AppColors.orange : AppColors.green,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
