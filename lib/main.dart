import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/question_repository.dart';
import 'screens/splash_screen.dart';
import 'services/app_scope.dart';
import 'services/audio_service.dart';
import 'services/progress_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  final progress = await ProgressService.load();
  final questions = await QuestionRepository.load();
  AudioService.instance.soundOn = progress.progress.soundOn;
  AudioService.instance.musicOn = progress.progress.musicOn;
  await AudioService.instance.init(); // preload sounds so the first tap is instant

  runApp(MathQuestApp(service: progress, questions: questions));
}

class MathQuestApp extends StatelessWidget {
  const MathQuestApp({super.key, required this.service, required this.questions, this.home});

  final ProgressService service;
  final QuestionRepository questions;

  /// Lets tests start on a different screen.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      service: service,
      questions: questions,
      child: MaterialApp(
        title: 'MathQuest',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: home ?? const SplashScreen(),
      ),
    );
  }
}
