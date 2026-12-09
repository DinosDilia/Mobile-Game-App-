import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/question.dart';

/// Loads the question bank from assets/data/questions.json.
class QuestionRepository {
  QuestionRepository(this.questions);

  final List<Question> questions;

  static const assetPath = 'assets/data/questions.json';

  static Future<QuestionRepository> load() async {
    final source = await rootBundle.loadString(assetPath);
    return QuestionRepository(parse(source));
  }

  /// Parses JSON text. Separate from [load] so it can be unit tested.
  static List<Question> parse(String source) {
    final data = jsonDecode(source) as Map<String, dynamic>;
    return (data['questions'] as List)
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  List<Question> forLocation(int locationId) =>
      questions.where((q) => q.location == locationId).toList();
}
