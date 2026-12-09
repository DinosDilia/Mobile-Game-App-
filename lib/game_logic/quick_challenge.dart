import 'dart:math';

/// A tiny optional mini-challenge shown on the journey screen.
class QuickChallenge {
  const QuickChallenge({
    required this.prompt,
    required this.options,
    required this.answer,
    this.visual = '',
  });

  final String prompt;
  final String visual;
  final List<String> options;
  final String answer;

  static const _shapes = {
    'triangle': 3,
    'square': 4,
    'pentagon': 5,
    'hexagon': 6,
  };

  /// Builds a random easy challenge: a number pattern, an addition, or a shape.
  static QuickChallenge generate([Random? random]) {
    final rng = random ?? Random();
    switch (rng.nextInt(3)) {
      case 0:
        final step = 2 + rng.nextInt(4); // 2..5
        final start = 1 + rng.nextInt(5);
        final seq = List.generate(4, (i) => start + step * i);
        final answer = start + step * 4;
        return QuickChallenge(
          prompt: 'What number comes next?',
          visual: '${seq.join(', ')}, ❓',
          options: _numberOptions(answer, rng),
          answer: '$answer',
        );
      case 1:
        final a = 3 + rng.nextInt(8);
        final b = 2 + rng.nextInt(8);
        return QuickChallenge(
          prompt: 'How much is $a + $b?',
          options: _numberOptions(a + b, rng),
          answer: '${a + b}',
        );
      default:
        final entry = _shapes.entries.elementAt(rng.nextInt(_shapes.length));
        final options = <String>{'${entry.value}'};
        while (options.length < 3) {
          options.add('${3 + rng.nextInt(4)}');
        }
        return QuickChallenge(
          prompt: 'How many sides does a ${entry.key} have?',
          options: options.toList()..shuffle(rng),
          answer: '${entry.value}',
        );
    }
  }

  static List<String> _numberOptions(int answer, Random rng) {
    final options = <int>{answer};
    while (options.length < 3) {
      final candidate = answer + (rng.nextInt(7) - 3);
      if (candidate > 0) options.add(candidate);
    }
    return (options.toList()..shuffle(rng)).map((e) => '$e').toList();
  }
}
