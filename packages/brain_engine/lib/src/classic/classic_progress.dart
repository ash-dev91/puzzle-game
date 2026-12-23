import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/level.dart';
import 'package:brain_engine/src/classic/round.dart';
import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/scoring/growth.dart';
import 'package:brain_engine/src/scoring/practice.dart';
import 'package:brain_engine/src/seeded_random.dart';
import 'package:meta/meta.dart';

/// Everything the player has achieved in the Classic mode.
@immutable
class ClassicProgress {
  /// Creates progress from saved values.
  const new({
    this.days = const {},
    this.best = const {},
    this.chosen = const {},
  });

  /// The rounds of each day, in the order they were played. A day is over
  /// when it has one round for each area.
  final Map<Day, List<RoundResult>> days;

  /// The most points in each exercise and level.
  final Map<(Exercise, Level), int> best;

  /// The level the player chose, for exercises where that isn't the highest.
  final Map<Exercise, Level> chosen;

  /// How many rounds a day has.
  static int get roundsPerDay => Exercise.areasInOrder.length;

  /// The four exercises of [day], one for each area. The two exercises of an
  /// area take turns, in a random order every two days. An exercise that was
  /// already played on that day stays.
  List<Exercise> exercisesOn(Day day) => [
    for (final area in Exercise.areasInOrder)
      roundsOn(day)
              .where((round) => round.exercise.area == area)
              .firstOrNull
              ?.exercise ??
          _turnOf(Exercise.of(area), day),
  ];

  static Exercise _turnOf(List<Exercise> exercises, Day day) {
    final number = day - Day(2026, 1, 1);
    final turn = number % exercises.length;
    final period = (number - turn) ~/ exercises.length;
    final order = SeededRandom.fromKey(
      'classic|${exercises.first.area.key}|$period',
    ).shuffled(exercises);
    return order[turn];
  }

  /// The rounds played on [day] so far.
  List<RoundResult> roundsOn(Day day) => days[day] ?? const [];

  /// Whether all rounds of [day] are played.
  bool isFinished(Day day) => roundsOn(day).length >= roundsPerDay;

  /// The days on which all rounds were played.
  Set<Day> get finishedDays => {...days.keys.where(isFinished)};

  /// The most points in [exercise] at [level], or 0.
  int bestOf(Exercise exercise, Level level) => best[(exercise, level)] ?? 0;

  /// The best medal in [exercise] at [level], or null.
  Medal? medalOf(Exercise exercise, Level level) =>
      level.medalFor(bestOf(exercise, level));

  /// Whether [level] of [exercise] can be played. Gold opens the level above.
  bool isOpen(Exercise exercise, Level level) =>
      level == Level.junior ||
      medalOf(exercise, Level.values[level.index - 1]) == Medal.gold;

  /// The level at which [exercise] is played next: the one the player chose, or
  /// else the highest that is open.
  Level levelOf(Exercise exercise) =>
      chosen[exercise] ??
      Level.values.lastWhere((level) => isOpen(exercise, level));

  /// The level that [round] opens for the first time, or null.
  Level? openedBy(RoundResult round) {
    final next = round.level.next;
    if (next == null || round.medal != Medal.gold) return null;
    return isOpen(round.exercise, next) ? null : next;
  }

  /// The progress after [round]. It counts for [day] unless the exercise was
  /// played by itself. A newly opened level is played next.
  ClassicProgress afterRound(RoundResult round, {Day? day}) {
    final key = (round.exercise, round.level);
    return ClassicProgress(
      days: day == null
          ? days
          : {
              ...days,
              day: [...roundsOn(day), round],
            },
      best: round.score > bestOf(round.exercise, round.level)
          ? {...best, key: round.score}
          : best,
      chosen: openedBy(round) == null
          ? chosen
          : ({...chosen}..remove(round.exercise)),
    );
  }

  /// The progress after the player chose [level] for [exercise].
  ClassicProgress choosing(Exercise exercise, Level level) => ClassicProgress(
    days: days,
    best: best,
    chosen: {...chosen, exercise: level},
  );
}
