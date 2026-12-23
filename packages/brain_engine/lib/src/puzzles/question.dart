import 'package:brain_engine/src/puzzles/area.dart';
import 'package:meta/meta.dart';

/// One question of any puzzle.
@immutable
abstract class Question {
  /// Creates a question at a difficulty [step].
  const new({required this.step, required this.limitMs})
    : assert(step >= firstStep && step <= lastStep, 'No such step: $step');

  /// The brain area this question trains.
  Area get area;

  /// The difficulty step, from 1 to 12.
  final int step;

  /// Time allowed for the answer, in milliseconds.
  final int limitMs;

  /// How long the shapes flash or the birds fly before the clock starts.
  /// Zero for puzzles that have nothing to show first.
  int get showMs => 0;

  /// The whole question and its answer as text.
  ///
  /// Two questions with the same text are the same question. The daily test
  /// is locked down by comparing this text with a saved copy.
  String describe();

  @override
  String toString() => describe();
}
