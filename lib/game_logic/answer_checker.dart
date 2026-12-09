import '../models/question.dart';

/// Checks a player's answer. Pure Dart so it is easy to unit test.
///
/// The answer type depends on the question type:
///  * multipleChoice -> String (the chosen option)
///  * numberInput    -> String (what the child typed)
///  * ordering       -> `List<String>` (items in the child's order)
///  * matching       -> `Map<String, String>` (left text -> chosen right text)
class AnswerChecker {
  static bool isCorrect(Question question, Object? answer) {
    switch (question.type) {
      case QuestionType.multipleChoice:
        return answer is String && answer == question.answer;
      case QuestionType.numberInput:
        return answer is String && _sameNumber(answer, question.answer);
      case QuestionType.ordering:
        if (answer is! List) return false;
        if (answer.length != question.orderedAnswer.length) return false;
        for (var i = 0; i < answer.length; i++) {
          if ('${answer[i]}' != question.orderedAnswer[i]) return false;
        }
        return true;
      case QuestionType.matching:
        if (answer is! Map) return false;
        if (answer.length != question.pairs.length) return false;
        return question.pairs.every((p) => answer[p.left] == p.right);
    }
  }

  static bool _sameNumber(String given, String expected) {
    final a = num.tryParse(given.trim().replaceAll(',', ''));
    final b = num.tryParse(expected.trim());
    if (a == null || b == null) return false;
    return (a - b).abs() < 0.0001;
  }
}
