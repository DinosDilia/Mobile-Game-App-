import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file. Flutter tests draw all text with a blocky
/// placeholder font by default, which makes text much wider than on a phone.
/// Loading the real game font makes layout checks (like overflow) realistic.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('Fredoka')..addFont(rootBundle.load('assets/fonts/Fredoka.ttf'));
  await loader.load();
  await testMain();
}
