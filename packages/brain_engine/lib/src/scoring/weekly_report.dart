import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/score.dart';
import 'package:meta/meta.dart';

/// How each area did in the daily tests of one week, Monday to Sunday.
@immutable
class WeeklyReport {
  const new _({
    required this.monday,
    required this.scores,
    required this.averages,
    required this.changes,
  });

  /// Daily tests a week needs for a report.
  static const int testsNeeded = 2;

  /// The report of the week that starts on [monday], or null with too few
  /// tests in [results].
  static WeeklyReport? of(Map<Day, TestResult> results, Day monday) {
    assert(monday.weekday == DateTime.monday, 'A week starts on a Monday');
    final week = [for (var i = 0; i < 7; i++) results[monday + i]];
    if (week.nonNulls.length < testsNeeded) return null;
    final before = [for (var i = 0; i < 7; i++) ?results[monday + (i - 7)]];
    final averages = {
      for (final area in Area.values) area: _average(week.nonNulls, area),
    };
    return WeeklyReport._(
      monday: monday,
      scores: {
        for (final area in Area.values)
          area: [for (final result in week) result?.scores[area]],
      },
      averages: averages,
      changes: before.isEmpty
          ? null
          : {
              for (final area in Area.values)
                area: averages[area]! - _average(before, area),
            },
    );
  }

  /// The Monday of the last week that is over on [today].
  static Day lastWeek(Day today) => weekOf(today) + -7;

  /// The Monday of the week of [day].
  static Day weekOf(Day day) => day + (1 - day.weekday);

  static double _average(Iterable<TestResult> results, Area area) =>
      results.map((result) => result.scores[area]!).reduce((a, b) => a + b) /
      results.length;

  /// The first day of the week.
  final Day monday;

  /// Seven scores for each area, with null for a missed day.
  final Map<Area, List<double?>> scores;

  /// The average score of each area.
  final Map<Area, double> averages;

  /// The change in each average since the week before, or null if that week
  /// had no tests.
  final Map<Area, double>? changes;

  /// The area with the lowest average, which the tip is about.
  Area get weakest =>
      Area.values.reduce((a, b) => averages[b]! < averages[a]! ? b : a);
}
