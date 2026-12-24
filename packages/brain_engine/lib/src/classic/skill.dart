import 'dart:math';

import 'package:brain_engine/src/classic/level.dart';
import 'package:brain_engine/src/classic/round.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/growth.dart';
import 'package:brain_engine/src/scoring/practice.dart';

/// Works out from a player's rounds how good they are at an exercise.
///
/// A skill is a difficulty step with decimals. It runs over all three levels,
/// so 5.0 is the start of Master.
abstract final class ClassicSkill {
  /// How far one round moves the skill towards what that round showed.
  static const double _roundStep = 0.5;

  /// A round without points shows a skill this far below its level.
  static const double _below = 2;

  /// A level still fits a skill that is this far below its first step.
  static const double _slack = 0.5;

  /// What [round] shows by itself. Gold is the start of the next level.
  static double shownBy(RoundResult round) {
    final RoundResult(:level, :score) = round;
    final toGold = level.lastTaskStep + 1 - level.firstTaskStep + _below;
    final skill =
        level.firstTaskStep -
        _below +
        toGold * score / level.pointsFor(Medal.gold);
    return skill.clamp(firstStep, lastStep).toDouble();
  }

  /// The skill after [round]. [before] is null when it was the first one.
  ///
  /// Gold never lowers the skill, because a round can't show more than that. It
  /// also counts in full at once, because it opens the next level.
  static double after(double? before, RoundResult round) {
    final shown = shownBy(round);
    if (before == null) return shown;
    return round.medal == Medal.gold
        ? max(before, shown)
        : before + _roundStep * (shown - before);
  }

  /// Whether [level] isn't too hard for [skill].
  static bool fits(double skill, Level level) =>
      skill >= level.firstTaskStep - _slack;
}
