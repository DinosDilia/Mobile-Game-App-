/// The four PISA mathematical content areas.
enum MathCategory {
  quantity('Quantity', '🔢'),
  space('Space & Shape', '📐'),
  change('Change & Relationships', '📈'),
  data('Uncertainty & Data', '📊');

  const MathCategory(this.label, this.emoji);
  final String label;
  final String emoji;
}

enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const Difficulty(this.label);
  final String label;
}

/// The three PISA mathematical processes.
enum MathProcess { formulate, employ, interpret }

enum QuestionType { multipleChoice, numberInput, ordering, matching }

/// A picture shown with a question (bar graph, table, sudoku grid, emoji row).
class QuestionVisual {
  const QuestionVisual({
    required this.kind,
    this.title = '',
    this.labels = const [],
    this.values = const [],
    this.headers = const [],
    this.rows = const [],
    this.text = '',
  });

  /// One of: bar, table, grid, emoji.
  final String kind;
  final String title;
  final List<String> labels;
  final List<num> values;
  final List<String> headers;
  final List<List<String>> rows;
  final String text;

  factory QuestionVisual.fromJson(Map<String, dynamic> json) {
    return QuestionVisual(
      kind: json['kind'] as String,
      title: (json['title'] as String?) ?? '',
      labels: ((json['labels'] as List?) ?? const []).map((e) => '$e').toList(),
      values: ((json['values'] as List?) ?? const []).map((e) => e as num).toList(),
      headers: ((json['headers'] as List?) ?? const []).map((e) => '$e').toList(),
      rows: ((json['rows'] as List?) ?? const [])
          .map((r) => (r as List).map((e) => '$e').toList())
          .toList(),
      text: (json['text'] as String?) ?? '',
    );
  }
}

class MatchPair {
  const MatchPair({required this.left, required this.right});
  final String left;
  final String right;
}

class Question {
  const Question({
    required this.id,
    required this.location,
    required this.category,
    required this.difficulty,
    required this.process,
    required this.type,
    required this.icon,
    required this.scenario,
    required this.text,
    required this.explanation,
    required this.hint,
    required this.skill,
    this.options = const [],
    this.answer = '',
    this.orderedAnswer = const [],
    this.items = const [],
    this.pairs = const [],
    this.prefix = '',
    this.suffix = '',
    this.unit = '',
    this.visual,
  });

  final String id;

  /// Location id (1-5) this question belongs to.
  final int location;
  final MathCategory category;
  final Difficulty difficulty;
  final MathProcess process;
  final QuestionType type;
  final String icon;
  final String scenario;
  final String text;
  final String explanation;
  final String hint;
  final String skill;

  /// Multiple choice options.
  final List<String> options;

  /// Correct answer for multiple choice / number input.
  final String answer;

  /// Correct order for ordering questions.
  final List<String> orderedAnswer;
  final List<String> items;
  final List<MatchPair> pairs;
  final String prefix;
  final String suffix;
  final String unit;
  final QuestionVisual? visual;

  factory Question.fromJson(Map<String, dynamic> json) {
    final type = QuestionType.values.byName(json['type'] as String);
    final rawAnswer = json['answer'];
    return Question(
      id: json['id'] as String,
      location: json['location'] as int,
      category: MathCategory.values.byName(json['category'] as String),
      difficulty: Difficulty.values.byName(json['difficulty'] as String),
      process: MathProcess.values.byName(json['process'] as String),
      type: type,
      icon: (json['icon'] as String?) ?? '❓',
      scenario: json['scenario'] as String,
      text: json['text'] as String,
      explanation: json['explanation'] as String,
      hint: json['hint'] as String,
      skill: json['skill'] as String,
      options: ((json['options'] as List?) ?? const []).map((e) => '$e').toList(),
      answer: rawAnswer is String ? rawAnswer : '',
      orderedAnswer: rawAnswer is List ? rawAnswer.map((e) => '$e').toList() : const [],
      items: ((json['items'] as List?) ?? const []).map((e) => '$e').toList(),
      pairs: ((json['pairs'] as List?) ?? const [])
          .map((p) => MatchPair(left: p['left'] as String, right: p['right'] as String))
          .toList(),
      prefix: (json['prefix'] as String?) ?? '',
      suffix: (json['suffix'] as String?) ?? '',
      unit: (json['unit'] as String?) ?? '',
      visual: json['visual'] == null
          ? null
          : QuestionVisual.fromJson(json['visual'] as Map<String, dynamic>),
    );
  }
}
