import 'dart:math';

import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/level.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/growth.dart';
import 'package:brain_engine/src/scoring/practice.dart';
import 'package:meta/meta.dart';

/// One round of a Classic exercise: as many questions as fit in the time.
@immutable
class ClassicRound {
  /// Starts a round at the step of [level] that is nearest to the [skill] of
  /// the player, or at the easiest one.
  new start(this.exercise, [this.level = Level.junior, double skill = 0])
    : step = skill.floor().clamp(level.firstTaskStep, level.lastTaskStep),
      rightCount = 0,
      wrongCount = 0,
      rightInARow = 0,
      _worth = 0;

  const new _({
    required this.exercise,
    required this.level,
    required this.step,
    required this.rightCount,
    required this.wrongCount,
    required this.rightInARow,
    required this._worth,
  });

  /// How long the clock of a round runs. It stands still while the player
  /// sees whether an answer was right.
  static const int lengthMs = 45000;

  /// How much of the time a wrong answer takes away. Without this, tapping
  /// anything as fast as possible would win medals.
  static const int wrongCostMs = 2000;

  /// The exercise that is played.
  final Exercise exercise;

  /// How hard it is played.
  final Level level;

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
  int get score {
    final most = level.mostPoints;
    return min(most, most * _worth / exercise.fullRound(level)).round();
  }

  /// What is saved when the time is up.
  RoundResult get result => RoundResult(
    exercise: exercise,
    level: level,
    score: score,
    rightCount: rightCount,
    wrongCount: wrongCount,
  );

  /// The round after one more answer. A right answer makes the next question
  /// one step harder, and a wrong one makes it two steps easier, both within
  /// the level. Each step is worth a tenth more than the one below.
  ClassicRound after({required bool right}) => ClassicRound._(
    exercise: exercise,
    level: level,
    step: right
        ? min(level.lastTaskStep, step + 1)
        : max(level.firstTaskStep, step - 2),
    rightCount: rightCount + (right ? 1 : 0),
    wrongCount: wrongCount + (right ? 0 : 1),
    rightInARow: right ? rightInARow + 1 : 0,
    worth: _worth + (right ? 1 + 0.1 * (step - level.firstTaskStep) : 0),
  );
}

/// How a round ended.
@immutable
class RoundResult {
  /// Creates a result.
  const new({
    required this.exercise,
    required this.level,
    required this.score,
    required this.rightCount,
    required this.wrongCount,
  });

  /// The exercise that was played.
  final Exercise exercise;

  /// How hard it was played.
  final Level level;

  /// The points, up to the most of the [level].
  final int score;

  /// How many answers were right.
  final int rightCount;

  /// How many answers were wrong.
  final int wrongCount;

  /// The medal for this round, or null below bronze.
  Medal? get medal => level.medalFor(score);
}

/// The brain at the end of a day in the Classic mode.
@immutable
class ClassicBrain {
  /// Creates the brain that belongs to the finished [rounds] of a day.
  new(Iterable<RoundResult> rounds)
    : scores = {for (final round in rounds) round.exercise.area: round.score};

  /// The points that fill one part of the brain.
  static const int fullPart = 1000;

  /// Points in each area, from 0 to [fullPart].
  final Map<Area, int> scores;

  /// All points together.
  int get total => scores.values.fold(0, (sum, score) => sum + score);

  /// The average of the four parts.
  double get average => total / Area.values.length;

  /// The areas from the fewest points to the most.
  List<Area> get fromWeakest =>
      [...scores.keys]..sort((a, b) => scores[a]!.compareTo(scores[b]!));

  /// The area with the most points, or null when there are no points at all.
  Area? get strongest => total == 0 ? null : fromWeakest.last;
}
