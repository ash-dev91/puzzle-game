import 'dart:math';

import 'package:brain_engine/src/puzzles/area.dart';
import 'package:brain_engine/src/scoring/practice.dart';
import 'package:brain_engine/src/scoring/score.dart';
import 'package:meta/meta.dart';

/// A level title, held separately in each area.
enum Level {
  /// 0% to 30%.
  junior(ceiling: 30, perfectTest: 4, perfectPractice: 1.5),

  /// 30% to 70%.
  master(ceiling: 70, perfectTest: 2, perfectPractice: 0.75),

  /// 70% to 100%.
  genius(ceiling: 100, perfectTest: 1.2, perfectPractice: 0.45);

  new({
    required this.ceiling,
    required this.perfectTest,
    required this.perfectPractice,
  });

  /// Growth stops here until the trial for the next level is passed.
  final double ceiling;

  /// Growth from a daily test with a score of 100.
  final double perfectTest;

  /// Growth from a practice with every answer right.
  final double perfectPractice;

  /// The level above, or null at the top.
  Level? get next => this == genius ? null : values[index + 1];

  /// The level the player holds in at least three of the four areas.
  static Level overall(Iterable<Level> levels) {
    final sorted = [...levels]..sort((a, b) => b.index.compareTo(a.index));
    return sorted[2];
  }
}

/// A short challenge that must be passed to gain a level.
enum Trial {
  /// From Junior to Master.
  master(target: Level.master, stepNeeded: 5, step: 6),

  /// From Master to Genius.
  genius(target: Level.genius, stepNeeded: 9, step: 10);

  new({required this.target, required this.stepNeeded, required this.step});

  /// The level it leads to.
  final Level target;

  /// The step the player must have reached for it to open.
  final int stepNeeded;

  /// The step of its questions.
  final int step;

  /// How many questions it has.
  static const int length = 5;

  /// How many right answers pass it.
  static const int rightNeeded = 4;

  /// The trial out of [level], or null at the top.
  static Trial? from(Level level) => switch (level) {
    Level.junior => master,
    Level.master => genius,
    Level.genius => null,
  };
}

/// Long-term progress in one area. Growth never goes down.
@immutable
class AreaProgress {
  /// Creates progress from saved numbers.
  const new({
    required this.area,
    this.growth = 0,
    this.step = startStep,
    this.highestStep = startStep,
    this.level = Level.junior,
    this.trialResting = false,
  });

  /// New players start every area here.
  static const int startStep = 2;

  /// The area.
  final Area area;

  /// How far the area is filled, from 0 to 100, kept as a decimal.
  final double growth;

  /// The difficulty step that the last practice in the area reached. Each
  /// puzzle has its own step too, and a new puzzle starts at [stepOfNewPuzzle].
  final int step;

  /// The highest step ever reached. A bad practice never lowers it.
  final int highestStep;

  /// The level held.
  final Level level;

  /// Whether a trial that was started and not passed is waiting for one more
  /// test or practice.
  final bool trialResting;

  /// Where a puzzle starts that the player never practised: halfway between a
  /// new player's step and the player's own in this area.
  int get stepOfNewPuzzle => (startStep + step) ~/ 2;

  /// The step that follows [step] after a daily test with [outcomes]. A right
  /// answer above it moves it up by one, and nothing moves it down.
  static int stepAfterTest(int step, Iterable<Outcome> outcomes) =>
      outcomes.any((outcome) => outcome.right && outcome.step > step)
      ? min(lastStep, step + 1)
      : step;

  /// The trial that is open now, or null.
  Trial? get openTrial {
    final trial = Trial.from(level);
    if (trial == null || trialResting) return null;
    final ready = growth >= level.ceiling && highestStep >= trial.stepNeeded;
    return ready ? trial : null;
  }

  /// The change after a finished daily test. [outcomes] are the answers of the
  /// test in this area, and [score] is the area's score out of 100.
  AreaProgress afterTest({
    required double score,
    required Iterable<Outcome> outcomes,
  }) {
    final newStep = stepAfterTest(step, outcomes);
    return _copy(
      growth: _grown(level.perfectTest * score / 100),
      step: newStep,
      highestStep: max(highestStep, newStep),
      trialResting: false,
    );
  }

  /// The change after a finished practice. Only the first practice in the area
  /// each day [grows] the brain.
  AreaProgress afterPractice(PracticeRun run, {required bool grows}) => _copy(
    growth: grows
        ? _grown(level.perfectPractice * run.rightCount / PracticeRun.length)
        : growth,
    step: run.step,
    highestStep: max(highestStep, run.highestStep),
    trialResting: false,
  );

  /// The change when the open trial starts. It counts as failed until it is
  /// passed, so closing the game can't undo a wrong answer.
  AreaProgress afterTrialStart() =>
      openTrial == null ? this : _copy(trialResting: true);

  /// The change after passing [trial].
  AreaProgress afterTrialPassed(Trial trial) => trial.target == level.next
      ? _copy(level: trial.target, trialResting: false)
      : this;

  double _grown(double gain) => min(level.ceiling, growth + gain);

  AreaProgress _copy({
    double? growth,
    int? step,
    int? highestStep,
    Level? level,
    bool? trialResting,
  }) => AreaProgress(
    area: area,
    growth: growth ?? this.growth,
    step: step ?? this.step,
    highestStep: highestStep ?? this.highestStep,
    level: level ?? this.level,
    trialResting: trialResting ?? this.trialResting,
  );
}
