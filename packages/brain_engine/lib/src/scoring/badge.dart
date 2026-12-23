import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/growth.dart';
import 'package:brain_engine/src/scoring/score.dart';

/// A one-time award.
enum Badge {
  /// Finish the first daily test.
  firstLight('first_light'),

  /// Reach a 7-day streak.
  fullWeek('full_week'),

  /// Reach a 30-day streak.
  fullMonth('full_month'),

  /// Give 10 right answers in a row with the full speed bonus.
  quickThinker('quick_thinker'),

  /// Score 60% or more in all four areas, within 5 points of each other.
  allRounder('all_rounder'),

  /// Beat yesterday's weakest area by 20 points.
  comeback('comeback'),

  /// Win the crown at least once in every area.
  fourCrowns('four_crowns'),

  /// Fill the whole brain to 100%.
  fullColour('full_colour');

  new(this.key);

  /// The name used in saved data. Never change it.
  final String key;

  /// The badge whose [Badge.key] is [key], or null for an unknown one.
  static Badge? fromKey(String key) =>
      values.where((badge) => badge.key == key).firstOrNull;

  /// Quick answers in a row needed for [quickThinker].
  static const int quickAnswersNeeded = 10;

  /// The badges earned by finishing a daily test, including any won before.
  static Set<Badge> afterTest({
    required TestResult today,
    required TestResult? yesterday,
    required int streak,
    required Set<Area> crownsWon,
    required Iterable<AreaProgress> progress,
  }) => {
    firstLight,
    ...forStreak(streak),
    if (today.scores.values.every((score) => score >= 60) && today.spread <= 5)
      allRounder,
    if (yesterday != null &&
        today.scores[yesterday.weakest]! -
                yesterday.scores[yesterday.weakest]! >=
            20)
      comeback,
    if (crownsWon.length == Area.values.length) fourCrowns,
    if (isFullColour(progress)) fullColour,
  };

  /// The badges for a [streak] of days, including any won before.
  static Set<Badge> forStreak(int streak) => {
    if (streak >= 7) fullWeek,
    if (streak >= 30) fullMonth,
  };

  /// Whether every area is filled to 100%.
  static bool isFullColour(Iterable<AreaProgress> progress) =>
      progress.every((area) => area.growth >= 100);

  /// The length of the run of quick answers after [outcome].
  static int quickRunAfter(int run, Outcome outcome) =>
      outcome.isQuick ? run + 1 : 0;
}
