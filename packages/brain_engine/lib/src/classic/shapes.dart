import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/puzzles/shape.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// Shapes show one after another. Tap them in the same order.
class ShapesTask extends ClassicTask {
  /// Creates a question.
  const new({
    required super.step,
    required this.sequence,
    required this.eachMs,
  });

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) {
    final (length, eachMs) = _rules[step - 1];
    return ShapesTask(
      step: step,
      sequence: shapesInARow(length, random),
      eachMs: eachMs,
    );
  }

  /// How many shapes there are, and how long each one shows.
  static const List<(int, int)> _rules = [
    (3, 620),
    (3, 520),
    (4, 600),
    (4, 500),
    (5, 560),
    (5, 480),
    (6, 540),
    (6, 460),
    (7, 500),
    (7, 430),
    (8, 470),
    (8, 400),
  ];

  /// The pause before the first shape.
  static const int leadInMs = 250;

  /// The shapes in the order they show.
  final List<Shape> sequence;

  /// How long each shape shows.
  final int eachMs;

  @override
  Exercise get exercise => Exercise.shapes;

  @override
  int get showMs => leadInMs + sequence.length * eachMs;

  /// The place in [sequence] of the shape that shows after [ms], or null.
  int? shownAt(double ms) {
    if (ms < leadInMs) return null;
    final place = (ms - leadInMs) ~/ eachMs;
    return place < sequence.length ? place : null;
  }

  @override
  String describe() =>
      'shapes|$step|${sequence.map((shape) => shape.name).join(' ')}|$eachMs';
}
