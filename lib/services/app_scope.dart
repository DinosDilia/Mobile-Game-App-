import 'package:flutter/widgets.dart';

import '../data/question_repository.dart';
import '../models/player_progress.dart';
import 'progress_service.dart';

/// Gives every screen access to the saved progress and the question bank.
/// Screens that read [progress] rebuild automatically when it changes.
class AppScope extends InheritedNotifier<ProgressService> {
  const AppScope({
    super.key,
    required ProgressService service,
    required this.questions,
    required super.child,
  }) : super(notifier: service);

  final QuestionRepository questions;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found. Wrap the app in AppScope.');
    return scope!;
  }

  ProgressService get service => notifier!;
  PlayerProgress get progress => notifier!.progress;
}
