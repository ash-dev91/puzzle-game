import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// A sum to work out.
class SumTask extends ClassicTask {
  /// Creates a question that asks for the [answer] to [sum].
  const new({required super.step, required this.sum, required this.answer});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (sum, answer) = _make(step, random);
    return SumTask(step: step, sum: sum, answer: answer);
  }

  /// The sum as it is written, such as `6 × 7 − 15`.
  final String sum;

  /// What it comes to. Never below 1.
  final int answer;

  @override
  Exercise get exercise => Exercise.sums;

  @override
  String describe() => 'sums|$step|$sum|$answer';

  static (String, int) _make(int step, SeededRandom random) {
    final between = random.between;
    (String, int) plus(int a, int b) => ('$a + $b', a + b);
    (String, int) minus(int a, int b) => ('$a − $b', a - b);
    (String, int) times(int a, int b) => ('$a × $b', a * b);
    switch (step) {
      case 1:
        final total = between(4, 10);
        final a = between(1, total - 1);
        return plus(a, total - a);
      case 2:
        final a = between(4, 10);
        return minus(a, between(1, a - 1));
      case 3:
        // Always past ten.
        final a = between(3, 9);
        return plus(a, between(11 - a, 9));
      case 4:
        // Always back past ten.
        final answer = between(3, 9);
        final b = between(11 - answer, 9);
        return minus(answer + b, b);
      case 5:
        return times(between(2, 5), between(3, 9));
      case 6:
        return times(between(4, 9), between(4, 9));
      case 7:
        final b = between(3, 9);
        final answer = between(3, 9);
        return ('${b * answer} ÷ $b', answer);
      case 8:
        return times(between(6, 9), between(6, 12));
      case 9:
        final (sum, answer) = times(between(3, 6), between(3, 9));
        final c = between(4, 19);
        return ('$sum + $c', answer + c);
      case 10:
        final (sum, answer) = times(between(4, 9), between(4, 9));
        final c = between(3, 15);
        return ('$sum − $c', answer - c);
      case 11:
        final (sum, answer) = times(between(6, 9), between(6, 9));
        final c = between(16, 49);
        return ('$sum + $c', answer + c);
      default:
        final (sum, answer) = times(between(6, 9), between(6, 12));
        final c = between(17, 35);
        return ('$sum − $c', answer - c);
    }
  }
}
