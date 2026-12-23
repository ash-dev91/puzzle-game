import 'dart:math';

import 'package:brain_engine/src/daily_test.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/puzzles/puzzle.dart';
import 'package:meta/meta.dart';

/// How fast an answer was, from 0 to 1.
///
/// Answering in the first quarter of the time gives the full 1.
double speedPart({required int usedMs, required int limitMs}) =>
    ((limitMs - usedMs) / (0.75 * limitMs)).clamp(0, 1).toDouble();

/// The score for one question worth [points].
///
/// A right answer earns 70% at once and speed earns the other 30%.
double questionScore({
  required num points,
  required bool right,
  required int usedMs,
  required int limitMs,
}) => right
    ? points * (0.7 + 0.3 * speedPart(usedMs: usedMs, limitMs: limitMs))
    : 0;

/// How one question went.
@immutable
class Outcome {
  /// Creates an outcome.
  const new({
    required this.puzzle,
    required this.step,
    required this.right,
    required this.usedMs,
    required this.limitMs,
  });

  /// The puzzle of the question.
  final Puzzle puzzle;

  /// The area of the question.
  Area get area => puzzle.area;

  /// The difficulty step of the question.
  final int step;

  /// Whether the answer was right.
  final bool right;

  /// How long the answer took.
  final int usedMs;

  /// How long it was allowed to take.
  final int limitMs;

  /// The score if the question is worth [points].
  double score(num points) => questionScore(
    points: points,
    right: right,
    usedMs: usedMs,
    limitMs: limitMs,
  );

  /// Whether the answer was right and earned the full speed bonus.
  bool get isQuick => right && speedPart(usedMs: usedMs, limitMs: limitMs) >= 1;
}

/// The result of a whole test: a score from 0 to 100 for each area.
@immutable
class TestResult {
  /// Creates a result from saved numbers.
  const new({required this.scores, required this.usedMs});

  /// Adds up [outcomes], which are in the order of the test.
  factory of(List<Outcome> outcomes) {
    assert(outcomes.length == DailyTest.length, 'The test is not finished');
    final scores = {for (final area in Area.values) area: 0.0};
    final usedMs = {for (final area in Area.values) area: 0};
    for (final (index, outcome) in outcomes.indexed) {
      final points = DailyTest.points[DailyTest.placeInArea(index)];
      scores[outcome.area] = scores[outcome.area]! + outcome.score(points);
      usedMs[outcome.area] = usedMs[outcome.area]! + outcome.usedMs;
    }
    return TestResult(
      scores: Map.unmodifiable(scores),
      usedMs: Map.unmodifiable(usedMs),
    );
  }

  /// Points per area, kept as decimals.
  final Map<Area, double> scores;

  /// Answering time per area. It decides the crown when two areas tie.
  final Map<Area, int> usedMs;

  /// The average of the four areas.
  double get overall =>
      scores.values.reduce((a, b) => a + b) / Area.values.length;

  /// Whole percents per area, as the player sees them.
  Map<Area, int> get rounded => {
    for (final area in Area.values) area: scores[area]!.round(),
  };

  /// The strongest area, or null when every answer was wrong.
  Area? get crown {
    Area? best;
    for (final area in Area.values) {
      if (scores[area]! <= 0) continue;
      if (best == null ||
          scores[area]! > scores[best]! ||
          (scores[area] == scores[best] && usedMs[area]! < usedMs[best]!)) {
        best = area;
      }
    }
    return best;
  }

  /// The gap between the strongest and weakest area.
  double get spread => scores.values.reduce(max) - scores.values.reduce(min);

  /// The area with the lowest score.
  Area get weakest =>
      Area.values.reduce((a, b) => scores[b]! < scores[a]! ? b : a);
}
