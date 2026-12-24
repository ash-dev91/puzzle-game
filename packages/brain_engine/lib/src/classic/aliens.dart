import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/sums.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Aliens carry numbers down to the ground. Tap the one with the answer to the
/// sum before it lands.
class AliensTask extends ClassicTask {
  /// Creates a question.
  const new({
    required super.step,
    required this.sum,
    required this.numbers,
    required this.place,
    required this.landMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final SumTask(:sum, :answer) = SumTask.generate(step, random);
    final (count, landMs) = _rules[step - 1];
    final others = [
      for (final gap in random.shuffled(const [1, -1, 2, -2, 3, -3, 4]))
        if (answer + gap > 0) answer + gap,
    ];
    final wrong = [
      // It has the same last digit, so nobody gets away with half a sum.
      if (answer > 20) answer + (random.coin() ? 10 : -10),
      ...others,
    ];
    final numbers = random.shuffled([answer, ...wrong.take(count - 1)]);
    return AliensTask(
      step: step,
      sum: sum,
      numbers: numbers,
      place: numbers.indexOf(answer),
      landMs: landMs,
    );
  }

  /// How many aliens there are, and how long they take to the ground.
  static const List<(int, int)> _rules = [
    (3, 8000),
    (3, 7500),
    (3, 7000),
    (3, 6500),
    (4, 7500),
    (4, 7000),
    (4, 6500),
    (4, 6500),
    (5, 9000),
    (5, 8500),
    (5, 8000),
    (5, 7500),
  ];

  /// The sum as it is written, such as `6 × 7 − 15`.
  final String sum;

  /// What each alien carries, from left to right.
  final List<int> numbers;

  /// Which alien is right, counted from 0.
  final int place;

  /// How long the aliens take to the ground.
  final int landMs;

  /// What the sum comes to.
  int get answer => numbers[place];

  @override
  Exercise get exercise => Exercise.aliens;

  @override
  String describe() => 'aliens|$step|$sum|${numbers.join(' ')}|$answer|$landMs';
}
