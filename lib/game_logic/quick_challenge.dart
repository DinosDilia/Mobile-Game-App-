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

  static const _countThings = ['🍎', '⭐', '🐟', '🚗', '🎈', '🍌'];
  static const _countNames = {
    '🍎': 'apples',
    '⭐': 'stars',
    '🐟': 'fish',
    '🚗': 'cars',
    '🎈': 'balloons',
    '🍌': 'bananas',
  };

  /// Builds a random easy challenge. Six kinds, all at the same easy level:
  /// number pattern, addition, shape sides, subtraction, counting and doubling.
  static QuickChallenge generate([Random? random]) {
    final rng = random ?? Random();
    switch (rng.nextInt(6)) {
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
      case 2:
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
      case 3:
        final a = 8 + rng.nextInt(8); // 8..15
        final b = 2 + rng.nextInt(6); // 2..7
        return QuickChallenge(
          prompt: 'How much is $a − $b?',
          options: _numberOptions(a - b, rng),
          answer: '${a - b}',
        );
      case 4:
        final thing = _countThings[rng.nextInt(_countThings.length)];
        final count = 3 + rng.nextInt(7); // 3..9
        return QuickChallenge(
          prompt: 'How many ${_countNames[thing]} can you see?',
          visual: List.filled(count, thing).join(' '),
          options: _numberOptions(count, rng),
          answer: '$count',
        );
      default:
        final n = 2 + rng.nextInt(8); // 2..9
        return QuickChallenge(
          prompt: 'What is double $n?',
          options: _numberOptions(n * 2, rng),
          answer: '${n * 2}',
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
