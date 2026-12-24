import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/puzzles/number.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// A number shows on a phone that rings. Type it once the screen is dark.
class PhoneTask extends ClassicTask {
  /// Creates a question.
  const new({required super.step, required this.digits, required this.readMs});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (length, readMs) = _rules[step - 1];
    return PhoneTask(
      step: step,
      digits: NumberQuestion.digitsToRemember(length, random),
      readMs: readMs,
    );
  }

  /// How many digits there are, and how long they show.
  static const List<(int, int)> _rules = [
    (4, 1700),
    (4, 1400),
    (5, 1900),
    (5, 1600),
    (6, 2200),
    (6, 1900),
    (7, 2500),
    (7, 2100),
    (8, 2800),
    (8, 2400),
    (9, 3000),
    (9, 2600),
  ];

  /// The number. It never starts with a zero.
  final String digits;

  /// How long the number shows.
  final int readMs;

  @override
  Exercise get exercise => Exercise.phone;

  @override
  int get showMs => readMs;

  @override
  String describe() => 'phone|$step|$digits|$readMs';
}
