import 'dart:math';

import 'package:brain_engine/src/classic/exercise.dart';
import 'package:brain_engine/src/classic/level.dart';
import 'package:brain_engine/src/classic/round.dart';
import 'package:brain_engine/src/classic/skill.dart';
import 'package:brain_engine/src/day.dart';
import 'package:brain_engine/src/puzzles/area.dart';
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
    this.swaps = const {},
    this.skills = const {},
  });

  /// The rounds of each day, in the order they were played. A day is over
  /// when it has one round for each area.
  final Map<Day, List<RoundResult>> days;

  /// The most points in each exercise and level.
  final Map<(Exercise, Level), int> best;

  /// The level the player chose, for exercises where that isn't the highest.
  final Map<Exercise, Level> chosen;

  /// The exercise that the player swapped in on a day. There is one for each
  /// day at most.
  final Map<Day, Exercise> swaps;

  /// How good the player is at each exercise they have played, as a difficulty
  /// step from 1 to 12 with decimals. See [ClassicSkill].
  final Map<Exercise, double> skills;

  /// How far the brain rating moves towards the average of a day.
  static const double _ratingStep = 0.15;

  /// How many rounds a day has.
  static int get roundsPerDay => Exercise.areasInOrder.length;

  /// The brain rating after each finished day, from the oldest to the newest.
  ///
  /// It starts at 0. Each day it moves a part of the way to the average of the
  /// four parts of the brain, and it never drops.
  Map<Day, double> get ratings {
    var rating = 0.0;
    return {
      for (final day in [...finishedDays]..sort())
        day: rating = max(
          rating,
          rating + _ratingStep * (ClassicBrain(roundsOn(day)).average - rating),
        ),
    };
  }

  /// The brain rating now, from 0 to 1000.
  double get rating => ratings.values.lastOrNull ?? 0;

  /// The brain rating on the morning of [day].
  double ratingBefore(Day day) =>
      ratings.entries.where((one) => one.key < day).lastOrNull?.value ?? 0;

  /// Whether [exercise] can be played.
  bool isUnlocked(Exercise exercise) => rating >= exercise.opensAt;

  /// The exercises that the last round of [day] unlocked.
  List<Exercise> unlockedOn(Day day) {
    final after = ratings[day];
    if (after == null) return const [];
    final before = ratingBefore(day);
    return [
      for (final exercise in Exercise.values)
        if (before < exercise.opensAt && after >= exercise.opensAt) exercise,
    ];
  }

  /// The brain rating that unlocks the next exercises, or null when all of
  /// them can be played.
  int? get nextUnlock =>
      Exercise.steps.where((one) => rating < one).firstOrNull;

  /// The four exercises of [day], one for each area. An exercise that was
  /// already played on that day stays, and so does one that was swapped in.
  List<Exercise> exercisesOn(Day day) => [
    for (final area in Exercise.areasInOrder)
      _playedOn(day, area) ?? _swappedOn(day, area) ?? _plannedOn(day, area),
  ];

  Exercise? _playedOn(Day day, Area area) => [
    for (final round in roundsOn(day))
      if (round.exercise.area == area) round.exercise,
  ].firstOrNull;

  Exercise? _swappedOn(Day day, Area area) {
    final swap = swaps[day];
    return swap?.area == area ? swap : null;
  }

  /// An exercise of [area] that wasn't part of a day for a long time. A new
  /// one comes first, and the same one never comes on two days in a row.
  Exercise _plannedOn(Day day, Area area) {
    final rating = ratingBefore(day);
    final random = SeededRandom.fromKey('classic|${area.key}|$day');
    final open = random.shuffled([
      for (final exercise in Exercise.of(area))
        if (rating >= exercise.opensAt) exercise,
    ]);
    Exercise? longestAgo(Iterable<Exercise> exercises) {
      Exercise? found;
      var foundDay = day;
      for (final exercise in exercises) {
        final last = _lastDayOf(exercise, before: day);
        if (last == null) return exercise;
        if (last < foundDay) (found, foundDay) = (exercise, last);
      }
      return found;
    }

    final first = longestAgo(open)!;
    // With three or more, the second longest ago is as good. This way the
    // order isn't always the same.
    final isNew = _lastDayOf(first, before: day) == null;
    if (isNew || open.length < 3 || random.coin()) return first;
    return longestAgo(open.where((one) => one != first))!;
  }

  Day? _lastDayOf(Exercise exercise, {required Day before}) {
    Day? last;
    for (final MapEntry(key: day, value: rounds) in days.entries) {
      if (day < before &&
          (last == null || day > last) &&
          rounds.any((round) => round.exercise == exercise)) {
        last = day;
      }
    }
    return last;
  }

  /// What [exercise] can be swapped for on [day]: the other open exercises of
  /// its area. The list is empty once it was played or a card was swapped.
  List<Exercise> swapsFor(Exercise exercise, Day day) => [
    if (!swaps.containsKey(day) && _playedOn(day, exercise.area) == null)
      for (final other in Exercise.of(exercise.area))
        if (other != exercise && isUnlocked(other)) other,
  ];

  /// The progress after the player swapped the exercise of the same area for
  /// [exercise] on [day].
  ClassicProgress swapping(Exercise exercise, Day day) =>
      _copyWith(swaps: {...swaps, day: exercise});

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

  /// The highest level of [exercise] that can be played.
  Level highestOpen(Exercise exercise) =>
      Level.values.lastWhere((level) => isOpen(exercise, level));

  /// The level of [exercise] that fits the player: the highest that is open,
  /// or a lower one while that is too hard.
  Level fittingLevel(Exercise exercise) {
    final skill = skills[exercise];
    return Level.values.lastWhere(
      (level) =>
          isOpen(exercise, level) &&
          (skill == null || ClassicSkill.fits(skill, level)),
      orElse: () => Level.junior,
    );
  }

  /// The level at which [exercise] is played next: the one the player chose, or
  /// else the one that fits.
  Level levelOf(Exercise exercise) =>
      chosen[exercise] ?? fittingLevel(exercise);

  /// A new round of [exercise] at [level]. It starts at the step that the
  /// player's rounds so far have shown to fit.
  ClassicRound startRound(Exercise exercise, Level level) =>
      ClassicRound.start(exercise, level, skills[exercise] ?? 0);

  /// The level that [round] opens for the first time, or null.
  Level? openedBy(RoundResult round) {
    final next = round.level.next;
    if (next == null || round.medal != Medal.gold) return null;
    return isOpen(round.exercise, next) ? null : next;
  }

  /// The progress after [round]. It counts for [day] unless the exercise was
  /// played by itself. A newly opened level is played next.
  ClassicProgress afterRound(RoundResult round, {Day? day}) => _copyWith(
    days: day == null
        ? null
        : {
            ...days,
            day: [...roundsOn(day), round],
          },
    best: {
      ...best,
      (round.exercise, round.level): max(
        round.score,
        bestOf(round.exercise, round.level),
      ),
    },
    chosen: {
      for (final MapEntry(key: exercise, value: level) in chosen.entries)
        if (exercise != round.exercise || openedBy(round) == null)
          exercise: level,
    },
    skills: {
      ...skills,
      round.exercise: ClassicSkill.after(skills[round.exercise], round),
    },
  );

  /// The progress after the player chose [level] for [exercise]. Choosing the
  /// one that fits lets the level follow the player again.
  ClassicProgress choosing(Exercise exercise, Level level) => _copyWith(
    chosen: {
      for (final MapEntry(key: other, value: own) in chosen.entries)
        if (other != exercise) other: own,
      if (level != fittingLevel(exercise)) exercise: level,
    },
  );

  ClassicProgress _copyWith({
    Map<Day, List<RoundResult>>? days,
    Map<(Exercise, Level), int>? best,
    Map<Exercise, Level>? chosen,
    Map<Day, Exercise>? swaps,
    Map<Exercise, double>? skills,
  }) => ClassicProgress(
    days: days ?? this.days,
    best: best ?? this.best,
    chosen: chosen ?? this.chosen,
    swaps: swaps ?? this.swaps,
    skills: skills ?? this.skills,
  );
}
