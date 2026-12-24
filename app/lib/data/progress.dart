import 'package:brain_engine/brain_engine.dart';
import 'package:flutter/foundation.dart';

/// A daily test or a challenge while it is being played.
@immutable
class TestRun {
  const new({
    required this.seed,
    this.outcomes = const [],
    this.openIndex,
    this.replacedIndex,
  });

  /// A new daily test of [day].
  factory daily(Day day) => TestRun(seed: TestSeed.day(day));

  /// What the questions grow from.
  final TestSeed seed;

  /// The answers so far, in order.
  final List<Outcome> outcomes;

  /// The question on screen, or null between questions.
  final int? openIndex;

  /// The question that used up the one replacement, if any.
  final int? replacedIndex;

  /// The date a daily test belongs to, even if it is finished after midnight.
  Day get day => seed.day!;

  /// The question to play next.
  int get nextIndex => outcomes.length;

  bool get isComplete => outcomes.length >= DailyTest.length;

  /// The question at [nextIndex], or its replacement.
  Question get nextQuestion => DailyTest.questionFor(
    seed,
    nextIndex,
    replacement: replacedIndex == nextIndex ? 1 : 0,
  );

  TestRun opened() => _with(openIndex: nextIndex);

  TestRun replaced() => _with(replacedIndex: nextIndex);

  TestRun answered(Outcome outcome) => _with(outcomes: [...outcomes, outcome]);

  /// Copies the run with no question open unless [openIndex] is given.
  TestRun _with({
    List<Outcome>? outcomes,
    int? openIndex,
    int? replacedIndex,
  }) => TestRun(
    seed: seed,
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
    this.name,
    this.bestPractice = const {},
    this.lastPractice = const {},
    this.steps = const {},
    this.results = const {},
    this.challenges = const {},
    this.badges = const {},
    this.streak = const Streak(),
    this.quickRun = 0,
    this.run,
    this.classic = const ClassicProgress(),
  });

  /// A new player.
  factory fresh() => Progress(
    areas: {for (final area in Area.values) area: AreaProgress(area: area)},
  );

  final Map<Area, AreaProgress> areas;

  /// What the professor calls the player, or null.
  final String? name;

  /// Best practice points in each puzzle.
  final Map<Puzzle, double> bestPractice;

  /// The last day a practice was finished in each area.
  final Map<Area, Day> lastPractice;

  /// The difficulty step at which the next practice starts, for the puzzles
  /// where the player has shown one.
  final Map<Puzzle, int> steps;

  /// Every finished daily test.
  final Map<Day, TestResult> results;

  /// Every finished challenge test.
  final Map<TestSeed, TestResult> challenges;

  /// Badges won, with the day each was won.
  final Map<Badge, Day> badges;

  final Streak streak;

  /// Right answers in a row with the full speed bonus.
  final int quickRun;

  /// The latest daily test that was started and not finished.
  final TestRun? run;

  /// The rounds, medals and levels of the Classic mode.
  final ClassicProgress classic;

  /// The days that count for the streak: those with a finished daily test or a
  /// finished Classic day.
  Set<Day> get playedDays => {...results.keys, ...classic.finishedDays};

  bool isPlayedOn(Day day) =>
      results.containsKey(day) || classic.isFinished(day);

  /// The difficulty step at which the next practice of [puzzle] starts.
  int stepOf(Puzzle puzzle) =>
      steps[puzzle] ?? areas[puzzle.area]!.stepOfNewPuzzle;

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

  /// The player's result in the test of [seed], or null before it is finished.
  TestResult? resultOf(TestSeed seed) => seed.day == null
      ? challenges[seed]
      : results[seed.day] ?? challenges[seed];

  /// The unfinished test of [day], if one was started.
  TestRun? runOn(Day day) => run?.day == day ? run : null;

  Progress copyWith({
    String? Function()? name,
    Map<Area, AreaProgress>? areas,
    Map<Puzzle, double>? bestPractice,
    Map<Area, Day>? lastPractice,
    Map<Puzzle, int>? steps,
    Map<Day, TestResult>? results,
    Map<TestSeed, TestResult>? challenges,
    Map<Badge, Day>? badges,
    Streak? streak,
    int? quickRun,
    TestRun? Function()? run,
    ClassicProgress? classic,
  }) => Progress(
    name: name == null ? this.name : name(),
    areas: areas ?? this.areas,
    bestPractice: bestPractice ?? this.bestPractice,
    lastPractice: lastPractice ?? this.lastPractice,
    steps: steps ?? this.steps,
    results: results ?? this.results,
    challenges: challenges ?? this.challenges,
    badges: badges ?? this.badges,
    streak: streak ?? this.streak,
    quickRun: quickRun ?? this.quickRun,
    run: run == null ? this.run : run(),
    classic: classic ?? this.classic,
  );
}
