import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/task.dart';
import 'package:brain_engine/src/puzzles/spotlight.dart';
import 'package:brain_engine/src/seeded_random.dart';

/// A small light moves over a dark picture. What is in it?
///
/// It is the same puzzle as in the daily test, without its own time limit.
class SpotTask extends ClassicTask {
  /// Creates a question.
  const new({required super.step, required this.question});

  /// Makes a random question at [step].
  factory generate(int step, SeededRandom random) =>
      SpotTask(step: step, question: SpotlightQuestion.generate(step, random));

  /// The object, its light and the names to choose from.
  final SpotlightQuestion question;

  @override
  Exercise get exercise => Exercise.spot;

  @override
  String describe() => 'spot|${question.describe()}';
}
