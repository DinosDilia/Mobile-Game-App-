import 'dart:math';

import 'package:flutter/material.dart';

import '../game_logic/level_session.dart';
import '../game_logic/question_selector.dart';
import '../models/game_location.dart';
import '../models/question.dart';
import '../services/app_scope.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/answer_inputs.dart';
import '../widgets/cartoon_ui.dart';
import '../widgets/feedback_sheet.dart';
import '../widgets/question_visual_view.dart';
import 'level_complete_screen.dart';

/// Plays one level: shows each question, checks answers and gives feedback.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.location});

  final GameLocation location;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  LevelSession? _session;
  Object? _answer;
  int _attemptKey = 0;
  bool _showHint = false;
  bool _busy = false;
  final Random _random = Random();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session ??= LevelSession(
      location: widget.location,
      questions: QuestionSelector.select(widget.location, AppScope.of(context).questions.questions),
    );
  }

  LevelSession get session => _session!;

  Future<void> _check() async {
    if (_answer == null || _busy) return;
    _busy = true;
    final feedback = session.submit(_answer);
    AudioService.instance.play(feedback.correct ? Sfx.correct : Sfx.wrong);

    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => FeedbackSheet(
        question: session.current,
        correct: feedback.correct,
        finished: feedback.finished,
        points: feedback.points,
        isLast: session.isLast,
        seed: _random.nextInt(100),
      ),
    );
    if (!mounted) return;
    _busy = false;

    if (!feedback.finished) {
      // Second chance: reset the input.
      setState(() {
        _answer = null;
        _attemptKey++;
      });
      return;
    }

    if (session.next()) {
      setState(() {
        _answer = null;
        _attemptKey++;
        _showHint = false;
      });
    } else {
      _finishLevel();
    }
  }

  void _finishLevel() {
    final result = session.buildResult();
    final earned = AppScope.of(context).service.applyLevelResult(result);
    Navigator.of(context).pushReplacement(
      gameRoute(LevelCompleteScreen(result: result, newAchievements: earned)),
    );
  }

  void _toggleHint() {
    if (!_showHint) session.useHint();
    setState(() => _showHint = !_showHint);
  }

  Future<void> _pause() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (_) => const _PauseDialog(),
    );
    if (quit == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final q = session.current;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pause();
      },
      child: Scaffold(
        body: SkyBackground(
          top: location.skyTop,
          bottom: AppColors.cream,
          clouds: false,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: Row(
                    children: [
                      RoundIconButton(icon: Icons.pause_rounded, tooltip: 'Pause', onPressed: _pause),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${location.emoji} ${location.name} · ${session.index + 1} of ${session.total}',
                              style: AppText.small().copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.ink, width: 2.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: LinearProgressIndicator(
                                  value: session.index / session.total,
                                  minHeight: 12,
                                  backgroundColor: Colors.white,
                                  color: AppColors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      StatChip(emoji: '⭐', value: '${session.pointsSoFar}'),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _QuestionCard(question: q),
                        if (_showHint) ...[
                          const SizedBox(height: 12),
                          CartoonCard(
                            color: const Color(0xFFFFF1C2),
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Text('💡', style: TextStyle(fontSize: 28)),
                                const SizedBox(width: 10),
                                Expanded(child: Text(q.hint, key: const Key('hint_text'), style: AppText.body())),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Text(_instruction(q), style: AppText.small(Colors.black54), textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        AnswerInput(
                          key: ValueKey('${q.id}-$_attemptKey'),
                          question: q,
                          onChanged: (value) => setState(() => _answer = value),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Row(
                    children: [
                      CartoonButton(
                        label: _showHint ? 'Hide' : 'Hint',
                        icon: Icons.lightbulb_rounded,
                        color: AppColors.yellow,
                        textColor: AppColors.ink,
                        onPressed: _toggleHint,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CartoonButton(
                          label: 'Check',
                          icon: Icons.check_rounded,
                          color: AppColors.green,
                          onPressed: _answer == null ? null : _check,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _instruction(Question q) {
    switch (q.type) {
      case QuestionType.multipleChoice:
        return 'Tap the correct answer';
      case QuestionType.numberInput:
        return 'Type your answer with the number pad';
      case QuestionType.ordering:
        return 'Put the cards in the right order';
      case QuestionType.matching:
        return 'Tap a card on the left, then its partner on the right';
    }
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question});
  final Question question;

  @override
  Widget build(BuildContext context) {
    return CartoonCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(question.icon, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.sky,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${question.category.emoji} ${question.category.label} · ${question.difficulty.label}',
                    style: AppText.small().copyWith(fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(question.scenario, style: AppText.body(Colors.black87)),
          const SizedBox(height: 8),
          Text(question.text, key: const Key('question_text'), style: AppText.question()),
          if (question.visual != null) ...[
            const SizedBox(height: 14),
            QuestionVisualView(visual: question.visual!),
          ],
        ],
      ),
    );
  }
}

class _PauseDialog extends StatelessWidget {
  const _PauseDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: CartoonCard(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⏸️', style: TextStyle(fontSize: 48)),
            Text('Paused', style: AppText.title()),
            const SizedBox(height: 6),
            Text('Take a break. Your progress in this level will be lost if you leave.',
                style: AppText.body(), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            CartoonButton(
              label: 'Keep playing',
              icon: Icons.play_arrow_rounded,
              color: AppColors.green,
              onPressed: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: 12),
            CartoonButton(
              label: 'Exit level',
              icon: Icons.exit_to_app_rounded,
              color: AppColors.red,
              compact: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
  }
}
