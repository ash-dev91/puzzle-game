import 'dart:math';

import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/score.dart';
import 'package:meta/meta.dart';

/// Eight questions in one area that get harder or easier as you play.
@immutable
class PracticeRun {
  /// Starts a practice at a difficulty [step].
  const new start(this.step)
    : startStep = step,
      highestStep = step,
      answered = 0,
      rightCount = 0,
      score = 0,
      _rightInARow = 0;

  const new _({
    required this.startStep,
    required this.step,
    required this.highestStep,
    required this.answered,
    required this.rightCount,
    required this.score,
    required this._rightInARow,
  });

  /// How many questions a practice has.
  static const int length = 8;

  /// Points for a question, for each difficulty step.
  static const int pointsPerStep = 10;

  /// The step of the first question.
  final int startStep;

  /// The step of the next question.
  final int step;

  /// The highest step reached in this practice.
  final int highestStep;

  /// Questions answered so far.
  final int answered;

  /// Right answers so far.
  final int rightCount;

  /// Points so far, kept as a decimal.
  final double score;

  final int _rightInARow;

  /// Whether all questions are answered.
  bool get isFinished => answered == length;

  /// The practice after one more answer. Two right answers in a row move the
  /// step up, and one wrong answer moves it down.
  ///
  /// Until the first mistake, one quick answer is enough to move up, so that a
  /// strong player soon gets questions that fit.
  PracticeRun after(Outcome outcome) {
    assert(!isFinished, 'The practice is already finished');
    final isFlawless = rightCount == answered;
    final movesUp =
        outcome.right && (_rightInARow == 1 || (isFlawless && outcome.isQuick));
    final next = switch (outcome.right) {
      true => movesUp ? min(lastStep, step + 1) : step,
      false => max(firstStep, step - 1),
    };
    return PracticeRun._(
      startStep: startStep,
      step: next,
      highestStep: max(highestStep, next),
      answered: answered + 1,
      rightCount: rightCount + (outcome.right ? 1 : 0),
      score: score + outcome.score(pointsPerStep * outcome.step),
      rightInARow: outcome.right && !movesUp ? _rightInARow + 1 : 0,
    );
  }
}

/// The medal for the best practice in a puzzle.
enum Medal {
  /// From 150 points.
  bronze(150),

  /// From 400 points.
  silver(400),

  /// From 600 points.
  gold(600);

  new(this.points);

  /// The points it takes.
  final int points;

  /// The medal for [bestPoints], or null below bronze.
  static Medal? of(num bestPoints) =>
      values.reversed.where((medal) => bestPoints >= medal.points).firstOrNull;

  /// The next medal to win after [bestPoints], or null after gold.
  static Medal? nextAfter(num bestPoints) =>
      values.where((medal) => bestPoints < medal.points).firstOrNull;
}
