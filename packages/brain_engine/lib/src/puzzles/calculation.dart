import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:brain_engine/src/puzzles/question.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Find the missing number.
class CalculationQuestion extends Question {
  /// Creates a question from its [tokens], where [unknown] marks the gap.
  const new({
    required super.step,
    required super.limitMs,
    required this.tokens,
    required this.answer,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (tokens, answer) = _make(step, random);
    return CalculationQuestion(
      step: step,
      limitMs: _limitsMs[step - 1],
      tokens: tokens,
      answer: answer,
    );
  }

  /// The token that stands for the missing number.
  static const String unknown = '?';

  static const List<int> _limitsMs = [
    10000, 10000, 11000, 12000, 10000, 12000, //
    14000, 15000, 18000, 20000, 22000, 25000,
  ];

  /// The sum, split into numbers and signs. For example `11 + ? = 13`.
  final List<String> tokens;

  /// The one whole number that fits the gap.
  final int answer;

  @override
  Puzzle get puzzle => Puzzle.missing;

  @override
  String describe() => 'calc|$step|${tokens.join(' ')}|$answer';

  static (List<String>, int) _make(int step, SeededRandom random) {
    final between = random.between;
    while (true) {
      switch (step) {
        case 1:
          final (a, x) = (between(2, 15), between(2, 9));
          if (a + x <= 20) return (_sum('$a + ? = ${a + x}'), x);
        case 2:
          final (x, c) = (between(3, 15), between(5, 20));
          if (c + x <= 30) return (_sum('${c + x} − ? = $c'), x);
        case 3:
          final (x, b) = (between(11, 40), between(11, 40));
          if (x + b <= 60) return (_sum('? + $b = ${x + b}'), x);
        case 4:
          final (a, x) = (between(31, 99), between(12, 69));
          final borrows = a % 10 < x % 10;
          if (borrows && a - x >= 5) return (_sum('$a − ? = ${a - x}'), x);
        case 5:
          final (a, x) = (between(2, 9), between(2, 9));
          return (_sum('$a × ? = ${a * x}'), x);
        case 6:
          final (x, c) = (between(3, 12), between(3, 12));
          return (_sum('${c * x} ÷ ? = $c'), x);
        case 7:
          final (a, x, b) = (between(3, 9), between(3, 9), between(2, 20));
          return (_sum('$a × ? + $b = ${a * x + b}'), x);
        case 8:
          final (a, x, b) = (between(3, 12), between(4, 12), between(5, 30));
          if (a * x > b) return (_sum('$a × ? − $b = ${a * x - b}'), x);
        case 9:
          final (a, x, b) = (between(2, 12), between(2, 12), between(3, 9));
          return (_sum('( $a + ? ) × $b = ${(a + x) * b}'), x);
        case 10:
          final (a, x) = (between(3, 9), between(4, 12));
          final (b, d) = (between(3, 9), between(1, 9));
          final product = a * x - d;
          final c = product ~/ b;
          if (a != b && product % b == 0 && c >= 2 && c <= 12) {
            return (_sum('$a × ? = $b × $c + $d'), x);
          }
        case 11:
          final (a, c, b) = (between(4, 12), between(4, 12), between(5, 40));
          return (_sum('? ÷ $a + $b = ${c + b}'), a * c);
        case 12:
          final (a, x) = (between(6, 12), between(11, 25));
          final (c, d) = (between(6, 12), between(6, 19));
          final b = a * x - c * d;
          if (a != c && b >= 5 && b <= 60) {
            return (_sum('$a × ? − $b = $c × $d'), x);
          }
        default:
          throw ArgumentError.value(step, 'step');
      }
    }
  }

  static List<String> _sum(String text) => List.unmodifiable(text.split(' '));
}
