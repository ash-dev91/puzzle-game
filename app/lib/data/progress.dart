import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';

/// Today's test while it is being played.
@immutable
class DailyRun {
  const new({
    required this.day,
    this.outcomes = const [],
    this.openIndex,
    this.replacedIndex,
  });

  /// The date the test belongs to, even if it is finished after midnight.
  final Day day;

  /// The answers so far, in order.
  final List<Outcome> outcomes;

  /// The question on screen, or null between questions.
  final int? openIndex;

  /// The question that used up the one replacement, if any.
  final int? replacedIndex;

  /// The question to play next.
  int get nextIndex => outcomes.length;

  bool get isComplete => outcomes.length >= DailyTest.length;

  /// The question at [nextIndex], or its replacement.
  Question get nextQuestion => DailyTest.questionAt(
    day,
    nextIndex,
    replacement: replacedIndex == nextIndex ? 1 : 0,
  );

  DailyRun opened() => _with(openIndex: nextIndex);

  DailyRun replaced() => _with(replacedIndex: nextIndex);

  DailyRun answered(Outcome outcome) => _with(outcomes: [...outcomes, outcome]);

  /// Copies the run with no question open unless [openIndex] is given.
  DailyRun _with({
    List<Outcome>? outcomes,
    int? openIndex,
    int? replacedIndex,
  }) => DailyRun(
    day: day,
    outcomes: outcomes ?? this.outcomes,
    openIndex: openIndex,
    replacedIndex: replacedIndex ?? this.replacedIndex,
  );
}

/// Everything the player has achieved.
@immutable
class Progress {
  const new({
    required this.areas,
    this.bestPractice = const {},
    this.lastPractice = const {},
    this.results = const {},
    this.badges = const {},
    this.streak = const Streak(),
    this.quickRun = 0,
    this.run,
  });

  /// A new player.
  factory fresh() => Progress(
    areas: {for (final area in Area.values) area: AreaProgress(area: area)},
  );

  final Map<Area, AreaProgress> areas;

  /// Best practice points in each area's puzzle.
  final Map<Area, double> bestPractice;

  /// The last day a practice was finished in each area.
  final Map<Area, Day> lastPractice;

  /// Every finished daily test.
  final Map<Day, TestResult> results;

  /// Badges won, with the day each was won.
  final Map<Badge, Day> badges;

  final Streak streak;

  /// Right answers in a row with the full speed bonus.
  final int quickRun;

  /// The latest daily test that was started and not finished.
  final DailyRun? run;

  /// How much of the whole brain is lit, from 0 to 100.
  double get growth {
    var total = 0.0;
    for (final area in areas.values) {
      total += area.growth;
    }
    return total / areas.length;
  }

  Level get level => Level.overall(areas.values.map((area) => area.level));

  /// The strongest area over the long run, or null for a new player or a tie.
  Area? get strongest {
    final sorted = [...areas.values]
      ..sort((a, b) => b.growth.compareTo(a.growth));
    final [first, second, ...] = sorted;
    return first.growth > second.growth ? first.area : null;
  }

  /// The unfinished test of [day], if one was started.
  DailyRun? runOn(Day day) => run?.day == day ? run : null;

  Progress copyWith({
    Map<Area, AreaProgress>? areas,
    Map<Area, double>? bestPractice,
    Map<Area, Day>? lastPractice,
    Map<Day, TestResult>? results,
    Map<Badge, Day>? badges,
    Streak? streak,
    int? quickRun,
    DailyRun? Function()? run,
  }) => Progress(
    areas: areas ?? this.areas,
    bestPractice: bestPractice ?? this.bestPractice,
    lastPractice: lastPractice ?? this.lastPractice,
    results: results ?? this.results,
    badges: badges ?? this.badges,
    streak: streak ?? this.streak,
    quickRun: quickRun ?? this.quickRun,
    run: run == null ? this.run : run(),
  );
}
