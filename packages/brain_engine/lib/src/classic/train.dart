import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// A train carries numbers past, one on each wagon. What do they add up to?
class TrainTask extends ClassicTask {
  /// Creates a question.
  const new({required super.step, required this.numbers, required this.eachMs});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (count, most, minus, eachMs) = _rules[step - 1];
    while (true) {
      // The first wagon always adds.
      final signs = [
        1,
        ...random.shuffled([
          for (var i = 1; i < count; i++)
            if (i <= minus) -1 else 1,
        ]),
      ];
      final numbers = [
        for (final sign in signs) sign * random.between(1, most),
      ];
      if (_isFair(numbers)) {
        return TrainTask(step: step, numbers: numbers, eachMs: eachMs);
      }
    }
  }

  /// Whether the total never drops below 1 on the way, and no wagon looks like
  /// the one before it.
  static bool _isFair(List<int> numbers) {
    var total = 0;
    for (final (place, number) in numbers.indexed) {
      total += number;
      if (total < 1) return false;
      if (place > 0 && number.abs() == numbers[place - 1].abs()) return false;
    }
    return true;
  }

  /// How many numbers there are, the largest one, how many of them count down,
  /// and the time between two wagons.
  static const List<(int, int, int, int)> _rules = [
    (3, 5, 0, 950),
    (3, 9, 0, 950),
    (3, 9, 0, 800),
    (4, 9, 0, 850),
    (4, 9, 1, 900),
    (5, 9, 1, 850),
    (5, 9, 2, 850),
    (5, 12, 2, 800),
    (6, 15, 2, 900),
    (6, 20, 2, 900),
    (7, 20, 2, 850),
    (7, 20, 3, 800),
  ];

  /// How many wagons fit in the picture.
  static const double wagonsInSight = 1.6;

  /// Where the first wagon stands at the start, in wagons beyond the edge.
  static const double _wait = 0.35;

  /// The numbers in the order they pass. Those below zero count down.
  final List<int> numbers;

  /// The time between two wagons.
  final int eachMs;

  /// What the numbers add up to. Never below 1.
  int get answer => numbers.reduce((a, b) => a + b);

  /// Where the middle of a wagon is after [ms], in wagons from the left edge.
  /// The engine has the place -1. The wagon after the last number carries the
  /// total and stops in the middle.
  double placeOf(int wagon, double ms) =>
      wagonsInSight + _wait + wagon - (ms < showMs ? ms : showMs) / eachMs;

  @override
  Exercise get exercise => Exercise.train;

  /// Until the wagon with the total is in the middle.
  @override
  int get showMs =>
      ((numbers.length + _wait + wagonsInSight / 2) * eachMs).round();

  @override
  String describe() => 'train|$step|${numbers.join(' ')}|$eachMs|$answer';
}
