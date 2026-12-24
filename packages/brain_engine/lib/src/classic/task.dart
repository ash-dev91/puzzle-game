import 'package:brain_engine/src/classic/aliens.dart';
import 'package:brain_engine/src/classic/balls.dart';
import 'package:brain_engine/src/classic/boxes.dart';
import 'package:brain_engine/src/classic/clocks.dart';
import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/leaves.dart';
import 'package:brain_engine/src/classic/odd.dart';
import 'package:brain_engine/src/classic/phone.dart';
import 'package:brain_engine/src/classic/shapes.dart';
import 'package:brain_engine/src/classic/slider.dart';
import 'package:brain_engine/src/classic/spot.dart';
import 'package:brain_engine/src/classic/stars.dart';
import 'package:brain_engine/src/classic/sums.dart';
import 'package:brain_engine/src/classic/train.dart';
import 'package:brain_engine/src/classic/web.dart';
import 'package:brain_engine/src/classic/weights.dart';
import 'package:brain_engine/src/classic/windows.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:meta/meta.dart';

/// One question of a Classic exercise. A round has as many as the player can
/// answer.
@immutable
abstract class ClassicTask {
  /// Creates a question at a difficulty [step].
  const new({required this.step})
    : assert(step >= firstStep && step <= lastStep, 'No such step: $step');

  /// Makes a random question of [exercise] at [step].
  factory generate(Exercise exercise, int step, SeededRandom random) =>
      switch (exercise) {
        Exercise.balls => BallsTask.generate(step, random),
        Exercise.stars => StarsTask.generate(step, random),
        Exercise.leaves => LeavesTask.generate(step, random),
        Exercise.spot => SpotTask.generate(step, random),
        Exercise.windows => WindowsTask.generate(step, random),
        Exercise.shapes => ShapesTask.generate(step, random),
        Exercise.phone => PhoneTask.generate(step, random),
        Exercise.boxes => BoxesTask.generate(step, random),
        Exercise.sums => SumTask.generate(step, random),
        Exercise.clocks => ClocksTask.generate(step, random),
        Exercise.aliens => AliensTask.generate(step, random),
        Exercise.train => TrainTask.generate(step, random),
        Exercise.web => WebTask.generate(step, random),
        Exercise.slider => SliderTask.generate(step, random),
        Exercise.weights => WeightsTask.generate(step, random),
        Exercise.odd => OddTask.generate(step, random),
      };

  /// The exercise this question belongs to.
  Exercise get exercise;

  /// The difficulty step, from 1 to 12.
  final int step;

  /// How long something is shown before the player may answer.
  int get showMs => 0;

  /// The whole question and its answer as text. Two questions with the same
  /// text are the same question.
  String describe();

  @override
  String toString() => describe();
}
