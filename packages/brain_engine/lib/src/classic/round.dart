import 'dart:math';

import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:meta/meta.dart';

/// One round of a Classic exercise: as many questions as fit in the time.
@immutable
class ClassicRound {
  /// Starts a round at the easiest step.
  const new start(this.exercise)
    : step = firstStep,
      rightCount = 0,
      wrongCount = 0,
      rightInARow = 0,
      _worth = 0;

  const new _({
    required this.exercise,
    required this.step,
    required this.rightCount,
    required this.wrongCount,
    required this.rightInARow,
    required this._worth,
  });

  /// How long the clock of a round runs. It stands still while the player
  /// sees whether an answer was right.
  static const int lengthMs = 45000;

  /// The most points in one round.
  static const int fullScore = 1000;

  /// The exercise that is played.
  final Exercise exercise;

  /// The step of the next question.
  final int step;

  /// Right answers so far.
  final int rightCount;

  /// Wrong answers so far.
  final int wrongCount;

  /// Right answers since the last wrong one.
  final int rightInARow;

  /// The right answers so far, counted in questions of the easiest step.
  final double _worth;

  /// Points so far.
  int get score =>
      min(fullScore, fullScore * _worth / exercise.fullRound).round();

  /// The round after one more answer. A right answer makes the next question
  /// one step harder, and a wrong one makes it two steps easier. The hardest
  /// question is worth about twice as much as the easiest.
  ClassicRound after({required bool right}) => ClassicRound._(
    exercise: exercise,
    step: right ? min(lastStep, step + 1) : max(firstStep, step - 2),
    rightCount: rightCount + (right ? 1 : 0),
    wrongCount: wrongCount + (right ? 0 : 1),
    rightInARow: right ? rightInARow + 1 : 0,
    worth: _worth + (right ? 1 + 0.1 * (step - firstStep) : 0),
  );
}

/// The brain at the end of a day in the Classic mode.
@immutable
class ClassicBrain {
  /// Creates the brain that belongs to the finished [rounds] of a day.
  new(Iterable<ClassicRound> rounds)
    : scores = {for (final round in rounds) round.exercise.area: round.score};

  /// Points in each area, from 0 to 1000.
  final Map<Area, int> scores;

  /// All points together.
  int get total => scores.values.fold(0, (sum, score) => sum + score);

  /// The areas from the fewest points to the most.
  List<Area> get fromWeakest =>
      [...scores.keys]..sort((a, b) => scores[a]!.compareTo(scores[b]!));

  /// The area with the most points, or null when there are no points at all.
  Area? get strongest => total == 0 ? null : fromWeakest.last;
}
